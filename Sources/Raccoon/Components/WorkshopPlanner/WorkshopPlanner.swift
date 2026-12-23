import HTML
import SGML
import SVG
import WebBuilders

public struct WorkshopPlanner: TemplateRepresentable {
    let data: WorkshopPlannerData
    typealias styles = WorkshopPlannerStyles
    typealias buttonStyles = ActionButtonStyles

    private static let prototypeYourWorkshop = LocalizedText(
        "workshopplanner.prototype",
        "Prototype your workshop"
    )
    private static let closeWorkshopPlanner = LocalizedText(
        "workshopplanner.close",
        "Close workshop planner"
    )

    public init(_ data: WorkshopPlannerData = WorkshopPlannerData()) {
        self.data = data
    }

    @Builder<Element>
    private func showKeyboardKeys() -> [Element] {
        DebugComment("WorkshopPlanner keyboard keys")
        Div {
            KeyboardKey(KeyboardKeyData(key: .text("esc"))).render()
        }
        .class(
            "flex items-stretch items-center space-x-2 h-8 absolute left-5 top-8 z-20"
        )
        .addClass(styles.textColorKeyboardKeys)
    }

    @Builder<Element>
    private func showCloseButton() -> [Element] {
        DebugComment("WorkshopPlanner close button")
        Button {
            Svg.icon(.x_lg, width: 20, height: 20)
                .setAttribute(name: "role", value: "presentation")
        }
        .type(.button)
        .setAttribute(name: "x-on:click", value: "close()")
        .localized(.ariaLabel, Self.closeWorkshopPlanner)
        .setAttribute(name: "x-ref", value: "closePlanner")
        .class(
            "absolute right-5 top-12 z-20 flex rounded-full -translate-y-1/2 items-center justify-center p-2 transition"
        )
        .addClass(buttonStyles.iconButton)
        .addClass(styles.backgroundColorIcon)
    }

    @Builder<Element>
    public func render() -> [Element] {
        DebugComment("WorkshopPlanner")
        Script()
            .src("/js/raccoon-workshop-planner.js")
            .setAttribute(name: "type", value: "text/javascript")

        Div {
            ActionButton(
                ActionButtonData(
                    id: data.id.map { "\($0)-trigger" },
                    clickAction: "open()",
                    label: data.buttonLabel ?? Self.prototypeYourWorkshop,
                    htmlType: .button,
                    buttonType: data.buttonType,
                    size: data.size,
                    hasFullWidth: data.hasFullWidth,
                    contentTracker: data.contentTracker
                )
            )
            .render()

            Div {
                Div {
                    showKeyboardKeys()
                    showCloseButton()

                    Div {
                        Div {
                            Div {}
                                .setAttribute(name: "x-ref", value: "plannerRoot")
                                .flagAttribute("data-workshop-planner-root")
                        }
                        .class(styles.panel)
                    }
                    .class("min-h-full flex flex-col justify-center px-4 pt-20 pb-8 md:px-8")
                }
                .class("relative min-h-full")
            }
            .flagAttribute("x-cloak")
            .class("fixed w-full h-full inset-0 z-50 overflow-y-auto")
            .addClass(styles.backdrop)
            .setAttribute(name: "x-show", value: "isOpen")
            .setAttribute(name: "x-trap.noscroll", value: "isOpen")
            .setAttribute(name: "role", value: "dialog")
            .setAttribute(name: "aria-modal", value: "true")
            .localized(.ariaLabel, Self.prototypeYourWorkshop)
        }
        .id(data.id)
        .setAttribute(
            name: "x-data",
            value: "workshopPlannerLightbox(\(JavaScriptEscaper.htmlAttributeEscape(data.jsonConfig)))"
        )
        .setAttribute(
            name: "@keyup.escape.window",
            value: "closeIfOpen()"
        )
    }
}
