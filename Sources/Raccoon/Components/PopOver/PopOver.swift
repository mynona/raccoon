import HTML
import SGML
import SVG
import WebBuilders

/// A button that opens a small, non-modal panel with an arrow pointing to the button.
///
/// Opening, closing (Esc, click outside), stacking and keyboard order come from the native HTML
/// popover, so no Alpine scope is needed. The panel is placed with CSS anchor positioning.
/// `raccoon-pop-over.js` only turns the arrow to the side on which the panel ended up.
public struct PopOver: TemplateRepresentable {

    let data: PopOverData
    typealias styles = PopOverStyles

    private static let close = LocalizedText("popover.close", "Close")

    public init(_ data: PopOverData) {
        self.data = data
    }

    @Builder<Element>
    func showTrigger(id: String) -> [Element] {
        let isEnabled = data.state == .enabled
        let isIconButton = data.buttonType == .icon

        ActionButton(
            ActionButtonData(
                // Names the panel when it has no title
                id: isEnabled && data.title == nil
                    ? "\(JavaScriptEscaper.htmlAttributeEscape(id))-trigger" : nil,
                popoverTarget: isEnabled ? id : nil,
                label: isIconButton ? nil : data.label,
                ariaLabel: isIconButton ? data.label : nil,
                htmlType: .button,
                buttonType: data.buttonType,
                state: data.state,
                icon: data.icon ?? (isIconButton ? .info_circle : nil),
                contentTracker: data.contentTracker
            )
        )
        .render()
    }

    @Builder<Element>
    func showHeader(id: String) -> [Element] {
        Div {
            if let title = data.title {
                P(JavaScriptEscaper.htmlAttributeEscape(title.resolved))
                    .localized(title)
                    .id("\(JavaScriptEscaper.htmlAttributeEscape(id))-title")
                    .class(styles.title)
            }
            if data.hasCloseButton {
                ActionButton(
                    ActionButtonData(
                        popoverTarget: id,
                        popoverTargetAction: .hide,
                        ariaLabel: Self.close,
                        htmlType: .button,
                        buttonType: .icon,
                        icon: .x_lg
                    )
                )
                .render()
            }
        }
        .class(styles.header)
    }

    @Builder<Element>
    func showPanel(id: String) -> [Element] {
        let hasHeader = data.title != nil || data.hasCloseButton
        let escapedId = JavaScriptEscaper.htmlAttributeEscape(id)

        Div {
            Span {}
                .setAttribute(name: "aria-hidden", value: "true")
                .flagAttribute("data-popover-arrow")
                .class(styles.arrow)

            Div {
                if hasHeader {
                    showHeader(id: id)
                }
                Div {
                    data.content.render(
                        htmlClass: styles.contentProse,
                        markdownClass: styles.contentProse
                    )
                }
                .if(hasHeader) {
                    $0.class(styles.contentSpacing)
                }
            }
            .class(styles.body)
        }
        .id(escapedId)
        .setAttribute(name: "popover", value: "auto")
        .setAttribute(name: "role", value: "dialog")
        .setAttribute(
            name: "aria-labelledby",
            value: data.title == nil ? "\(escapedId)-trigger" : "\(escapedId)-title"
        )
        .flagAttribute("data-raccoon-popover")
        .class("\(styles.panel) \(styles.position(data.position)) \(styles.width(data.size))")
    }

    @Builder<Element>
    public func render() -> [Element] {
        let isEnabled = data.state == .enabled

        if isEnabled {
            Script()
                .src("/js/raccoon-pop-over.js")
                .setAttribute(name: "type", value: "text/javascript")
        }

        DebugComment("PopOver")
        let id = data.id ?? "popover-\(StableIdentifier.unique(data.label.english))"

        Div {
            showTrigger(id: id)
            if isEnabled {
                showPanel(id: id)
            }
        }
        .class(styles.container)
    }
}
