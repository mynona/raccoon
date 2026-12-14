import HTML
import SGML
import SVG
import WebBuilders

public struct InputList: TemplateRepresentable {
    var data: InputListData
    typealias styles = InputListStyles
    typealias inputFieldStyles = InputFieldStyles

    /// Messages that `raccoon-input-list.js` shows. The script asks the i18n store for them, so they are
    /// recorded here to land in the page dictionary.
    private static let scriptTexts: [LocalizedText] = [
        LocalizedText("inputlist.errInvalid", "Invalid value."),
        LocalizedText("inputlist.errEmpty", "Value cannot be empty."),
        LocalizedText("inputlist.errDuplicate", "This value already exists."),
    ]

    private static func recordScriptTexts() {
        for text in scriptTexts { text.recordUse() }
    }

    /// Only lists with a maximum use the limit texts and bindings, so unlimited lists render as before.
    private static let limitScriptText = LocalizedText(
        "inputlist.errMax",
        "At most {{n}} entries are allowed."
    )

    private var hasLimit: Bool { (data.maxEntries ?? 0) > 0 }

    private static let delete = LocalizedText("inputlist.delete", "Delete")
    private static let deleteValue = LocalizedText(
        "inputlist.deleteValue",
        "Delete value"
    )
    private static let add = LocalizedText("inputlist.add", "Add")
    private static let addValue = LocalizedText(
        "inputlist.addValue",
        "Add value"
    )
    private static let clearAll = LocalizedText(
        "inputlist.clearAll",
        "Clear All"
    )
    private static let clearAllValues = LocalizedText(
        "inputlist.clearAllValues",
        "Clear all values"
    )
    private static let editValue = LocalizedText(
        "inputlist.editValue",
        "Edit value"
    )
    private static let enterValue = LocalizedText(
        "inputlist.enterValue",
        "Enter value"
    )
    private static let addNewValue = LocalizedText(
        "inputlist.addNewValue",
        "Add new value"
    )
    private static let enterNewValue = LocalizedText(
        "inputlist.enterNewValue",
        "Enter new value"
    )
    private static let value = LocalizedText("inputlist.value", "Value")
    private static let reorderValue = LocalizedText("inputlist.reorderValue", "Reorder value")
    private static let moveUp = LocalizedText("inputlist.moveUp", "Move value up")
    private static let moveDown = LocalizedText("inputlist.moveDown", "Move value down")
    private static let moved = LocalizedText("simpletable.moved", "Moved {{key}} to position {{position}}.")

    private func jsonInitialValues() -> String {
        guard let values = data.values else { return "[]" }
        return JavaScriptEscaper.jsonEncode(values, fallback: "[]")
    }

    public init(
        _ data: InputListData
    ) {
        self.data = data
    }

    @Builder<Element>
    func showDeleteButton() -> [Element] {
        ActionButton(
            ActionButtonData(
                clickAction: "remove(index)",
                label: Self.delete,
                ariaLabel: Self.deleteValue,
                htmlType: .button,
                buttonType: .icon,
                icon: .trash3,
                contentTracker:
                    MatomoContentTracker(
                        name: "input-list",
                        piece: "button.delete",
                        target: ""
                    )
            )
        )
        .render()
    }

    @Builder<Element>
    func showMoveButton(up: Bool) -> [Element] {
        Button((up ? Self.moveUp : Self.moveDown).resolved)
        .type(.button)
        .localized(up ? Self.moveUp : Self.moveDown)
        .class(styles.moveButton)
        .setAttribute(name: "data-move", value: up ? "up" : "down")
        .setAttribute(name: "x-show", value: up ? "index > 0" : "index < values.length - 1")
        .setAttribute(name: "@click", value: up ? "moveBy(index, -1, $event)" : "moveBy(index, 1, $event)")
    }

