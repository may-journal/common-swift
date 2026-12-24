// cspell:ignore closedir commondir gitdir namlen pointee worktree
import Foundation
import PackagePlugin

/// Bundles `storybook-history.json`, which dates each acceptance's covered code by its git history,
/// and `storybook-requirements.json`, the words of the docs on disk. Each reruns when its sources change.
@main
struct StorybookHistoryPlugin: BuildToolPlugin {
    func createBuildCommands(context: PluginContext, target: Target) throws -> [Command] {
        try commands(tool: context.tool(named: "storybook-history"), folder: context.package.directoryURL,
                     work: context.pluginWorkDirectoryURL)
    }
}

#if canImport(XcodeProjectPlugin)
    import XcodeProjectPlugin

    /// An Xcode app target needs a Copy Bundle Resources phase for the files. CI builds it with
    /// `-skipPackagePluginValidation` from a full clone, since a shallow clone has no history to date by.
    extension StorybookHistoryPlugin: XcodeBuildToolPlugin {
        func createBuildCommands(context: XcodePluginContext, target: XcodeTarget) throws -> [Command] {
            try commands(tool: context.tool(named: "storybook-history"), folder: context.xcodeProject.directoryURL,
                         work: context.pluginWorkDirectoryURL)
        }
    }
#endif

/// The build commands that write the history and the docs' words, each with the files whose
/// change makes it stale.
private func commands(tool: PluginContext.Tool, folder: URL, work: URL) -> [Command] {
    let history = work.appending(path: "storybook-history.json")
    let requirements = work.appending(path: "storybook-requirements.json")
    let folderPath = folder.path(percentEncoded: false)
    return [
        .buildCommand(
            displayName: "Reading Storybook history",
            executable: tool.url,
            arguments: [folderPath, history.path(percentEncoded: false)],
            inputFiles: staleWhen(folder),
            outputFiles: [history]),
        .buildCommand(
            displayName: "Reading requirement docs",
            executable: tool.url,
            arguments: ["--requirements", folderPath, requirements.path(percentEncoded: false)],
            inputFiles: nearestDocs(folder),
            outputFiles: [requirements])
    ]
}

/// The docs in `folder` or the first folder above it that has some, up to the repo's root.
private func nearestDocs(_ folder: URL) -> [URL] {
    var root = folder
    while true {
        let docs = docFiles(root).filter { $0.lastPathComponent != "coverage.json" }
        let isRepo = FileManager.default.fileExists(atPath: root.appending(path: ".git").path)
        if !docs.isEmpty || isRepo || root.path == "/" { return docs }
        root.deleteLastPathComponent()
    }
}

/// The docs folder in `root`, its docs and the coverage map, or none without any. The folder
/// changes when a doc or the untracked map appears or goes, which reruns a command.
private func docFiles(_ root: URL) -> [URL] {
    let docs = root.appending(path: "docs/requirements")
    let names = names(in: docs)
    return (names.isEmpty ? [] : [docs])
        + names.filter { $0.hasSuffix(".md") || $0 == "coverage.json" }.map { docs.appending(path: $0) }
}

/// The names in `folder`, or none when it is missing. This reads the folder itself, because
/// `FileManager` asks a macOS service that a sandbox blocks, which can hang a build.
private func names(in folder: URL) -> [String] {
    guard let stream = opendir(folder.path) else { return [] }
    defer { closedir(stream) }
    var names: [String] = []
    while let entry = readdir(stream) {
        let name = withUnsafePointer(to: &entry.pointee.d_name) {
            $0.withMemoryRebound(to: CChar.self, capacity: Int(entry.pointee.d_namlen) + 1) {
                String(cString: $0)
            }
        }
        if name != ".", name != ".." { names.append(name) }
    }
    return names
}

/// The files a commit, checkout or fetch touches, the docs and the coverage map, found from
/// `folder` up to the repo's root. A worktree's `.git` file names its own git folder.
private func staleWhen(_ folder: URL) -> [URL] {
    let files = FileManager.default
    var root = folder
    while root.path != "/" {
        let dotGit = root.appending(path: ".git")
        var isFolder: ObjCBool = false
        if files.fileExists(atPath: dotGit.path, isDirectory: &isFolder) {
            let gitFolder = isFolder.boolValue ? dotGit : worktreeGitFolder(dotGit) ?? dotGit
            return refFiles(gitFolder) + docFiles(root)
        }
        root.deleteLastPathComponent()
    }
    return []
}

/// HEAD, its log, the branch file HEAD names, and the packed refs and shallow files.
/// A worktree keeps those last three in the shared git folder; only files that exist are listed.
private func refFiles(_ gitFolder: URL) -> [URL] {
    let common = (try? String(contentsOf: gitFolder.appending(path: "commondir"), encoding: .utf8))
        .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        .map { $0.hasPrefix("/") ? URL(filePath: $0) : gitFolder.appending(path: $0) } ?? gitFolder
    var files = [gitFolder.appending(path: "HEAD"), gitFolder.appending(path: "logs/HEAD"),
                 common.appending(path: "packed-refs"), common.appending(path: "shallow")]
    if let head = try? String(contentsOf: gitFolder.appending(path: "HEAD"), encoding: .utf8),
        head.hasPrefix("ref: ") {
        let ref = head.dropFirst("ref: ".count).trimmingCharacters(in: .whitespacesAndNewlines)
        files.append(common.appending(path: ref))
    }
    return files.filter { FileManager.default.fileExists(atPath: $0.path) }
}

/// The folder a worktree's `.git` file points at with its `gitdir:` line.
private func worktreeGitFolder(_ file: URL) -> URL? {
    guard let text = try? String(contentsOf: file, encoding: .utf8),
        let line = text.split(separator: "\n").first(where: { $0.hasPrefix("gitdir: ") })
    else { return nil }
    let path = String(line.dropFirst("gitdir: ".count))
    return path.hasPrefix("/") ? URL(filePath: path) : file.deletingLastPathComponent().appending(path: path)
}
