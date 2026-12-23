#if os(macOS)
    import Foundation

    /// Reads the requirement docs on disk into `StorybookRequirements`, as the StorybookHistory
    /// build plugin does. It never asks git, so an uncommitted doc and a shallow clone read the same.
    public enum StorybookRequirementsReader {
        /// The titles and branches of the docs nearest `directory`. A folder without docs has none.
        public static func read(_ directory: URL) -> StorybookRequirements {
            let body = docs(above: directory).map(files).map { files in
                files.compactMap { try? String(contentsOf: $0, encoding: .utf8) }.joined(separator: "\n")
            }
            return StorybookRequirementDoc.requirements(in: body ?? "")
        }

        /// The docs folder in `directory` or the first folder above it, up to the repo's root.
        private static func docs(above directory: URL) -> URL? {
            var folder = directory.standardizedFileURL
            while true {
                let docs = folder.appending(path: StorybookHistoryReader.docs)
                if exists(docs) { return docs }
                if folder.path == "/" || exists(folder.appending(path: ".git")) { return nil }
                folder.deleteLastPathComponent()
            }
        }

        /// The docs in `folder` by name, leaving out the template.
        private static func files(in folder: URL) -> [URL] {
            let names = (try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? []
            return names.filter { $0.hasSuffix(".md") && $0 != "template.md" }.sorted()
                .map { folder.appending(path: $0) }
        }

        private static func exists(_ url: URL) -> Bool {
            FileManager.default.fileExists(atPath: url.path)
        }
    }
#endif
