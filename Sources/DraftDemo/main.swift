import DraftHighlighter
import Foundation

// Fixed, fictional examples. The demo never reads user text.
let source = "On May 8, 2099 at 9:30 AM, weigh a 2.5 mg sample. Repeat every 2 hours for 3 days."
let draft = "On May 8, 2099 at 9:30 AM, weigh a 25 mg sample. Repeat every 2 hours for 3 days."
let marked = DraftHighlighter.highlight(draft)
let html = CommandLine.arguments.dropFirst().first == "--html"

func escape(_ text: String) -> String {
    text.replacingOccurrences(of: "&", with: "&amp;")
        .replacingOccurrences(of: "<", with: "&lt;")
        .replacingOccurrences(of: ">", with: "&gt;")
}

var preview = ""
var count = 0
for run in marked.runs {
    let phrase = String(marked[run.range].characters)
    if let kind = run[DraftHighlighter.Highlight.self] {
        count += 1
        preview += html
            ? "<span title=\"\(kind.rawValue)\">\(escape(phrase))</span>"
            : "[\(phrase)]"
    } else {
        preview += html ? escape(phrase) : phrase
    }
}

if html {
    let template = try String(contentsOf: Bundle.module.url(forResource: "preview", withExtension: "html")!,
                              encoding: .utf8)
    print(template.replacingOccurrences(of: "{{SOURCE}}", with: escape(source))
        .replacingOccurrences(of: "{{DRAFT}}", with: preview)
        .replacingOccurrences(of: "{{COUNT}}", with: String(count)), terminator: "")
} else {
    print("Source\n\(source)\n\nDraft · \(count) phrases to review\n\(preview)")
}
