import SwiftUI

/// A page's sections for one acceptance, one for each WHEN branch in its requirement doc. The page
/// gives only IDs and content; the build's docs give the words, the order and any missing branch.
///
/// ```swift
/// StorybookBranches("0001.2") {
///     StorybookBranch("0001.2.1") { DateHeading() }
///     StorybookBranch("0001.2.3") { Text("Dinner at home") }
/// }
/// ```
public struct StorybookBranches: View {
    private let id: String
    private let requirements: StorybookRequirements?
    private let branches: [StorybookBranch]

    public init(
        _ id: String, requirements: StorybookRequirements? = .bundled,
        @StorybookBranchBuilder branches: () -> [StorybookBranch]
    ) {
        self.id = id
        self.requirements = requirements
        self.branches = branches()
    }

    public var body: some View {
        let sections = sections
        VStack(alignment: .leading, spacing: 24) {
            ForEach(sections.indices, id: \.self) { sections[$0] }
            if sections.isEmpty {
                StorybookBranchSection(id: id, requirements: requirements, content: nil)
            }
        }
    }

    /// The doc's branches in its order, with or without content, then content for any other ID.
    private var sections: [StorybookBranchSection] {
        let listed = requirements?.branches(of: id).map(\.id) ?? []
        let ordered = listed.flatMap { id -> [(id: String, content: AnyView?)] in
            let given = branches.filter { $0.id == id }
            return given.isEmpty ? [(id, nil)] : given.map { (id, $0.content) }
        }
        let others = branches.filter { !listed.contains($0.id) }.map { (id: $0.id, content: Optional($0.content)) }
        return (ordered + others).map {
            StorybookBranchSection(id: $0.id, requirements: requirements, content: $0.content)
        }
    }
}

/// One branch's section: its ID, its WHEN and THEN lines from the docs, then the page's content.
/// It draws alone too, where a page shows only one branch.
public struct StorybookBranch: View {
    let id: String
    let content: AnyView
    private let requirements: StorybookRequirements?

    public init(
        _ id: String, requirements: StorybookRequirements? = .bundled,
        @ViewBuilder content: () -> some View
    ) {
        self.id = id
        self.requirements = requirements
        self.content = AnyView(content())
    }

    public var body: some View {
        StorybookBranchSection(id: id, requirements: requirements, content: content)
    }
}

/// Collects the branches a page lists, also from an `if` or a `for`.
@resultBuilder
public enum StorybookBranchBuilder {
    public static func buildExpression(_ branch: StorybookBranch) -> [StorybookBranch] { [branch] }
    public static func buildBlock(_ branches: [StorybookBranch]...) -> [StorybookBranch] { branches.flatMap(\.self) }
    public static func buildArray(_ branches: [[StorybookBranch]]) -> [StorybookBranch] { branches.flatMap(\.self) }
    public static func buildOptional(_ branches: [StorybookBranch]?) -> [StorybookBranch] { branches ?? [] }
    public static func buildEither(first branches: [StorybookBranch]) -> [StorybookBranch] { branches }
    public static func buildEither(second branches: [StorybookBranch]) -> [StorybookBranch] { branches }
}

/// Draws one branch, or says in red why its words or its content are missing.
private struct StorybookBranchSection: View {
    let id: String
    let requirements: StorybookRequirements?
    let content: AnyView?

    var body: some View {
        let branch = requirements?.branch(id)
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: id)
                    .font(.headline.monospacedDigit())
                    .accessibilityAddTraits(.isHeader)
                if let branch {
                    line("WHEN", branch.when)
                    ForEach(branch.thens.indices, id: \.self) { line("THEN", branch.thens[$0]) }
                }
            }
            if let problem = problem(with: branch) {
                Label(problem, systemImage: "exclamationmark.triangle.fill")
                    .foregroundStyle(.red)
            }
            content
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func problem(with branch: StorybookRequirements.Branch?) -> String? {
        if requirements == nil { return StorybookWords.noRequirements }
        if branch == nil { return StorybookWords.unknownBranch(id) }
        return content == nil ? StorybookWords.emptyBranch : nil
    }

    private func line(_ keyword: String, _ markdown: String) -> some View {
        Text(AttributedString("\(keyword) ") + AttributedString(docWords: markdown))
            .font(.subheadline)
            .foregroundStyle(.secondary)
    }
}

extension AttributedString {
    /// A line as the doc words it. A web link in it opens; a link to another doc has nowhere to go.
    init(docWords markdown: String) {
        let options = MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        var words = (try? AttributedString(markdown: markdown, options: options)) ?? AttributedString(markdown)
        for run in words.runs where run.link?.scheme == nil { words[run.range].link = nil }
        self = words
    }
}
