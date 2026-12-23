/// The ID a page's name starts with. It is an acceptance's, such as "0006.3" in "0006.3 unlocked",
/// or one WHEN's, such as "0006.3.2" in "0006.3.2 locked", whose page is nested under its acceptance.
public struct StorybookPageID: Hashable, Comparable, CustomStringConvertible, Sendable {
    /// The ID as the name spells it.
    public let description: String

    /// Reads the ID, or nil when the name starts with none.
    public init?(pageName: String) {
        guard let match = pageName.prefixMatch(of: /[0-9]{4}\.[0-9]+(?:\.[0-9]+)?(?= |$)/) else { return nil }
        description = String(match.output)
    }

    /// The acceptance's own ID: "0006.3" for both forms.
    public var acceptance: String {
        description.split(separator: ".").prefix(2).joined(separator: ".")
    }

    /// Whether the ID names one WHEN rather than its whole acceptance.
    public var isNested: Bool { description != acceptance }

    /// Orders by each number, so 0006.3.10 follows 0006.3.9.
    public static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.numbers.lexicographicallyPrecedes(rhs.numbers)
    }

    private var numbers: [Int] { description.split(separator: ".").compactMap { Int($0) } }
}
