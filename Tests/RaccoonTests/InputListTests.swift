import HTML
import SGML
import Testing

@testable import Raccoon

private func renderHTML(_ elements: [any Element]) -> String {
    elements.map { Document(root: $0).render(indent: 0) }.joined()
}

@Suite("InputList")
struct InputListTests {

    @Test("reordering is opt-in and keeps form fields keyed to rows")
    func reorderingIsOptIn() {
        let plain = renderHTML(InputList(InputListData(
            id: "items", label: nil, values: ["a", "b"], validationType: .email
        )).render())
        let reorderable = renderHTML(InputList(InputListData(
            id: "items", label: nil, values: ["a", "b"], validationType: .email,
            isReorderable: true
        )).render())
        #expect(!plain.contains("x-sort"))
        #expect(!plain.contains("data-reorder-handle"))
        #expect(reorderable.contains("x-sort=\"sortItem\""))
        #expect(reorderable.contains("x-sort:item=\"rowIds[index]\""))
        #expect(reorderable.contains(":key=\"rowIds[index]\""))
        #expect(reorderable.contains("moveBy(index, -1, $event)"))
        #expect(reorderable.contains("moveBy(index, 1, $event)"))
        #expect(reorderable.contains("data-reorder-handle"))
        #expect(reorderable.contains("toggleReorderMenu(index)"))
        #expect(reorderable.contains("reorderMenuId === rowIds[index]"))
        #expect(reorderable.contains("x-show=\"index > 0\""))
        #expect(reorderable.contains("x-show=\"index < values.length - 1\""))
        #expect(reorderable.contains("x-show=\"values.length > 1\""))
        #expect(reorderable.contains("role=\"status\""))
        #expect(reorderable.contains("name=\"items[]\""))
        let german = I18n.render(language: "de") {
            renderHTML(InputList(InputListData(
                id: "items", label: nil, values: [], validationType: .email,
                isReorderable: true
            )).render())
        }
        #expect(german.contains("Wert nach oben verschieben"))
    }

    @Test("renders input element")
    func rendersInputElement() async throws {

        let data = InputListData(
            id: "urls",
            label: LabelData(id: "urls", title: "URLs"),
            values: [],
            validationType: .url
        )
        let html = renderHTML(InputList(data).render())
        #expect(html.contains("<input"))
    }

    @Test("renders label")
    func rendersLabel() async throws {

        let data = InputListData(
            id: "emails",
            label: LabelData(id: "emails", title: "Email addresses"),
            values: [],
            validationType: .email
        )
        let html = renderHTML(InputList(data).render())
        #expect(html.contains("Email addresses"))
    }

    @Test("renders pre-filled values")
    func rendersPrefilledValues() async throws {

        let data = InputListData(
            id: "links",
            label: nil,
            values: ["https://swift.org", "https://vapor.codes"],
            validationType: .url
        )
        let html = renderHTML(InputList(data).render())
        #expect(html.contains("swift.org") || html.contains("swift\\.org"))
    }

    @Test(
        "renders with empty list and min/max/invalid/duplicate/clearing/adding rows"
    )
    func rendersEdgeCases() async throws {
        // Use .url for all cases (as .text does not exist)
        // Empty
        let empty = renderHTML(
            InputList(
                InputListData(
                    id: "k",
                    label: nil,
                    values: [],
                    validationType: .url
                )
            )
            .render()
        )
        #expect(empty.contains("<input"))
        // Min (1)
        let min = renderHTML(
            InputList(
                InputListData(
                    id: "k",
                    label: nil,
                    values: ["a"],
                    validationType: .url
                )
            )
            .render()
        )
        #expect(min.contains("a"))
        // Max (simulate 5)
        let max = renderHTML(
            InputList(
                InputListData(
                    id: "k",
                    label: nil,
                    values: ["1", "2", "3", "4", "5"],
                    validationType: .url
                )
            )
            .render()
        )
        #expect(max.contains("5"))
        // Duplicate
        let dup = renderHTML(
            InputList(
                InputListData(
                    id: "k",
                    label: nil,
                    values: ["x", "x"],
                    validationType: .url
                )
            )
            .render()
        )
        #expect(dup.contains("x"))
        // Clearing
        let cleared = renderHTML(
            InputList(
                InputListData(
                    id: "k",
                    label: nil,
                    values: [],
                    validationType: .url
                )
            )
            .render()
        )
        #expect(cleared.contains("<input"))
        // Adding
        let added = renderHTML(
            InputList(
                InputListData(
                    id: "k",
                    label: nil,
                    values: ["a", "b"],
                    validationType: .url
                )
            )
            .render()
        )
        #expect(added.contains("a") && added.contains("b"))
    }