    @Builder<Element>
    func showAddButton() -> [Element] {
        let button = ActionButton(
            ActionButtonData(
                clickAction: "add",
                bindDisabled: hasLimit ? "isFull" : nil,
                label: Self.add,
                ariaLabel: Self.addValue,
                htmlType: .button,
                buttonType: .icon,
                icon: .plus_circle,
                contentTracker: MatomoContentTracker(
                    name: "input-list",
                    piece: "button.add",
                    target: ""
                )
            )
        )
        if hasLimit {
            Div { button.render() }
                .setAttribute(
                    name: ":class",
                    value: "{ 'opacity-50 cursor-not-allowed': isFull }"
                )
        }
        else {
            button.render()
        }
    }

    @Builder<Element>
    func showClearAllButton() -> [Element] {
        ActionButton(
            ActionButtonData(
                clickAction: "clearAll",
                label: Self.clearAll,
                ariaLabel: Self.clearAllValues,
                htmlType: .button,
                buttonType: .icon,
                icon: .trash3,
                contentTracker: MatomoContentTracker(
                    name: "input-list",
                    piece: "button.clear-all",
                    target: ""
                )
            )
        )
        .render()
    }

    @Builder<Element>
    func showRowInput() -> [Element] {
        Div {
            // Input with icons
            Div {
                Input()
                    .type(.text)
                    .localized(.ariaLabel, Self.editValue)
                    .setAttribute(
                        name: "x-model",
                        value: "values[index]"
                    )
                    .setAttribute(
                        name: "@input",
                        value:
                            "validateExisting(index)"
                    )
                    .setAttribute(
                        name: "@blur",
                        value:
                            "validateExisting(index)"
                    )
                    .localized(.placeholder, Self.enterValue)
                    .addClass(inputFieldStyles.inputReset)
                    .addClass(inputFieldStyles.textColorInput)
                    .addClass(inputFieldStyles.textColorPlaceholder)

                // Error icon
                Div {
                    Span {
                        Svg.icon(.dash_circle)
                    }
                    .class(inputFieldStyles.textColorError)

                }
                .class(
                    "pointer-events-none absolute inset-y-0 right-0 flex items-center pr-4"
                )
                .setAttribute(
                    name: "x-show",
                    value: "rowErrors[index]"
                )

                // Success icon
                Div {
                    Svg.icon(.check_circle)
                        .class(inputFieldStyles.textColorSuccess)
                }
                .class(
                    "pointer-events-none absolute inset-y-0 right-0 flex items-center pr-4"
                )
                .setAttribute(
                    name: "x-show",
                    value: "rowValid[index]"
                )
            }
            .class("relative")
            .addClass(inputFieldStyles.inputContainerBorder)
            .addClass(inputFieldStyles.inputContainerHover)
            .addClass(inputFieldStyles.inputContainerFocus)
            .setAttribute(
                name: ":class",
                value: """
                      {
                        'border-1 \(inputFieldStyles.borderColorError)': rowErrors[index],
                        'border-1 \(inputFieldStyles.borderColorSuccess)': (!rowErrors[index] && rowValid[index]),
                        'border-1 \(inputFieldStyles.borderColorDefault)': (!rowErrors[index] && !rowValid[index])
                      }
                    """
            )

            // Error message
            Span {}
                .setAttribute(
                    name: "x-show",
                    value: "rowErrors[index]"
                )
                .setAttribute(
                    name: "x-text",
                    value: "rowErrors[index]"
                )
                .setAttribute(
                    name: "aria-live",
                    value: "polite"
                )
                .class("\(inputFieldStyles.textColorError)")
        }
    }

