#if os(macOS)
    import Foundation
    import Storybook
    import StorybookHistoryKit
    import StorybookKit
    import SwiftUI
    import Testing
    import UITestingLibrary

    /// Where a maintainer builds from. The doc on disk names 0008 Brand, whatever git holds.
    enum Folder: CaseIterable {
        case changedSinceCommit, shallowClone, withoutGit

        static func doc(_ title: String, when: String) -> String {
            """
            # \(title)

            ## Requirements

            1. Color
               1. GIVEN I read
                  1. WHEN \(when)
                     1. THEN it is ink

            """
        }

        static let brand = doc("0008 Brand", when: "I open the app")

        /// Makes the folder, with its docs renamed and added to on disk where git holds older ones.
        func make() throws -> URL {
            let path = "docs/requirements/0008-page.md"
            let repo = try Repo()
            switch self {
            case .changedSinceCommit:
                try repo.commits([path: Self.doc("0008 Today", when: "I look")], at: "2026-10-01T09:00:00Z")
            case .shallowClone:
                try repo.commits([path: Self.doc("0008 Today", when: "I look")], at: "2026-10-01T09:00:00Z")
                try repo.commits([path: Self.brand], at: "2026-10-02T09:00:00Z")
                let clone = try Repo(cloning: repo, depth: 1)
                try clone.writes(["docs/requirements/0020-today.md": Self.doc("0020 Today", when: "I look")])
                return clone.folder
            case .withoutGit:
                try FileManager.default.removeItem(at: repo.folder.appending(path: ".git"))
            }
            try repo.writes([
                path: Self.brand, "docs/requirements/0020-today.md": Self.doc("0020 Today", when: "I look")
            ])
            return repo.folder
        }
    }

    /// Requirement 0022: the StorybookHistory tool records each branch of the docs on disk.
    @Suite struct RequirementsReader {
        /// GIVENs that share two WHENs, then a GIVEN with a WHEN of its own.
        static let numbered = """
            # 0001 Diary

            ## Requirements

            1. Reading
               1. GIVEN I use light mode
               2. GIVEN I use dark mode
                  1. WHEN I open the diary
                     1. THEN the date is in [ink](https://example.com/#ink)
                     2. THEN the page is paper
                  2. WHEN I scroll
                     1. THEN the date stays
               3. GIVEN I am offline
                  1. WHEN I open the diary
                     1. THEN it says so
            2. Writing
               1. GIVEN I read a day
                  1. WHEN I tap a line
                     1. THEN it opens

            """

        static let gherkin = """
            # 0001 Diary

            ## Requirements

            ```gherkin
            SCENARIO: 0001.1 Reading
              GIVEN I use light mode
                AND I am home
              WHEN I open the diary
                AND I wait
              THEN the date is in [ink](https://example.com/#ink)
                AND it stays
              THEN the page is paper
              WHEN I scroll
              THEN the date stays
              GIVEN I am offline
              WHEN I open the diary
              THEN it says so

            SCENARIO: 0001.2 Writing
              GIVEN I read a day
              WHEN I tap a line
              THEN it opens
            ```

            """

        /// The branches either doc holds, whose first differs by the Gherkin doc's AND lines.
        static func branches(when: String, then: String) -> [StorybookRequirements.Branch] {
            [
                .init(id: "0001.1.1", when: when, thens: [then, "the page is paper"]),
                .init(id: "0001.1.2", when: "I scroll", thens: ["the date stays"]),
                .init(id: "0001.1.3", when: "I open the diary", thens: ["it says so"]),
                .init(id: "0001.2.1", when: "I tap a line", thens: ["it opens"])
            ]
        }

        @Test(arguments: [
            (numbered, branches(when: "I open the diary", then: "the date is in [ink](https://example.com/#ink)")),
            (gherkin, branches(
                when: "I open the diary and I wait",
                then: "the date is in [ink](https://example.com/#ink) and it stays"))
        ]) func test0022_5(doc: String, branches: [StorybookRequirements.Branch]) throws {
            let repo = try Repo()
            try repo.writes(["docs/requirements/0001-diary.md": doc, "docs/requirements/template.md": Self.numbered])
            let read = StorybookRequirementsReader.read(repo.folder)
            #expect(read.branches == branches)
            #expect(read.names == ["0001.1": "Reading", "0001.2": "Writing"])
            #expect(read.branches(of: "0001.1").map(\.id) == ["0001.1.1", "0001.1.2", "0001.1.3"])
        }

        @Test(arguments: Folder.allCases) func test0022_6(_ folder: Folder) throws {
            // An app's project may sit below its repo's root.
            let app = try folder.make().appending(path: "App")
            try FileManager.default.createDirectory(at: app, withIntermediateDirectories: true)
            #expect(StorybookRequirementsReader.read(app).branches == [
                .init(id: "0008.1.1", when: "I open the app", thens: ["it is ink"]),
                .init(id: "0020.1.1", when: "I look", thens: ["it is ink"])
            ])
        }
    }

    /// Requirement 0022: the catalog titles each group from its doc on disk.
    extension StorybookTests.Branches {
        @Test(arguments: Folder.allCases) func test0022_7(_ folder: Folder) async throws {
            let app = try folder.make()
            let launch = try Launch(
                .debug, history: StorybookHistoryReader.read(app),
                requirements: StorybookRequirementsReader.read(app), pages: { StorybookTests.Grouping.pages })
            try await launch.opensStorybook()
            try await launch.user.sees(.text("0008 Brand"))
            try await launch.user.sees(.text("0020 Today"))
            try await launch.user.doesNotSee(.text("0008 Today"))
            try launch.quits()
        }
    }
#endif