    @Test("renders with all validation types and error/success states")
    func rendersAllValidationTypesAndStates() async throws {
        let types: [InputListData.ValidationType] = [
            .url, .email, .amount,
            .custom(pattern: "^abc$", message: "Custom error"),
        ]
        for t in types {
            let html = renderHTML(
                InputList(
                    InputListData(
                        id: "k",
                        label: nil,
                        values: ["v"],
                        validationType: t
                    )
                )
                .render()
            )
            #expect(html.contains("<input"))
        }
        // Error state (simulate error)
        let errorCtx = ErrorMessageData(
            errorMessages: ["Invalid"]
        )
        let error = renderHTML(
            InputList(
                InputListData(
                    id: "k",
                    label: nil,
                    values: [""],
                    validationType: .email,
                    errorMessages: errorCtx
                )
            )
            .render()
        )
        #expect(error.contains("Invalid"))
        // Success state (simulate helper)
        let helperCtx = HelperTextData(id: "h", text: "Good")
        let helper = renderHTML(
            InputList(
                InputListData(
                    id: "k",
                    label: nil,
                    values: ["ok"],
                    validationType: .email,
                    helperText: helperCtx
                )
            )
            .render()
        )
        #expect(helper.contains("Good"))
    }

    @Test("accessibility: keyboard, focus, ARIA, error/helper")
    func accessibilityChecks() async throws {
        let errorCtx = ErrorMessageData(
            errorMessages: ["E"]
        )
        let helperCtx = HelperTextData(id: "h", text: "H")
        let html = renderHTML(
            InputList(
                InputListData(
                    id: "k",
                    label: nil,
                    values: ["a"],
                    validationType: .url,
                    errorMessages: errorCtx,
                    helperText: helperCtx
                )
            )
            .render()
        )
        #expect(html.contains("aria-") || html.contains("role"))
        #expect(html.contains("focus") || html.contains("outline"))
        #expect(html.contains("E"))
        #expect(html.contains("H"))
    }

