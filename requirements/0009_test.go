package requirements

import (
	"fmt"
	"os"
	"path/filepath"
	"regexp"
	"slices"
	"strconv"
	"strings"
	"testing"
)

// appManifest is a maintainer's app package. It takes common-swift by a URL
// and a version tag, and links only Storybook into the app's own library.
const appManifest = `// swift-tools-version: 6.3
import PackageDescription

let package = Package(
    name: "DiaryApp",
    platforms: [.iOS("27.0"), .macOS("27.0")],
    products: [.library(name: "DiaryKit", type: .dynamic, targets: ["DiaryKit"])],
    dependencies: [.package(url: %q, from: "1.0.0")],
    targets: [.target(name: "DiaryKit", dependencies: [.product(name: "Storybook", package: "common-swift")])]
)
`

// diarySource is the app's code: it imports Storybook and keeps the catalog
// behind the default gate.
const diarySource = `import Storybook

@MainActor public func diaryStorybook() -> StorybookAvailability {
    StorybookAvailability(gate: .debugOnly)
}
`

// storybookApp builds the maintainer's app against a clone of this repo
// tagged 1.0.0, reached by a file:// URL as an app reaches the release. It
// returns the app's folder, what the build printed and its exit code.
func storybookApp(t *testing.T) (string, string, int) {
	t.Helper()
	app := t.TempDir()
	write(t, app, map[string]string{
		"Package.swift":                fmt.Sprintf(appManifest, taggedRelease(t)),
		"Sources/DiaryKit/Diary.swift": diarySource,
	})
	out, code := run(t, app, nil, "swift", "build", "--product", "DiaryKit")
	return app, out, code
}

// taggedRelease clones this repo, tags the clone 1.0.0 and returns its file:// URL.
func taggedRelease(t *testing.T) string {
	t.Helper()
	release := filepath.Join(t.TempDir(), "common-swift")
	git(t, filepath.Dir(release), "clone", "-q", checkoutWithTests(t), release)
	git(t, release, "tag", "1.0.0")
	return "file://" + release
}

func Test0009_1(t *testing.T) {
	t.Parallel()
	_, out, code := storybookApp(t)
	sees(t, out, code, 0, "Build complete", "common-swift at 1.0.0", "swift-storybook at 3.")
	if got, want := storybookAt.FindStringSubmatch(out), newestStorybook(t); got == nil || got[1] != want {
		t.Errorf("resolved swift-storybook %v, want the newest 3.x release %s:\n%s", got, want, out)
	}
}

// storybookAt reads the swift-storybook version SwiftPM printed for the build.
var storybookAt = regexp.MustCompile(`swift-storybook at (\d+\.\d+\.\d+)`)

// newestStorybook is the highest 3.x release tag swift-storybook publishes,
// which the manifest's `from: "3.4.0"` lets an app resolve.
func newestStorybook(t *testing.T) string {
	t.Helper()
	out, code := run(t, t.TempDir(), nil, "git", "ls-remote", "--tags", "--refs", "https://github.com/eure/swift-storybook")
	if code != 0 {
		t.Fatalf("listing swift-storybook tags failed:\n%s", out)
	}
	tags := releaseTag.FindAllStringSubmatch(out, -1)
	if len(tags) == 0 {
		t.Fatalf("swift-storybook publishes no 3.x release tag:\n%s", out)
	}
	newest := slices.MaxFunc(tags, func(a, b []string) int {
		return slices.Compare([]int{atoi(a[1]), atoi(a[2])}, []int{atoi(b[1]), atoi(b[2])})
	})
	return "3." + newest[1] + "." + newest[2]
}

// releaseTag matches a plain 3.x release tag such as refs/tags/3.4.0, with no pre-release suffix.
var releaseTag = regexp.MustCompile(`(?m)refs/tags/v?3\.(\d+)\.(\d+)$`)

func atoi(s string) int {
	n, _ := strconv.Atoi(s)
	return n
}

func Test0009_2(t *testing.T) {
	t.Parallel()
	app, out, code := storybookApp(t)
	if code != 0 {
		t.Fatalf("the app did not build, exit code %d:\n%s", code, out)
	}
	if links := linked(t, app); strings.Contains(links, "StoreKit") {
		t.Errorf("an app that picks only Storybook links StoreKit:\n%s", links)
	}
}

// linked lists the frameworks the app's built library links, as otool prints
// them. Every Swift library links Foundation, so a list without it is no list.
func linked(t *testing.T, app string) string {
	t.Helper()
	library := filepath.Join(app, ".build", "debug", "libDiaryKit.dylib")
	if _, err := os.Stat(library); err != nil {
		t.Fatalf("the build left no app library: %v", err)
	}
	links, code := run(t, app, nil, "otool", "-L", library)
	if code != 0 || !strings.Contains(links, "Foundation") {
		t.Fatalf("otool listed no linked frameworks, exit code %d:\n%s", code, links)
	}
	return links
}

// docsManifest is a maintainer's app package that applies the StorybookHistory plugin.
const docsManifest = `// swift-tools-version: 6.3
import PackageDescription

let package = Package(
    name: "DiaryApp",
    platforms: [.iOS("27.0"), .macOS("27.0")],
    dependencies: [.package(url: %q, from: "1.0.0")],
    targets: [.target(name: "DiaryKit", plugins: [.plugin(name: "StorybookHistory", package: "common-swift")])]
)
`

// diaryDoc is the app's own requirement doc.
const diaryDoc = `# 0001 Keeping a diary

## Requirements

1. An entry saves
   1. GIVEN Writer has a new entry
      1. WHEN I save it
         1. THEN the diary lists it
`

// cspell:ignore coreservicesd

// noFileService is a sandbox that kills the plugin or its tool as soon as either asks for the macOS
// file service. A Mac may answer, refuse or hang that request, so the test never depends on which.
const noFileService = `(version 1)
(allow default)
(deny mach-lookup
  (require-all
    (global-name "com.apple.CoreServices.coreservicesd")
    (process-path-regex #"/(StorybookHistory|storybook-history)[^/]*$"))
  (with send-signal SIGKILL))
`

func Test0009_3(t *testing.T) {
	t.Parallel()
	app := t.TempDir()
	write(t, app, map[string]string{
		"Package.swift":                   fmt.Sprintf(docsManifest, taggedRelease(t)),
		"Sources/DiaryKit/Diary.swift":    "public let pages = 1\n",
		"docs/requirements/0001-diary.md": diaryDoc,
		"no-file-service.sb":              noFileService,
	})
	git(t, app, "init", "-q", "-b", "main")
	git(t, app, "add", "-A")
	git(t, app, "commit", "-q", "-m", "feat(diary): keep a diary")
	out, code := run(t, app, nil, "sandbox-exec", "-f", "no-file-service.sb", "swift", "build", "--disable-sandbox")
	sees(t, out, code, 0, "Build complete")
	sees(t, bundledWords(t, app), 0, 0, "Keeping a diary", "I save it", "the diary lists it")
}

// bundledWords is the docs' words the build put in the app's resources.
func bundledWords(t *testing.T, app string) string {
	t.Helper()
	files, err := filepath.Glob(filepath.Join(app, ".build", "out", "Products", "Debug", "*.bundle", "Contents", "Resources", "storybook-requirements.json"))
	mustDo(t, err)
	if len(files) != 1 {
		t.Fatalf("the build bundled %d requirement files, want 1", len(files))
	}
	words, err := os.ReadFile(files[0])
	mustDo(t, err)
	return string(words)
}
