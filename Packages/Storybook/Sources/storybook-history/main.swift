import Foundation
import StorybookHistoryKit

// Writes the git history of a folder's repo, as the StorybookHistory plugin runs it.
// With `--requirements` it writes the words of the repo's docs on disk instead.
var arguments = Array(CommandLine.arguments.dropFirst())
let writesRequirements = arguments.first == "--requirements"
if writesRequirements { arguments.removeFirst() }
guard arguments.count == 2 else {
    FileHandle.standardError.write(
        Data("usage: storybook-history [--requirements] <folder> <output.json>\n".utf8))
    exit(2)
}
let folder = URL(filePath: arguments[0])
let output = URL(filePath: arguments[1])
try? FileManager.default.removeItem(at: output)
if writesRequirements {
    try StorybookHistory.encoder.encode(StorybookRequirementsReader.read(folder)).write(to: output)
} else if let history = StorybookHistoryReader.read(folder) {
    try StorybookHistory.encoder.encode(history).write(to: output)
} else {
    // The build expects the file, so an empty object stands for no history and shows no badges.
    try Data("{}".utf8).write(to: output)
}
