import Foundation

/// Reads titles from `# 0006 Title` lines, and acceptances from `- 0006.3` bullets, `SCENARIO: 0006.3`
/// gherkin lines, or the numbered items under `## Requirements`, where `3. Title` is acceptance 0006.3.
enum StorybookRequirementDoc {
    /// Each doc's title by its number, from its `# 0006 Seeing the Storybook row` line.
    static func titles(in body: String) -> [String: String] {
        var titles: [String: String] = [:]
        for line in body.split(whereSeparator: \.isNewline) {
            guard let match = line.wholeMatch(of: /# ([0-9]{4}) +(.+?)\s*/), titles[String(match.output.1)] == nil
            else { continue }
            titles[String(match.output.1)] = String(match.output.2)
        }
        return titles
    }

    /// Every doc's title and branches in `body`, the first of two acceptances with one ID.
    static func requirements(in body: String) -> StorybookRequirements {
        var seen: Set<String> = []
        let blocks = acceptances(in: body).filter { seen.insert($0.id).inserted }
        return StorybookRequirements(
            titles: titles(in: body), branches: blocks.flatMap(\.branches), texts: texts(in: body),
            names: Dictionary(blocks.map { ($0.id, $0.name) }) { first, _ in first }.filter { !$0.value.isEmpty })
    }

    /// Each acceptance's lines by its ID, the first of two with one ID. Indents and blank lines
    /// are left out, so laying a doc out afresh changes none.
    static func texts(in body: String) -> [String: String] {
        Dictionary(acceptances(in: body).map { ($0.id, $0.text) }) { first, _ in first }
    }

    /// One acceptance: its ID, name, all its lines, its Then line without "Then", and its branches.
    struct Block: Equatable {
        let id: String
        let name: String
        let text: String
        let then: String
        let branches: [StorybookRequirements.Branch]
    }

    /// Every acceptance in `body`, in the order the doc lists them.
    static func acceptances(in body: String) -> [Block] {
        var blocks: [Block] = []
        var id: String?
        var heading = ""
        var name = ""
        var lines: [Substring] = []
        func finish() {
            guard let id else { return }
            let text = text(heading, lines)
            blocks.append(Block(
                id: id, name: name, text: text, then: then(in: lines), branches: branches(of: id, in: lines)))
        }
        var inGherkin = false
        var place = Place()
        for line in body.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline) {
            let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
            place.read(line, trimmed)
            if inGherkin {
                if trimmed.hasPrefix("```") {
                    finish()
                    id = nil
                    inGherkin = false
                } else if let match = trimmed.wholeMatch(of: /SCENARIO:\s*([0-9]{4}\.[0-9]+)(?:\s+(.*))?/) {
                    finish()
                    id = String(match.output.1)
                    heading = trimmed
                    name = String(match.output.2 ?? "")
                    lines = []
                } else {
                    lines.append(line)
                }
            } else if trimmed.lowercased().hasPrefix("```gherkin") {
                finish()
                id = nil
                inGherkin = true
            } else if let found = place.item(of: line, trimmed) {
                finish()
                id = found.id
                heading = trimmed
                name = found.name
                lines = []
            } else if line.first == " " || line.first == "\t" {
                lines.append(line)
            } else if !trimmed.isEmpty {
                finish()
                id = nil
                lines = []
            }
        }
        finish()
        return blocks
    }

    /// An acceptance's heading and lines as one text, without indents and blank lines.
    private static func text(_ heading: String, _ lines: [Substring]) -> String {
        ([heading] + lines.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) })
            .filter { !$0.isEmpty }.joined(separator: "\n")
    }

    /// Where a line sits in the docs: the number from the current doc's `# 0006` title, and whether it is
    /// under that doc's `## Requirements`. Each H1 starts a new doc, as the docs arrive joined in one body.
    private struct Place {
        var number: String?
        var inRequirements = false
        private var inFence = false

        mutating func read(_ line: Substring, _ trimmed: String) {
            if trimmed.hasPrefix("```") {
                inFence.toggle()
            } else if !inFence, let heading = line.wholeMatch(of: /\ {0,3}(#{1,6})[ \t]+(.+?)(?:[ \t]+#+)?[ \t]*/) {
                let level = heading.output.1.count
                if level == 1 {
                    number = heading.output.2.wholeMatch(of: /([0-9]{4})\b.*/).map { String($0.output.1) }
                }
                if level <= 2 {
                    inRequirements = level == 2 && heading.output.2 == "Requirements"
                }
            }
        }

        /// The acceptance a `- 0006.3` bullet or an unindented `3. Title` item under Requirements starts.
        func item(of line: Substring, _ trimmed: String) -> (id: String, name: String)? {
            if let match = line.wholeMatch(of: /- ([0-9]{4}\.[0-9]+)\s*/) { return (String(match.output.1), "") }
            guard inRequirements, !inFence, let number, line.first != " ", line.first != "\t",
                let match = trimmed.wholeMatch(of: /([0-9]+)\. +(.+)/)
            else { return nil }
            return ("\(number).\(match.output.1)", String(match.output.2))
        }
    }

    /// The block's WHENs, numbered from 1 through every GIVEN, each with the THENs under it. An AND
    /// or BUT joins the WHEN or THEN above it as one sentence; one under a GIVEN is left out.
    private static func branches(of id: String, in lines: [Substring]) -> [StorybookRequirements.Branch] {
        var branches: [StorybookRequirements.Branch] = []
        var step = ""
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
            guard let match = trimmed.wholeMatch(
                of: /(?:- |[0-9]+\. )?(GIVEN|WHEN|THEN|AND|BUT|Given|When|Then|And|But) (.+)/)
            else { continue }
            let keyword = match.output.1.uppercased()
            let words = String(match.output.2)
            let joins = keyword == "AND" || keyword == "BUT"
            if !joins { step = keyword }
            if step == "WHEN", !joins {
                branches.append(.init(id: "\(id).\(branches.count + 1)", when: words, thens: []))
                continue
            }
            guard var branch = branches.popLast() else { continue }
            let more = " \(keyword.lowercased()) \(words)"
            switch step {
            case "WHEN": branch.when += more
            case "THEN" where joins: branch.thens.append((branch.thens.popLast() ?? "") + more)
            case "THEN": branch.thens.append(words)
            default: break
            }
            branches.append(branch)
        }
        return branches
    }

    /// The words after "Then" on the block's Then line. A Gherkin THEN takes the AND and BUT lines
    /// right under it, joined as one sentence.
    private static func then(in lines: [Substring]) -> String {
        var then: String?
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
            if let found = then {
                guard let match = trimmed.wholeMatch(of: /(AND|BUT) (.+)/) else { break }
                then = found + " \(match.output.1.lowercased()) \(match.output.2)"
            } else if let match = line.firstMatch(of: /- Then (.+)/) {
                return String(match.output.1)
            } else if let match = trimmed.wholeMatch(of: /(?:[0-9]+\. )?THEN (.+)/) {
                then = String(match.output.1)
            }
        }
        return then ?? ""
    }
}
