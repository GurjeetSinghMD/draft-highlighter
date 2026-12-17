import Foundation

/// Finds phrases worth checking in English drafts. A match says nothing about correctness.
public enum DraftHighlighter {
    public enum Kind: String, CaseIterable, Sendable {
        case quantity, frequency, date, duration, time
    }

    /// Read this attribute on a run to choose a style for that phrase.
    public enum Highlight: AttributedStringKey {
        public typealias Value = Kind
        public static let name = "DraftHighlighter.Highlight"
    }

    /// Tags phrases without modifying the underlying text or prescribing colors.
    public static func highlight(_ text: String) -> AttributedString {
        var draft = AttributedString(text)
        for match in matches(in: text) {
            guard let start = AttributedString.Index(match.range.lowerBound, within: draft),
                  let end = AttributedString.Index(match.range.upperBound, within: draft)
            else { continue }
            draft[start..<end][Highlight.self] = match.kind
        }
        return draft
    }

    public struct Match: Equatable, Sendable {
        public let kind: Kind
        /// Apply only to the original, unmodified input.
        public let range: Range<String.Index>
    }

    /// Returns non-overlapping ranges in reading order. The earliest start wins.
    /// When two matches start together, prefer the longer phrase.
    public static func matches(in text: String) -> [Match] {
        let full = NSRange(text.startIndex..<text.endIndex, in: text)
        var hits: [Match] = []
        for (kind, pattern) in rules {
            for match in pattern.matches(in: text, range: full) {
                guard let range = Range(match.range, in: text) else { continue }
                hits.append(Match(kind: kind, range: range))
            }
        }
        hits.sort { left, right in
            if left.range.lowerBound == right.range.lowerBound {
                return left.range.upperBound > right.range.upperBound
            }
            return left.range.lowerBound < right.range.lowerBound
        }
        var end = text.startIndex
        return hits.filter { hit in
            guard hit.range.lowerBound >= end else { return false }
            end = hit.range.upperBound
            return true
        }
    }

    // Patterns are fixed at build time. A malformed rule is a programming error.
    private static let rules: [(Kind, NSRegularExpression)] = {
        // Keep common fractions and decimals together, including a leading decimal point.
        let number = #"(?<![\w.,/])(?:\d+/\d+|(?:\d{1,3}(?:,\d{3})+|\d+)(?:\.\d+)?|\.\d+)"#
        let patterns: [(Kind, String)] = [
            (.quantity, number + #"\s?(?:mg/(?:day|kg|dose)|mg|mcg|µg|mL|g|kg|IU|units?|tablets?|pills?|drops?)\b"#),
            (.frequency, #"\b(?:BID|TID|QID|qhs|qAM|qPM|q\d+h|PRN|q\.?d|stat)\b"#),
            (.frequency, #"\b(?:once|twice|three times|four times|five times)\s+(?:daily|a day|per day|weekly|a week|per week|nightly)\b"#),
            (.frequency, #"\bevery\s+\d+\s*(?:hours?|hrs?|days?|weeks?)\b"#),
            (.frequency, #"\bas\s+needed\b"#),
            (.date, #"\b\d{1,2}([/-])\d{1,2}\1(?:\d{4}|\d{2})\b"#),
            (.date, #"\b(?:January|February|March|April|May|June|July|August|September|October|November|December)\s+\d{1,2},?\s+\d{4}\b"#),
            (.duration, number + #"\s+(?:days?|weeks?|months?|years?|hours?|hrs?|minutes?|mins?)\b"#),
            (.quantity, number + #"\s+(?:doses?|refills?)\b"#),
            (.time, #"\b\d{1,2}(?::\d{2})?\s*(?:am|pm)\b"#),
            (.time, #"\b\d{1,2}:\d{2}\b"#),
            (.time, #"\b(?:at\s+bedtime|bedtime|morning|afternoon|evening|nighttime|night|noon|midnight|with\s+meals?|with\s+food|before\s+bed|after\s+dinner|at\s+lunch|at\s+breakfast|at\s+dinner|breakfast|lunch|dinner)\b"#)
        ]
        return patterns.map { kind, source in
            (kind, try! NSRegularExpression(pattern: source, options: [.caseInsensitive]))
        }
    }()
}
