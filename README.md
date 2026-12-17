# Draft Highlighter

A Swift library that highlights phrases for a reader to double-check. It marks dates, times, quantities, durations and frequency phrases while preserving the original wording. Twelve local rules do the matching. No models, network calls or third-party packages are required.

## Try the offline exercise

[Download the ZIP](https://github.com/GurjeetSinghMD/draft-highlighter/archive/refs/heads/main.zip), unzip it and open `demo.html` in your browser. Use **Highlight 5 phrases** to switch the marks on and off. Open **Reveal the change** after comparing the two passages.

| Source | Draft with highlights |
|---|---|
| On May 8, 2099 at 9:30 AM, weigh a 2.5 mg sample. | On **May 8, 2099** at **9:30 AM**, weigh a **25 mg** sample. |

The date and time agree. A missing decimal makes the quantity ten times larger. The highlighter marks all three phrases in this excerpt. A reader has to decide which one needs correcting.

The browser example displays the output of a Swift run on a fixed, fictional draft. It accepts no input. Its answer is written for this exercise.

## Build and test

Use a Swift 6 toolchain. Run these commands in the package directory.

```sh
swift test
swift run draft-demo
swift run draft-demo --html > preview.html
```

The terminal demo puts brackets around each match. The last command regenerates the offline exercise. The package and demo were tested with Swift 6.1.2 on Linux. A native macOS build has yet to be verified.

## Use the library

Add the local package to a Swift project and link the `DraftHighlighter` product. Use `matches(in:)` to get the ranges in reading order.

```swift
import DraftHighlighter

let text = "Check the scale at 9:30 AM every 2 hours."
for match in DraftHighlighter.matches(in: text) {
    print(match.kind.rawValue, text[match.range])
}
// time 9:30 AM
// frequency every 2 hours
```

Use the ranges only with the original string. Recompute them after editing. Earlier phrases take priority, and a longer phrase wins when two start together. For example, `every 2 hours` produces a single frequency match.

For rich text, `highlight(_:)` returns a Foundation `AttributedString`. Each marked run carries a category your interface can use to choose a style.

```swift
let marked = DraftHighlighter.highlight(text)
for run in marked.runs {
    if let kind = run[DraftHighlighter.Highlight.self] {
        print(kind.rawValue, String(marked[run.range].characters))
    }
}
```

## Limits

The patterns recognize selected English phrases, numeric dates in month/day/year form, and some abbreviations and units. They can miss or partially match a phrase. They can also mark impossible dates, invalid times or routine words. The library cannot compare sources, detect errors, validate doses or establish that a draft is complete. Check every detail against the original.

## License and support

By [Gurjeet Singh](https://github.com/GurjeetSinghMD).

Released under the [MIT License](./LICENSE). The software is provided “as is,” without warranty of any kind. It provides no medical or legal advice and does not guarantee privacy, security or HIPAA compliance.

The authors provide code only, with no hosting, monitoring or support service. No business associate agreement (BAA) is offered or created by this license. You are responsible for testing your deployment and obtaining any agreements it requires.

Use synthetic examples only. Never send patient information, real form entries, credentials, logs or screenshots to the authors or post them in issues, discussions or pull requests.
