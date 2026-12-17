import DraftHighlighter
import Foundation
import Testing

private typealias Kind = DraftHighlighter.Kind

private func phrases(_ text: String) -> [String] {
    DraftHighlighter.matches(in: text).map { String(text[$0.range]) }
}

@Test(arguments: [
    ("2.5 mg", Kind.quantity), ("25 mg/kg", .quantity), ("10 mg/day", .quantity),
    (".5 mg", .quantity), ("1/2 tablet", .quantity), ("1,200 mg", .quantity),
    ("1.5 days", .duration), ("1/4 hour", .duration),
    ("1 mg/dose", .quantity), ("3 tablets", .quantity), ("12 µg", .quantity),
    ("1 drop", .quantity), ("2mL", .quantity), ("3 refills", .quantity),
    ("1 dose", .quantity), ("QID", .frequency), ("q6h", .frequency),
    ("twice daily", .frequency), ("three times a week", .frequency),
    ("every 2 hours", .frequency), ("as needed", .frequency),
    ("05/08/2099", .date), ("5-8-99", .date), ("May 8, 2099", .date),
    ("3 days", .duration), ("10 mins", .duration), ("8 months", .duration),
    ("9:30 AM", .time), ("14:45", .time), ("7pm", .time), ("at bedtime", .time),
    ("before bed", .time), ("with meals", .time), ("MIDNIGHT", .time)
])
private func readsCompletePhrase(_ sample: String, _ kind: Kind) {
    let text = "📚 [\(sample)]."
    #expect(phrases(text) == [sample])
    let marked = DraftHighlighter.highlight(text)
    let tags = marked.runs.compactMap { $0[DraftHighlighter.Highlight.self] }
    #expect(tags == [kind])
    let values = marked.runs.filter { $0[DraftHighlighter.Highlight.self] != nil }
        .map { String(marked[$0.range].characters) }
    #expect(values == [sample])
}

@Test(arguments: ["", "No numbers here.", "QIDs", "Bidding opens", "afternoonish",
                  "A123mg", "May I?", "noontime", "1 daydream", "5/8-99"])
func leavesUnmatchedTextAlone(_ text: String) {
    #expect(phrases(text).isEmpty)
    #expect(DraftHighlighter.highlight(text) == AttributedString(text))
}

@Test func resolvesOverlapsInReadingOrder() {
    let text = "9:30 AM every 2 hours for 3 days. 9:30 AM."
    #expect(phrases(text) == ["9:30 AM", "every 2 hours", "3 days", "9:30 AM"])
}

@Test func preservesOriginalBytesAndBoundaries() {
    let text = "👩🏾‍💻 Cafe\u{301} — 3 days\r\n✨ 9:30 am\t12\u{00a0}mg. 早上 🧑‍🎨"
    let marked = DraftHighlighter.highlight(text)
    #expect(phrases(text) == ["3 days", "9:30 am", "12\u{00a0}mg"])
    #expect(Array(String(marked.characters).utf8) == Array(text.utf8))
}

@Test func repeatsAcrossLongDraft() {
    let text = String(repeating: "Check at noon, then at 14:30. ", count: 250)
    #expect(phrases(text).count == 500)
}

@Test func flagsShapesEvenWhenValuesAreImpossible() {
    #expect(phrases("99/99/2099 at 25:61") == ["99/99/2099", "25:61"])
}
