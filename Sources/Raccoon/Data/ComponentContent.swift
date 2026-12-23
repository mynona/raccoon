import HTML
import SGML
import WebBuilders

/// Content that a component injects into its panel or body.
public enum ComponentContent: Sendable {
    /// Raw HTML. Rendered in the page language; it has no live-switch marker (it is raw markup).
    case html(LocalizedText)
    /// Markdown rendered through the markdown parser, in the page language; it has no live-switch marker.
    case markdown(LocalizedText)
    /// Array of SGML/HTML element nodes.
    case element([any SGML.Element])

    /// Convenience builder for element content.
    public static func element(
        @Builder<SGML.Element> _ content: () -> [any SGML.Element]
    ) -> ComponentContent {
        .element(content())
    }

    /// Whether the content payload is empty.
    public var isEmpty: Bool {
        switch self {
        case .html(let html): html.english.isEmpty
        case .markdown(let markdown): markdown.english.isEmpty
        case .element(let elements): elements.isEmpty
        }
    }

    /// Renders the content. HTML and Markdown are wrapped in a `div` that gets the given class;
    /// elements are returned as they are.
    @Builder<Element>
    func render(htmlClass: String? = nil, markdownClass: String? = nil) -> [Element] {
        switch self {
        case .html(let html):
            Div { InlineText(html.resolved, isRaw: true) }
                .if(htmlClass != nil) {
                    $0.addClass(htmlClass ?? "")
                }
        case .markdown(let markdown):
            Div {
                InlineText(renderMarkdownAsHTML(markdown.resolved), isRaw: true)
            }
            .if(markdownClass != nil) {
                $0.addClass(markdownClass ?? "")
            }
        case .element(let elements):
            elements
        }
    }
}
