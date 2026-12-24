import Storybook
import StorybookKit
import SwiftUI

/// The pages for branches drawn from the requirement docs. The first draws this repo's
/// own doc, and the error pages a small one.
enum StorybookBranchPage {
    @MainActor static var pages: [BookPage] {
        [
            BookPage(title: "0022.1 The doc's words") {
                sample {
                    StorybookBranches("0022.1") {
                        StorybookBranch("0022.1.1") { content }
                    }
                }
            },
            BookPage(title: "0022.2 Unknown ID") {
                sample {
                    StorybookBranch("0022.2.9", requirements: docs) { content }
                }
            },
            BookPage(title: "0022.3 Branch left out") {
                sample {
                    StorybookBranches("0001.1", requirements: docs) {
                        StorybookBranch("0001.1.2") { content }
                    }
                }
            },
            BookPage(title: "0022.4 No docs") {
                sample {
                    StorybookBranch("0022.4.1", requirements: nil) { content }
                }
            },
            BookPage(title: "0022.5 Branch IDs") { StorybookAcceptanceCard("0022.5") },
            BookPage(title: "0022.6 Docs on disk") { StorybookAcceptanceCard("0022.6") },
            BookPage(title: "0022.7 Titles on disk") { StorybookAcceptanceCard("0022.7") },
            BookPage(title: "0023.2 Alone or in the catalog") {
                sample {
                    StorybookBranch("0023.2.1") { content }
                }
            }
        ]
    }

    /// A small doc, so the error pages look the same in every build.
    private static let docs = StorybookRequirements(
        titles: ["0001": "Diary"],
        branches: [
            .init(id: "0001.1.1", when: "I open the diary", thens: ["it shows the date"]),
            .init(id: "0001.1.2", when: "I scroll", thens: ["the date stays", "older days show"])
        ])

    /// What a page gives for its branch.
    private static var content: some View {
        StorybookBadgeView(nil, id: "0012.4", label: DemoStorybook.sample(of: .storybook))
    }

    private static func sample(@ViewBuilder _ branches: () -> some View) -> some View {
        ScrollView {
            branches()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
        }
    }
}
