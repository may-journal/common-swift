import Storybook
import StorybookKit
import SwiftUI
import Testing
import UITestingLibrary

/// Requirement 0024: a page shows one sentence from its requirement doc above the board.
extension StorybookTests {
    @MainActor
    @Suite struct Sentences {
        static let warning = "When it warns me, it is in Orange and it stays."
        static let bar = Query.identifier("storybook.page.sentence")

        /// The diary's docs: two WHENs, the first `thens` long, and one acceptance's name.
        static func docs(_ thens: [String] = ["it is in [Orange](https://example.com/#orange)", "it stays."])
            -> StorybookRequirements {
            StorybookRequirements(
                titles: ["0024": "Diary"],
                branches: [
                    .init(id: "0024.1.1", when: "it warns me", thens: thens),
                    .init(id: "0024.5.1", when: "it dates an entry", thens: ["it is in `Meta`"])
                ],
                names: ["0024.2": "Color shows what a line means"])
        }

        static var pages: [BookPage] {
            [
                BookPage("StorybookTests/DiaryColor.swift", 1, title: "0024.2 Colors") { Text("Every line") },
                BookPage("StorybookTests/DiaryColor.swift", 2, title: "0024.1.1 Warning") { board("Battery is low") },
                BookPage("StorybookTests/DiaryColor.swift", 3, title: "0024.5.1 Date") { Text("December 24") },
                BookPage("StorybookTests/DiaryColor.swift", 4, title: "0024.3.1 Unknown") { board("Nobody knows") }
            ]
        }

        /// Three lines with `text` in the board's exact middle. A lone text would take the whole board's frame.
        private static func board(_ text: String) -> some View {
            VStack {
                Text("Today")
                Text(text)
                Text("Plug it in")
            }
        }

        static func opens(_ page: String, docs: StorybookRequirements?, _ arguments: [String] = []) throws -> Launch {
            try Launch(
                .debug, arguments: ["--storybook", page] + arguments, requirements: docs, pages: { Self.pages })
        }

        @Test func test0024_1() async throws {
            let launch = try Self.opens("0024.1.1 Warning", docs: Self.docs(), Changed.freshness)
            try await launch.user.sees(.text("Battery is low"))
            try await launch.user.sees(.text(Self.warning))
            let sentence = try await Branches.top(of: Self.warning, in: launch)
            let board = try await Branches.top(of: "Battery is low", in: launch)
            #expect(sentence < board)
            // The Freshness panel is open, and says only what the sentence does not.
            try await launch.user.sees(.text(StorybookWords.noAge))
            try await launch.user.doesNotSee(.text("it stays."))
            try launch.quits()
        }

        @Test func test0024_2() async throws {
            let launch = try Self.opens("0024.2 Colors", docs: Self.docs())
            try await launch.user.sees(.text("Every line"))
            try await launch.user.sees(.text("Color shows what a line means"))
            try launch.quits()
        }

        @Test(arguments: [("0024.1.1 Warning", "Battery is low", false), ("0024.3.1 Unknown", "Nobody knows", true)])
        func test0024_3(page: String, board: String, hasDocs: Bool) async throws {
            let launch = try Self.opens(page, docs: hasDocs ? Self.docs() : nil)
            try await launch.user.sees(.text(board))
            try await launch.user.doesNotSee(Self.bar)
            try launch.quits()
        }

        /// How far below the top of the screen `text` starts and ends. The Mac measures up from the bottom.
        static func span(of text: String, in launch: Launch) async throws -> ClosedRange<CGFloat> {
            let frame = try await launch.user.sees(.text(text)).frame
            #if os(macOS)
                let height = launch.screen.window.size.points.height
                return (height - frame.maxY)...(height - frame.minY)
            #else
                return frame.minY...frame.maxY
            #endif
        }

        @Test func test0024_4() async throws {
            func middle(_ span: ClosedRange<CGFloat>) -> CGFloat { (span.lowerBound + span.upperBound) / 2 }
            // A page without a sentence centers its board in the whole pane.
            let bare = try Self.opens("0024.3.1 Unknown", docs: Self.docs())
            let whole = try await Self.span(of: "Nobody knows", in: bare)
            try bare.quits()

            let lines = (1...18).map { "line \($0) of the entry stays in Orange" }
            let sentence = "When it warns me, \(lines.formatted(.list(type: .and)))."
            let launch = try Self.opens("0024.1.1 Warning", docs: Self.docs(lines))
            let board = try await Self.span(of: "Battery is low", in: launch)
            let start = try await Self.span(of: sentence, in: launch)
            // The board is centered between the bar and the pane's end, so its middle gives the bar's end.
            let barEnd = 2 * middle(board) - launch.screen.window.size.points.height
            #expect(barEnd <= middle(whole) + 1)
            #expect(start.upperBound > barEnd)
            try await launch.user.scrolls(.down)
            try await launch.user.scrolls(.down)
            let end = try await Self.span(of: sentence, in: launch)
            #expect(end.upperBound <= barEnd)
            try launch.quits()
        }

        /// Puts the cursor in the sidebar's search field, which a click does. VoiceOver's press does
        /// nothing on the Mac's field.
        static func choosesSearch(_ launch: Launch) async throws {
            #if os(macOS)
                try await launch.user.sees(.role(.searchField, ""))
                let views = NSApplication.shared.windows.compactMap(\.contentView?.superview)
                let field = try #require(views.lazy.compactMap(searchField).first)
                #expect(field.window?.makeFirstResponder(field) == true)
            #else
                try await launch.user.taps(.role(.searchField, StorybookWords.search))
            #endif
        }

        #if os(macOS)
            private static func searchField(in view: NSView) -> NSSearchField? {
                view as? NSSearchField ?? view.subviews.lazy.compactMap(searchField).first
            }
        #endif

        @Test func test0024_5() async throws {
            let launch = try Launch(.debug, requirements: Self.docs(), pages: { Self.pages })
            try await launch.opensStorybook()
            try await launch.user.sees(.button("Warning"))
            try await Self.choosesSearch(launch)
            try await launch.user.types("dates an entry")
            try await launch.user.doesNotSee(.button("Warning"))
            try await launch.user.sees(.button("Date"))
            try launch.quits()
        }
    }
}
