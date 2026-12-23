import Storybook
import SwiftUI
import Testing
import UITestingLibrary

/// Requirement 0022: a page names a branch by its ID, and Storybook draws the doc's words above it.
/// Requirement 0023: it draws them the same alone.
extension StorybookTests {
    @MainActor
    @Suite struct Branches {
        /// The diary's docs as a build bundles them: one acceptance with three branches.
        static let docs = StorybookRequirements(
            titles: ["0001": "Diary"],
            branches: [
                .init(id: "0001.2.1", when: "I read the hour", thens: ["it is in [Meta](https://example.com/#type)"]),
                .init(id: "0001.2.2", when: "I wrote the line", thens: ["it is in Narration"]),
                .init(id: "0001.2.3", when: "my data wrote it", thens: ["it is in Body", "its [doc](0002.md) is named"])
            ])

        /// Opens the catalog at the diary card's page, which draws `content`.
        static func opens(@ViewBuilder _ content: @escaping () -> some View) throws -> Launch {
            try Launch(
                .debug, arguments: ["--storybook", DiaryApp.cardPage], pages: { DiaryApp.pages(card: content) })
        }

        /// How far down the screen `text` sits. The Mac measures up from the bottom.
        static func top(of text: String, in launch: Launch) async throws -> CGFloat {
            let frame = try await launch.user.sees(.text(text)).frame
            #if os(macOS)
                return -frame.minY
            #else
                return frame.minY
            #endif
        }

        @Test func test0022_1() async throws {
            let launch = try Self.opens {
                StorybookBranch("0001.2.3", requirements: Self.docs) { Text("Dinner at home") }
            }
            for text in ["0001.2.3", "WHEN my data wrote it", "THEN it is in Body", "THEN its doc is named",
                         "Dinner at home"] {
                try await launch.user.sees(.text(text))
            }
            try await launch.user.doesNotSee(.text("WHEN I wrote the line"))
            try launch.quits()
        }

        @Test func test0022_2() async throws {
            let launch = try Self.opens {
                StorybookBranches("0001.2", requirements: Self.docs) {
                    StorybookBranch("0001.2.9") { Text("Dinner at home") }
                }
            }
            try await launch.user.sees(.text(StorybookWords.unknownBranch("0001.2.9")))
            try await launch.user.sees(.text("Dinner at home"))
            try launch.quits()
        }

        @Test func test0022_3() async throws {
            let launch = try Self.opens {
                StorybookBranches("0001.2", requirements: Self.docs) {
                    StorybookBranch("0001.2.3") { Text("Dinner at home") }
                    StorybookBranch("0001.2.1") { Text("9 AM") }
                }
            }
            let places = [
                try await Self.top(of: "9 AM", in: launch), try await Self.top(of: "WHEN I wrote the line", in: launch),
                try await Self.top(of: StorybookWords.emptyBranch, in: launch),
                try await Self.top(of: "Dinner at home", in: launch)
            ]
            #expect(places == places.sorted())
            #expect(Set(places).count == places.count)
            try launch.quits()
        }

        @Test func test0022_4() async throws {
            let launch = try Self.opens {
                StorybookBranch("0001.2.3", requirements: nil) { Text("Dinner at home") }
            }
            try await launch.user.sees(.text(StorybookWords.noRequirements))
            try await launch.user.sees(.text("Dinner at home"))
            try launch.quits()
        }

        /// How large each line of `branch` draws on the screen `user` sees.
        static func sizes(of branch: StorybookRequirements.Branch, for user: User) async throws -> [CGSize] {
            var sizes: [CGSize] = []
            for text in [branch.id, "WHEN \(branch.when)"] + branch.thens.map({ "THEN \($0)" }) {
                sizes.append(try await user.sees(.text(text)).frame.size)
            }
            return sizes
        }

        @Test func test0023_2() async throws {
            let branch = try #require(Self.docs.branch("0001.2.2"))
            // One width for both, since the catalog's sidebar takes room a preview keeps.
            let page = {
                StorybookBranch(branch.id, requirements: Self.docs) { Text("Dinner at home") }.frame(width: 70)
            }
            let launch = try Self.opens { page() }
            let inCatalog = try await Self.sizes(of: branch, for: launch.user)
            try launch.quits()
            // A preview draws the view alone, with no catalog around it.
            let preview = try Screen.render { page() }
            let alone = try await Self.sizes(of: branch, for: User(preview))
            #expect(alone == inCatalog)
            try preview.close()
        }
    }
}
