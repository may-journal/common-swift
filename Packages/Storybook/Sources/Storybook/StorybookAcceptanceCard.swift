import SwiftUI

/// The page for an acceptance with no screen, such as a release rule, or for one WHEN of it. It shows
/// the ID and the bundled THEN lines, or the ID alone in a build without them.
public struct StorybookAcceptanceCard: View {
    private let id: String
    private let thens: [String]

    public init(
        _ id: String, history: StorybookHistory? = .bundled(), requirements: StorybookRequirements? = .bundled
    ) {
        self.id = id
        thens = requirements?.branch(id)?.thens ?? (history?.acceptances[id]?.then).map { [$0] } ?? []
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(verbatim: id)
                .font(.headline.monospacedDigit())
            ForEach(thens.indices, id: \.self) {
                Text(AttributedString(docWords: thens[$0]))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: 360, alignment: .leading)
        .padding(16)
        .background(.background.secondary, in: .rect(cornerRadius: 12))
        .accessibilityElement(children: .combine)
        .padding()
    }
}
