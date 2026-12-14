import HTML
import SGML
import SVG
import WebBuilders

/// A large statement: a semibold title followed by a text, in one paragraph.
public struct Statement: TemplateRepresentable {
    let data: StatementData
    typealias styles = StatementStyles

    public init(
        _ data: StatementData
    ) {
        self.data = data
    }

    /// The markdown as inline HTML: a statement is one paragraph, so the paragraph tags of the renderer are removed.
    func contentAsInlineHTML() -> String? {
        guard let content = data.content, !content.english.isEmpty else { return nil }
        let html = renderMarkdownAsHTML(content.resolved)
            .replacingOccurrences(of: "<p>", with: "")
            .replacingOccurrences(of: "</p>", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return html.isEmpty ? nil : html
    }

    @Builder<Element>
    public func render() -> [Element] {

        let text = contentAsInlineHTML()

        // The renderer escapes nothing and the title is content (for example from the CMS), so it is escaped here.
        P {
            if let title = data.title, !title.english.isEmpty {
                Span(JavaScriptEscaper.htmlAttributeEscape(title.resolved))
                    .localized(title)
                    .class(styles.title)
            }
            if let text {
                InlineText(data.title == nil ? text : " \(text)", isRaw: true)
            }
        }
        .class(styles.container)
        .if(data.id != nil) {
            $0.id(JavaScriptEscaper.htmlAttributeEscape(data.id ?? ""))
        }
    }
}
