import Foundation

/// What a page says when a branch lacks its words or its content.
extension StorybookWords {
    /// "0001.2.9 is not in the requirement docs.": the page names a branch the docs lack.
    public static func unknownBranch(_ id: String) -> String {
        String(
            localized: "sentence.branch.unknown", defaultValue: "\(id) is not in the requirement docs.",
            bundle: .module,
            comment: "Error on a Storybook page: the ID of a requirement branch the docs do not hold")
    }

    /// "This page shows nothing for this branch.": the docs hold a branch the page leaves out.
    public static var emptyBranch: String {
        String(
            localized: "sentence.branch.empty", defaultValue: "This page shows nothing for this branch.",
            bundle: .module,
            comment: "Error on a Storybook page: it left out one branch of its requirement")
    }

    /// The build bundled no docs, so no branch has words.
    public static var noRequirements: String {
        String(
            localized: "sentence.branch.noDocs",
            defaultValue: "This build has no requirement docs. Add the StorybookHistory plugin to the app.",
            bundle: .module,
            comment: "Error on a Storybook page: the app was built without the plugin that bundles the docs")
    }
}
