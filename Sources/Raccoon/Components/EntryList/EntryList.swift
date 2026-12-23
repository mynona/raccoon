import HTML
import SGML
import SVG
import WebBuilders

/// A heading with a list of plain text entries. It is a real list (`ul`/`li`), named by its heading.
public struct EntryList: TemplateRepresentable {
    let data: EntryListData
    typealias styles = EntryListStyles

    public init(
        _ data: EntryListData
    ) {
        self.data = data
    }

    @Builder<Element>
    public func render() -> [Element] {

        let headingId: String? =
            if let title = data.title {
                JavaScriptEscaper.htmlAttributeEscape(
                    "\(data.id ?? StableIdentifier.unique(title.english))-heading"
                )
            }
            else {
                nil
            }

        // The renderer escapes nothing and entries are content (for example from the CMS), so they are escaped here.
        Div {
            if let title = data.title, let headingId {
                H2(JavaScriptEscaper.htmlAttributeEscape(title.resolved))
                    .localized(title)
                    .id(headingId)
                    .class(styles.heading)
            }
            Ul {
                for entry in data.entries {
                    Li(JavaScriptEscaper.htmlAttributeEscape(entry.resolved))
                        .localized(entry)
                        .class(styles.entry)
                }
            }
            .class(styles.list)
            .if(headingId != nil) {
                $0.setAttribute(name: "aria-labelledby", value: headingId ?? "")
            }
        }
        .class(styles.container)
    }
}