    @Builder<Element>
    func showAddInput() -> [Element] {
        Div {
            Div {
                Input()
                    .type(.text)
                    .setAttribute(
                        name: "x-model",
                        value: "newValue"
                    )
                    .if(hasLimit) {
                        $0.setAttribute(name: ":disabled", value: "isFull")
                    }
                    .localized(.ariaLabel, Self.addNewValue)
                    .setAttribute(
                        name: "@input",
                        value: "validateNew()"
                    )
                    .setAttribute(
                        name: "@keydown.enter.prevent",
                        value: "add"
                    )
                    .setAttribute(
                        name: "@keydown.escape.prevent",
                        value: "clearInput"
                    )
                    .localized(.placeholder, Self.enterNewValue)
                    .addClass(inputFieldStyles.inputReset)
                    .addClass(inputFieldStyles.textColorInput)
                    .addClass(inputFieldStyles.textColorPlaceholder)

                // Error icon
                Div {
                    Svg.icon(.dash_circle)
                        .class(inputFieldStyles.textColorError)
                }
                .class(
                    "pointer-events-none absolute inset-y-0 right-0 flex items-center pr-4"
                )
                .setAttribute(
                    name: "x-show",
                    value: "newError"
                )

                // Success icon
                Div {
                    Svg.icon(.check_circle)
                        .class(inputFieldStyles.textColorSuccess)
                }
                .class(
                    "pointer-events-none absolute inset-y-0 right-0 flex items-center pr-4"
                )
                .setAttribute(
                    name: "x-show",
                    value:
                        "newValue !== '' && !newError && regex.test(newValue)"
                )
            }
            .class("relative")
            .addClass(inputFieldStyles.inputContainerBorder)
            .addClass(inputFieldStyles.inputContainerHover)
            .addClass(inputFieldStyles.inputContainerFocus)
            .setAttribute(
                name: ":class",
                value: """
                      {
                        'border-1 \(inputFieldStyles.borderColorError)': (newError),
                        'border-1 \(inputFieldStyles.borderColorSuccess)': (newValue !== '' && !newError && regex.test(newValue)),
                        'border-1 \(inputFieldStyles.borderColorDefault)': (!newError && !(newValue !== '' && regex.test(newValue)))\(hasLimit ? ",\n                        'opacity-50 cursor-not-allowed': isFull" : "")
                      }
                    """
            )

            // Error message
            Span {}
                .setAttribute(
                    name: "x-show",
                    value: "newError"
                )
                .setAttribute(
                    name: "x-text",
                    value: "newError"
                )
                .setAttribute(
                    name: "aria-live",
                    value: "polite"
                )
                .class("mt-4")
                .addClass(inputFieldStyles.textColorError)
        }
    }

    @Builder<Element>
    func showTable() -> [Element] {
        Table {
            Thead {
                Tr {
                    Th("#")
                        .scope(.col)
                        .class(
                            "px-3 py-2 text-left w-px"
                        )
                        .addClass(inputFieldStyles.textColorDefault)

                    Th(Self.value.resolved)
                        .localized(Self.value)
                        .scope(.col)
                        .class(
                            "px-3 py-2 text-left w-full"
                        )
                        .addClass(inputFieldStyles.textColorDefault)

                    Th { showClearAllButton() }
                        .scope(.col)
                        .class("px-3 py-2 text-left w-full")
                }
            }

            Tbody {
                // Existing values
                Template {
                    Tr {
                        Td {
                            Span {}
                                .setAttribute(
                                    name: "x-text",
                                    value: "index + 1"
                                )
                        }
                        .class(
                            "py-4 px-3 py-2 align-top w-px flex items-start"
                        )
                        .addClass(inputFieldStyles.borderColorDefault)
                        .addClass(inputFieldStyles.textColorDefault)

                        Td { showRowInput() }
                            .class("py-4 px-3 py-2 w-full")

                        Td {
                            if data.isReorderable {
                                Div {
                                    Div {
                                        Button { Svg.icon(.grip_vertical) }
                                            .type(.button)
                                            .class(styles.dragHandle)
                                            .flagAttribute("x-sort:handle")
                                            .flagAttribute("data-reorder-handle")
                                            .localized(.ariaLabel, Self.reorderValue)
                                            .setAttribute(name: "x-show", value: "values.length > 1")
                                            .setAttribute(name: ":aria-expanded", value: "reorderMenuId === rowIds[index]")
                                            .setAttribute(name: "@click", value: "toggleReorderMenu(index)")
                                        showDeleteButton()
                                    }
                                    .class(styles.rowActions)
                                    Div {
                                        showMoveButton(up: true)
                                        showMoveButton(up: false)
                                    }
                                    .class(styles.reorderMenu)
                                    .setAttribute(name: "x-show", value: "reorderMenuId === rowIds[index]")
                                    .setAttribute(name: "style", value: "display: none")
                                }
                                .setAttribute(name: "@click.outside", value: "closeReorderMenu(index)")
                                .setAttribute(name: "@keydown.escape.stop.prevent", value: "closeReorderMenu(index, $event)")
                            } else {
                                showDeleteButton()
                            }
                        }
                        .class("py-4 px-3 py-2 w-full flex items-start")
                    }
                    .if(data.isReorderable) {
                        $0.setAttribute(name: "x-sort:item", value: "rowIds[index]")
                    }
                }
                .setAttribute(
                    name: "x-for",
                    value: "(value, index) in values"
                )
                .setAttribute(
                    name: ":key",
                    value: data.isReorderable ? "rowIds[index]" : "index"
                )

                if !data.isReorderable {
                    showNewRow()
                }
            }
            .if(data.isReorderable) {
                $0.setAttribute(name: "x-sort", value: "sortItem")
            }
            .addClass("divide-y")
            .addClass(styles.divideColorDefault)

            if data.isReorderable {
                Tbody { showNewRow() }
            }
        }
        .class("min-w-full table-auto mt-4")
        .addClass("divide-y")
        .addClass(styles.divideColorDefault)
    }

