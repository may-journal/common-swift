import Storybook
import StorybookKit
import SwiftUI

/// A page under the sentence Storybook draws from this repo's own docs, so it holds only its sample.
/// The package's tests hold requirement 0024's other pages.
enum StorybookSentencePage {
    @MainActor static var pages: [BookPage] {
        [BookPage(title: "0024.4.1 Long sentence") { sample }]
    }

    private static var sample: some View {
        StorybookBadgeView(nil, id: "0012.4", label: DemoStorybook.sample(of: .storybook))
            .padding()
    }
}
