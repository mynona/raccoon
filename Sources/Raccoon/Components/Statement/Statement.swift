import HTML
import SGML
import SVG
import WebBuilders

/// A large statement with a semibold title and separate text.
public struct Statement: TemplateRepresentable {
    let data: StatementData
    typealias styles = StatementStyles

    public init(
        _ data: StatementData
    ) {
        self.data = data
    }

    func contentAsHTML() -> String? {
        guard let content = data.content, !content.english.isEmpty else { return nil }
        let html = renderMarkdownAsHTML(content.resolved)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return html.isEmpty ? nil : html
    }

    @Builder<Element>
    public func render() -> [Element] {

        let text = contentAsHTML()
        let hasTitle = data.title?.english.isEmpty == false

        // The renderer escapes nothing and the title is content (for example from the CMS), so it is escaped here.
        Div {
            if let title = data.title, !title.english.isEmpty {
                P(JavaScriptEscaper.htmlAttributeEscape(title.resolved))
                    .localized(title)
                    .class(styles.title)
            }
            if let text {
                Div {
                    InlineText(text, isRaw: true)
                }
                .class(hasTitle ? "\(styles.content) \(styles.contentSpacing)" : styles.content)
            }
            if !hasTitle && text == nil {
                P {}
            }
        }
        .class(styles.container)
        .if(data.id != nil) {
            $0.id(JavaScriptEscaper.htmlAttributeEscape(data.id ?? ""))
        }
    }
}