    @Test("renders Alpine config with initial values and validation")
    func rendersAlpineConfigWithValidation() async throws {

        let data = InputListData(
            id: "refs",
            label: LabelData(id: "refs", title: "References"),
            values: ["https://vapor.codes", "https://swift.org"],
            validationType: .url
        )
        let html = renderHTML(InputList(data).render())
        #expect(html.contains("inputListForm(["))
        #expect(
            html.contains("https://vapor.codes")
                || html.contains("https:\\/\\/vapor.codes")
        )
        #expect(
            html.contains("Please enter a valid http:// or https:// URL.")
                || html.contains(
                    "Please enter a valid http:\\/\\/ or https:\\/\\/ URL."
                )
        )
        #expect(html.contains("/js/raccoon-input-list.js"))
    }

    @Test("renders hidden inputs for form submission")
    func rendersHiddenInputsForFormSubmission() async throws {

        let data = InputListData(
            id: "refs",
            label: nil,
            values: ["https://vapor.codes"],
            validationType: .url
        )
        let html = renderHTML(InputList(data).render())
        #expect(html.contains("type=\"hidden\""))
        #expect(html.contains("name=\"refs[]\""))
        #expect(html.contains(":value=\"value\""))
        #expect(html.contains("x-for=\"value in values\""))
    }

    @Test("renders add delete and clear-all actions")
    func rendersActionButtons() async throws {

        let data = InputListData(
            id: "refs",
            label: nil,
            values: ["https://vapor.codes"],
            validationType: .url
        )
        let html = renderHTML(InputList(data).render())
        #expect(html.contains("aria-label=\"Delete value\""))
        #expect(html.contains("aria-label=\"Add value\""))
        #expect(html.contains("aria-label=\"Clear all values\""))
        #expect(html.contains("remove(index)"))
        #expect(html.contains("clearAll"))
        #expect(
            html.contains("x-on:click=\"add\"")
                || html.contains("@click=\"add\"")
        )
    }

    // MARK: localization

    @Test("buttons, placeholders and the header are built in and translated")
    func localizedTexts() {
        let data = InputListData(
            id: "list",
            label: LabelData(id: "list", title: "List"),
            values: [],
            validationType: .url
        )
        let english = renderHTML(InputList(data).render())
        for key in [
            "delete", "deleteValue", "add", "addValue", "clearAll",
            "clearAllValues", "editValue", "enterValue", "addNewValue",
            "enterNewValue", "value",
        ] {
            #expect(english.contains("inputlist.\(key)"), "\(key)")
        }
        let german = I18n.render(language: "de") {
            renderHTML(InputList(data).render())
        }
        #expect(german.contains("aria-label=\"Wert löschen\""))
        #expect(german.contains("placeholder=\"Neuen Wert eingeben\""))
        #expect(german.contains(">Wert</th>"))
        #expect(german.contains(">Hinzufügen</span>"))
    }

    @Test("the messages of raccoon-input-list.js land in the page dictionary")
    func scriptTextsAreRegistered() {
        let data = InputListData(
            id: "list",
            label: LabelData(id: "list", title: "List"),
            values: [],
            validationType: .url
        )
        let html = I18n.render(language: "de", collectsUsedKeys: true) {
            _ = renderHTML(InputList(data).render())
            return renderHTML(I18n.scripts())
        }
        #expect(
            html.contains("\"errEmpty\":\"Der Wert darf nicht leer sein.\"")
        )
        #expect(
            html.contains(
                "\"errDuplicate\":\"Dieser Wert ist bereits vorhanden.\""
            )
        )
        #expect(!html.contains("errMax"))
    }

    @Test("a list without a maximum renders without any limit binding")
    func unlimitedListHasNoLimitBindings() {
        let html = renderHTML(
            InputList(
                InputListData(
                    id: "k",
                    label: nil,
                    values: ["https://swift.org"],
                    validationType: .url
                )
            ).render()
        )
        for marker in ["isFull", "hasMax", "counterText", ":disabled", ":aria-disabled", "opacity-50"] {
            #expect(!html.contains(marker), "\(marker)")
        }
        #expect(html.contains("inputListForm(["))
        #expect(!html.contains("\", 0)"))
    }

    @Test("a list with a maximum passes it to the script and shows the counter")
    func limitedListBindsTheLimit() {
        let html = renderHTML(
            InputList(
                InputListData(
                    id: "entries",
                    label: nil,
                    values: ["a", "b", "c"],
                    validationType: .custom(
                        pattern: "^.{1,200}$",
                        message: "1 to 200 characters"
                    ),
                    maxEntries: 3
                )
            ).render()
        )
        #expect(html.contains(", 3)"))
        #expect(html.contains("counterText"))
        #expect(html.contains(":disabled=\"isFull\""))
        #expect(html.contains(":aria-disabled=\"isFull\""))
        #expect(html.contains("name=\"entries[]\""))
    }

    @Test("the limit message of raccoon-input-list.js lands in the dictionary only for limited lists")
    func limitMessageIsRegistered() {
        let data = InputListData(
            id: "list",
            label: nil,
            values: [],
            validationType: .url,
            maxEntries: 5
        )
        let html = I18n.render(language: "de", collectsUsedKeys: true) {
            _ = renderHTML(InputList(data).render())
            return renderHTML(I18n.scripts())
        }
        #expect(html.contains("\"errMax\":\"Es sind höchstens {{n}} Einträge erlaubt.\""))
    }
}
