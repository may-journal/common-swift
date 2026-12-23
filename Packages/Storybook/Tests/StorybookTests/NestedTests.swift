import Storybook
import SwiftUI
import Testing
import UITestingLibrary

/// Requirement 0020: a page named by one WHEN's ID belongs under its acceptance.
extension StorybookTests.Grouping {
    @Test func test0020_8() async throws {
        let names = ["0020.2 full", "0020.1.10 Page", "0020.1.9 Page", "0020.1.2 Warning"]
        let ids = names.compactMap(StorybookPageID.init(pageName:)).sorted()
        #expect(ids.map(\.description) == ["0020.1.2", "0020.1.9", "0020.1.10", "0020.2"])
        #expect(ids.map(\.acceptance) == ["0020.1", "0020.1", "0020.1", "0020.2"])
        #expect(ids.map(\.isNested) == [true, true, true, false])
        #expect(StorybookPageID(pageName: "0020.1.2.3 Page") == nil)

        let nested = try #require(ids.first)
        let docs = StorybookRequirements(
            titles: [:],
            branches: [
                .init(id: "0020.1.1", when: "I read a date", thens: ["it is in Meta"]),
                .init(id: nested.description, when: "I read a warning", thens: ["it is in Orange", "it stays"])
            ],
            names: ["0020.1": "Color"])
        #expect(docs.heading(of: nested.acceptance) == "0020.1 Color")
        let bare = StorybookRequirements(titles: [:], branches: [])
        #expect(bare.heading(of: nested.acceptance) == nested.acceptance)

        let card = try Screen.render {
            StorybookAcceptanceCard(nested.description, history: nil, requirements: docs)
        }
        try await User(card).sees(.text("0020.1.2, it is in Orange, it stays"))
        try card.close()
    }
}