    @Builder<Element>
    func showNewRow() -> [Element] {
        Tr {
            Td {}.class("py-4 px-3 py-2 align-top w-px")

            Td { showAddInput() }
                .class("py-4 px-3 py-2 w-full")

            Td { showAddButton() }
                .class("py-4 px-3 py-2 w-full flex items-start")
        }
    }

    @Builder<Element>
    public func render() -> [Element] {
        DebugComment("Input list")
        let _ = Self.recordScriptTexts()
        let _ = hasLimit ? Self.limitScriptText.recordUse() : ()
        let _ = data.isReorderable ? Self.moved.recordUse() : ()
        Script()
            .src("/js/raccoon-input-list.js")
            .setAttribute(
                name: "type",
                value: "text/javascript"
            )
        Div {

            // MARK: label
            if let label = data.label {
                Label(label).render()
            }

            Div {

                // Counter of a limited list
                if hasLimit {
                    Span {}
                        .setAttribute(name: "x-show", value: "hasMax")
                        .setAttribute(name: "x-text", value: "counterText")
                        .setAttribute(name: "aria-live", value: "polite")
                        .class("block mt-4 text-sm")
                        .addClass(inputFieldStyles.textColorDefault)
                }

                showTable()
                if data.isReorderable {
                    Span {}
                        .setAttribute(name: "role", value: "status")
                        .setAttribute(name: "x-text", value: "reorderAnnouncement")
                        .class("sr-only")
                }

                // Hidden inputs for form submission
                Template {
                    Input()
                        .type(.hidden)
                        .name("\(data.id)[]")
                        .setAttribute(
                            name: ":value",
                            value: "value"
                        )
                }
                .setAttribute(
                    name: "x-for",
                    value: data.isReorderable ? "(value, index) in values" : "value in values"
                )
                .setAttribute(
                    name: ":key",
                    value: data.isReorderable ? "rowIds[index]" : "value"
                )
            }
        }
        .setAttribute(
            name: "x-data",
            value:
                "inputListForm(\(JavaScriptEscaper.htmlAttributeEscape(jsonInitialValues())), \(JavaScriptEscaper.alpineStringLiteral(data.validationRegEx)), \(JavaScriptEscaper.alpineStringLiteral(data.validationMessage.resolved))\(hasLimit ? ", \(data.maxEntries ?? 0)" : ""))"
        )
        .setAttribute(
            name: "x-init",
            value: "init()"
        )
        .class("w-full p-4")
        .addClass(
            data.errorMessages?.hasMessages == true
                ? inputFieldStyles.inputContainerBorderError
                : inputFieldStyles.inputContainerBorder
        )

        // MARK: error
        if let fieldError = data.errorMessages {
            ErrorMessage(fieldError).render()
        }

        // MARK: helperText
        if let helperText = data.helperText {
            HelperText(helperText).render()
        }

    }
}
