import StorybookKit
import SwiftUI

extension StorybookCatalog {
    /// A page's WHEN and THEN lines from its requirement doc as one sentence, or its whole
    /// acceptance's name. Nil when the docs lack the page's ID.
    func sentence(of page: BookPage) -> String? {
        guard let id = Self.pageID(of: page) else { return nil }
        guard id.isNested else { return requirements?.names[id.acceptance].map(Self.plain) }
        guard let branch = requirements?.branch(id.description), !branch.thens.isEmpty else { return nil }
        return StorybookWords.sentence(when: Self.plain(branch.when), thens: branch.thens.map(Self.plain))
    }

    /// A doc's line without its Markdown or final period, so it can join a sentence.
    private static func plain(_ line: String) -> String {
        let words = String(AttributedString(docWords: line).characters)
        return words.hasSuffix(".") ? String(words.dropLast()) : words
    }
}

/// The sentence above a page's board, outside the device frame. It wraps, and scrolls once it
/// would pass `maxHeight`.
struct StorybookSentenceBar: View {
    let sentence: String
    let maxHeight: CGFloat

    var body: some View {
        StorybookCappedHeight(maxHeight: maxHeight) {
            ScrollView {
                Text(verbatim: sentence)
                    .font(.subheadline)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, StorybookLayout.gap)
                    .padding(.vertical, 10)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .background(.bar)
        .overlay(alignment: .bottom) { Divider() }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("storybook.page.sentence")
    }
}

/// Gives its one view the height it asks for at the width it gets, up to `maxHeight`.
private struct StorybookCappedHeight: Layout {
    let maxHeight: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let ideal = subviews.first?.sizeThatFits(.init(width: proposal.width, height: nil)) ?? .zero
        return CGSize(width: proposal.width ?? ideal.width, height: min(ideal.height, maxHeight))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews.first?.place(at: bounds.origin, proposal: .init(bounds.size))
    }
}
