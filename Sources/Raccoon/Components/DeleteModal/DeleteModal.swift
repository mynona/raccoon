import HTML
import SGML
import SVG
import WebBuilders

public struct DeleteModal: TemplateRepresentable {
    let data: DeleteModalData
    typealias styles = DeleteModalStyles

    // The comma operator is not available in the CSP build, so the second assignment runs through ||
    private static let closeExpression = "(open = false) || ($store.modal = false)"

    private static let close = LocalizedText(
        "deletemodal.close",
        "Close delete dialog"
    )
    private static let title = LocalizedText("deletemodal.title", "Delete")
    private static let confirm = LocalizedText(
        "deletemodal.confirm",
        "Are you sure you want to delete this item?"
    )
    private static let warning = LocalizedText(
        "deletemodal.warning",
        "This action cannot be undone and all data will be irrevocably deleted."
    )
    private static let yes = LocalizedText(
        "deletemodal.yes",
        "Yes, delete"
    )
    private static let cancel = LocalizedText(
        "deletemodal.cancel",
        "Cancel"
    )

    public init(
        _ data: DeleteModalData
    ) {
        self.data = data
    }

    @Builder<Element>
    func showCloseButton() -> [Element] {
        Div {

            ActionButton(
                ActionButtonData(
                    action: nil,
                    bindAction: nil,
                    clickAction: Self.closeExpression,
                    method: nil,
                    label: nil,
                    ariaLabel: Self.close,
                    tooltip: nil,
                    tooltipPosition: nil,
                    htmlType: .button,
                    buttonType: .icon,
                    state: .enabled,
                    size: .xl,
                    hasFullWidth: false,
                    icon: .x_lg,
                    iconPosition: .left,
                    contentTracker: MatomoContentTracker(
                        name: "delete-modal",
                        piece: "button.close",
                        target: ""
                    )
                )
            )
            .render()
        }
        .class(DialogStyles.closeButtonAbsolutePosition)
    }

    @Builder<Element>
    func showDialogTitle() -> [Element] {
        Div {
            Span { Svg.icon(.exclamation_triangle, width: 24, height: 24) }
                .class("flex-initial")

            H2(Self.title.resolved)
                .localized(Self.title)
                .setAttribute(
                    name: ":id",
                    value: "$id('modal-title')"
                )
                .class("flex-initial")

        }
        .class("flex items-center space-x-4")
        .addClass(DialogStyles.title)

    }

    @Builder<Element>
    func showDialogBody() -> [Element] {
        Div {
            P(Self.confirm.resolved)
                .localized(Self.confirm)
                .addClass(styles.textColor)
            // One key for the whole sentence: the word order differs between languages
            P(Self.warning.resolved)
                .localized(Self.warning)
                .class("pt-4")
                .addClass(styles.textColor)
        }
        .class("mt-4 pr-4")

    }

    @Builder<Element>
    func showForm() -> [Element] {
        FormBuilder(
            FormBuilderData(
                id: StableIdentifier.unique("delete-modal"),
                action: data.deletionRedirect,
                method: .post,
                csrfToken: data.csrfToken,
                fields: [],
                actions: [
                    // Cancel on the left, the main action on the right
                    .button(
                        ActionButtonData(
                            action: "",
                            clickAction: Self.closeExpression,
                            method: .get,
                            label: Self.cancel,
                            htmlType: .button,
                            buttonType: .secondary,
                            hasFullWidth: true,
                            contentTracker: MatomoContentTracker(
                                name: "delete-modal",
                                piece: "button.cancel",
                                target: ""
                            )
                        )
                    ),
                    .button(
                        ActionButtonData(
                            action: data.deletionRedirect,
                            clickAction: Self.closeExpression,
                            method: .post,
                            label: Self.yes,
                            htmlType: .submit,
                            buttonType: .warning,
                            hasFullWidth: true,
                            contentTracker: MatomoContentTracker(
                                name: "delete-modal",
                                piece: "button.delete",
                                target: ""
                            )
                        )
                    ),
                ],
                layout: .dialog,
                isTracked: false
            )
        )
        .render()
    }

    @Builder<Element>
    public func render() -> [Element] {

        DebugComment("Delete modal")
        Script()
            .src("/js/raccoon-modal.js")
            .setAttribute(
                name: "type",
                value: "text/javascript"
            )
        Div {
            // Overlay
            Div {}
                .setAttribute(
                    name: "x-show",
                    value: "open"
                )
                .flagAttribute("x-transition.opacity")
                .class(styles.backdrop)

            // Dialog
            Div {
                Div {
                    showCloseButton()
                    showDialogTitle()
                    showDialogBody()
                    showForm()
                }
                .flagAttribute("x-on:click.stop")
                .setAttribute(
                    name: "x-trap.noscroll.inert",
                    value: "open"
                )
                .class(
                    """
                    relative z-100 mx-auto w-full max-w-2xl overflow-y-auto
                    """
                )
                .addClass(DialogStyles.backgroundColorWarning)
                .addClass(DialogStyles.backgroundBorderWarning)
                .addClass(DialogStyles.backgroundShadow)
                .addClass(DialogStyles.backgroundRadius)
                .addClass(DialogStyles.backgroundMargin)
                .addClass(DialogStyles.backgroundPadding)
                .addClass(DialogStyles.textFont)
                .addClass(styles.textColor)

            }
            .setAttribute(
                name: "x-show",
                value: "open"
            )
            .flagAttribute("x-transition")
            .setAttribute(
                name: "x-on:click",
                value: Self.closeExpression
            )
            .class(
                "fixed inset-0 z-10 flex min-h-screen items-center justify-center p-4 overflow-y-auto"
            )

        }
        .setAttribute(
            name: "x-show",
            value: "open"
        )
        .setAttribute(
            name: "x-on:keydown.escape.prevent.stop",
            value: "open = false"
        )
        .setAttribute(
            name: "role",
            value: "dialog"
        )
        .setAttribute(
            name: "aria-modal",
            value: "true"
        )
        .setAttribute(
            name: "x-id",
            value: "['modal-title']"
        )
        .setAttribute(
            name: ":aria-labelledby",
            value: "$id('modal-title')"
        )
        .flagAttribute("x-cloak")
        .class("fixed inset-0 z-50 overflow-y-auto")
    }
}
