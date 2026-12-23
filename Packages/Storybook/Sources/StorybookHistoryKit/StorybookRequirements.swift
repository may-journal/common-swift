import Foundation

/// The words of the requirement docs as they were on disk at build time: each doc's title, and
/// each acceptance's branches. A page names a branch by its ID, so its code never repeats them.
public struct StorybookRequirements: Codable, Equatable, Sendable {
    /// Each doc's title by its number, such as "Seeing the Storybook row" for "0006".
    public var titles: [String: String]
    /// Every acceptance's branches, in the order the docs list them.
    public var branches: [Branch]
    /// Each acceptance's whole text by its ID, which tells whether it changed since its commit.
    public var texts: [String: String]
    /// Each acceptance's name by its ID, such as "Color" for the item "1. Color". A bullet has none.
    public var names: [String: String]

    public init(
        titles: [String: String], branches: [Branch], texts: [String: String] = [:], names: [String: String] = [:]
    ) {
        self.titles = titles
        self.branches = branches
        self.texts = texts
        self.names = names
    }

    /// One WHEN of an acceptance and the THEN lines under it, as the doc's Markdown.
    public struct Branch: Codable, Equatable, Sendable {
        /// The acceptance's ID, a dot and the WHEN's place, such as "0006.3.1". Places count
        /// across the whole acceptance and a GIVEN adds none, so GIVENs sharing WHENs share IDs.
        public var id: String
        /// The words after WHEN, and those after each THEN.
        public var when: String
        public var thens: [String]

        public init(id: String, when: String, thens: [String]) {
            self.id = id
            self.when = when
            self.thens = thens
        }
    }

    /// The branch `id` names, or nil when the docs hold none.
    public func branch(_ id: String) -> Branch? {
        branches.first { $0.id == id }
    }

    /// The branches of the acceptance `id` names, in the doc's order.
    public func branches(of id: String) -> [Branch] {
        branches.filter { $0.id.hasPrefix("\(id).") }
    }

    /// The heading over the nested pages of an acceptance: its ID and name, or the ID alone when the
    /// docs name none.
    public func heading(of acceptance: String) -> String {
        names[acceptance].map { "\(acceptance) \($0)" } ?? acceptance
    }

    /// The file the build plugin writes and a host bundles.
    public static let resource = "storybook-requirements"

    /// The docs the app's build bundled, read once, or nil when the build ran no plugin.
    public static let bundled: StorybookRequirements? = {
        guard let url = Bundle.main.url(forResource: resource, withExtension: "json"),
            let data = try? Data(contentsOf: url)
        else { return nil }
        return try? JSONDecoder().decode(StorybookRequirements.self, from: data)
    }()
}
