import HTML
import SGML
import Testing
import WebBuilders

@testable import Raccoon

private func renderHTML(_ elements: [any Element]) -> String {
    elements.map { Document(root: $0).render(indent: 0) }.joined()
}

private func position(of text: String, in html: String) -> Int? {
    html.range(of: text)
        .map { html.distance(from: html.startIndex, to: $0.lowerBound) }
}

private func tracker(_ piece: String) -> MatomoContentTracker {
    MatomoContentTracker(name: "test", piece: piece, target: "")
}

@Suite("FormBuilder")
struct FormBuilderTests {

    @Test("renders a form with id, name, method, novalidate and tracking name")
    func rendersFormAttributes() {
        let html = renderHTML(
            FormBuilder(FormBuilderData(id: "registration.step1")).render()
        )
        #expect(html.contains("<form"))
        #expect(html.contains("id=\"registration.step1\""))
        #expect(html.contains("name=\"registration.step1\""))
        #expect(html.contains("method=\"post\""))
        #expect(html.contains("novalidate"))
        #expect(html.contains("data-matomo-name=\"registration.step1\""))
    }

    @Test("omits the tracking name when isTracked is false")
    func omitsTrackingName() {
        let html = renderHTML(
            FormBuilder(FormBuilderData(id: "f", isTracked: false)).render()
        )
        #expect(!html.contains("data-matomo-name"))
    }

    @Test("sets action only when given")
    func rendersAction() {
        let without = renderHTML(
            FormBuilder(FormBuilderData(id: "f")).render()
        )
        let with = renderHTML(
            FormBuilder(
                FormBuilderData(id: "f", action: "/auth2/validate-email/")
            )
            .render()
        )
        #expect(!without.contains("action="))
        #expect(with.contains("action=\"/auth2/validate-email/\""))
    }

    @Test("renders the csrf token as hidden field only when set")
    func rendersCsrfToken() {
        let with = renderHTML(
            FormBuilder(FormBuilderData(id: "f", csrfToken: "tok_123")).render()
        )
        let without = renderHTML(
            FormBuilder(FormBuilderData(id: "f")).render()
        )
        #expect(with.contains("type=\"hidden\""))
        #expect(with.contains("name=\"X-CSRF-Token\""))
        #expect(with.contains("tok_123"))
        #expect(!without.contains("X-CSRF-Token"))
    }

    @Test("renders fields in the given order")
    func rendersFieldsInOrder() throws {
        let html = renderHTML(
            FormBuilder(
                FormBuilderData(
                    id: "f",
                    fields: [
                        .input(InputFieldData(id: "second_field")),
                        .check(
                            CheckData(id: "first_field", name: "first_field")
                        ),
                        .hidden(HiddenFieldData(id: "third_field", value: "x")),
                    ]
                )
            )
            .render()
        )
        let second = try #require(
            position(of: "name=\"second_field\"", in: html)
        )
        let first = try #require(position(of: "name=\"first_field\"", in: html))
        let third = try #require(position(of: "name=\"third_field\"", in: html))
        #expect(second < first)
        #expect(first < third)
    }

    @Test("sets multipart enctype for file uploads, also when nested")
    func setsMultipartEnctype() {
        let upload = FormField.singleFileUpload(
            SingleFileUploadData(id: "image")
        )
        let multiple = FormField.multipleFileUpload(
            MultipleFileUploadData(id: "images")
        )
        let direct = renderHTML(
            FormBuilder(FormBuilderData(id: "f", fields: [upload])).render()
        )
        let inGroup = renderHTML(
            FormBuilder(
                FormBuilderData(
                    id: "f",
                    fields: [
                        .group(
                            FormGroupData(legend: "Files", fields: [multiple])
                        )
                    ]
                )
            )
            .render()
        )
        let inRow = renderHTML(
            FormBuilder(FormBuilderData(id: "f", fields: [.row([upload])]))
                .render()
        )
        let none = renderHTML(
            FormBuilder(
                FormBuilderData(
                    id: "f",
                    fields: [.input(InputFieldData(id: "a"))]
                )
            )
            .render()
        )
        #expect(direct.contains("enctype=\"multipart/form-data\""))
        #expect(inGroup.contains("enctype=\"multipart/form-data\""))
        #expect(inRow.contains("enctype=\"multipart/form-data\""))
        #expect(!none.contains("enctype"))
    }

    @Test(
        "renders a group as fieldset with a screen reader only legend by default"
    )
    func rendersHiddenLegend() {
        let html = renderHTML(
            FormBuilder(
                FormBuilderData(
                    id: "f",
                    fields: [
                        .group(
                            FormGroupData(
                                id: "contact",
                                legend: "Your contact details",
                                fields: [.input(InputFieldData(id: "email"))]
                            )
                        )
                    ]
                )
            )
            .render()
        )
        #expect(html.contains("<fieldset"))
        #expect(html.contains("id=\"contact\""))
        #expect(html.contains("<legend"))
        #expect(html.contains("Your contact details"))
        #expect(html.contains("sr-only"))
    }

    @Test("shows the legend when isLegendVisible is true")
    func rendersVisibleLegend() {
        let html = renderHTML(
            FormBuilder(
                FormBuilderData(
                    id: "f",
                    fields: [
                        .group(
                            FormGroupData(
                                legend: "Visible",
                                fields: [],
                                isLegendVisible: true
                            )
                        )
                    ]
                )
            )
            .render()
        )
        #expect(html.contains("Visible"))
        #expect(!html.contains("sr-only"))
    }

    @Test("renders a row around its fields")
    func rendersRow() {
        let html = renderHTML(
            FormBuilder(
                FormBuilderData(
                    id: "f",
                    fields: [
                        .row([
                            .input(InputFieldData(id: "first_name")),
                            .input(InputFieldData(id: "last_name")),
                        ])
                    ]
                )
            )
            .render()
        )
        #expect(html.contains(FormBuilderStyles.row))
        #expect(html.contains("name=\"first_name\""))
        #expect(html.contains("name=\"last_name\""))
    }

    @Test("renders button and link actions in the given order")
    func rendersActions() throws {
        let html = renderHTML(
            FormBuilder(
                FormBuilderData(
                    id: "f",
                    actions: [
                        .button(
                            ActionButtonData(
                                label: "Proceed",
                                buttonType: .primary,
                                contentTracker: tracker("button.proceed")
                            )
                        ),
                        .link(
                            LinkButtonData(
                                label: "Already registered?",
                                href: "/auth2/login",
                                buttonType: .tertiary,
                                contentTracker: tracker("link.login")
                            )
                        ),
                    ]
                )
            )
            .render()
        )
        let button = try #require(position(of: "Proceed", in: html))
        let link = try #require(position(of: "Already registered?", in: html))
        #expect(html.contains("type=\"submit\""))
        #expect(html.contains("href=\"/auth2/login\""))
        #expect(button < link)
    }

    @Test("renders no action bar without actions")
    func rendersNoActionBar() {
        let html = renderHTML(
            FormBuilder(FormBuilderData(id: "f")).render()
        )
        #expect(!html.contains(FormBuilderStyles.actionsPage))
    }

    @Test("aligns the actions to the trailing edge in a dialog")
    func rendersDialogLayout() {
        let actions: [FormAction] = [
            .button(
                ActionButtonData(
                    label: "Save",
                    buttonType: .primary,
                    contentTracker: tracker("button.save")
                )
            )
        ]
        let dialog = renderHTML(
            FormBuilder(
                FormBuilderData(id: "f", actions: actions, layout: .dialog)
            )
            .render()
        )
        let page = renderHTML(
            FormBuilder(FormBuilderData(id: "f", actions: actions)).render()
        )
        #expect(dialog.contains(FormBuilderStyles.actionsDialog))
        #expect(page.contains(FormBuilderStyles.actionsPage))
        // A dialog keeps its actions in a row on every screen size, so Cancel stays left of the main action
        #expect(!FormBuilderStyles.actionsDialog.contains("flex-col"))
    }

    @Test("renders banner layout for actions")
    func rendersBannerLayout() {
        let actions: [FormAction] = [
            .button(
                ActionButtonData(
                    label: "Accept",
                    buttonType: .primary,
                    contentTracker: tracker("button.accept")
                )
            )
        ]
        let banner = renderHTML(
            FormBuilder(
                FormBuilderData(id: "f", actions: actions, layout: .banner)
            )
            .render()
        )
        #expect(banner.contains(FormBuilderStyles.actionsBanner))
    }

    @Test("renders form-level error messages above the fields")
    func rendersFormErrors() throws {
        let html = renderHTML(
            FormBuilder(
                FormBuilderData(
                    id: "f",
                    fields: [.input(InputFieldData(id: "email"))],
                    errorMessages: ErrorMessageData(
                        errorMessages: ["Sign in failed"]
                    )
                )
            )
            .render()
        )
        let error = try #require(position(of: "Sign in failed", in: html))
        let field = try #require(position(of: "name=\"email\"", in: html))
        #expect(html.contains("role=\"alert\""))
        #expect(error < field)
    }

    @Test("renders custom templates")
    func rendersCustomTemplate() {
        struct Custom: TemplateRepresentable, Sendable {
            @Builder<Element>
            func render() -> [Element] {
                P("custom content")
            }
        }
        let html = renderHTML(
            FormBuilder(
                FormBuilderData(id: "f", fields: [.custom(Custom())])
            )
            .render()
        )
        #expect(html.contains("custom content"))
    }

    @Test("sets the accessible name of the form")
    func rendersAriaLabel() {
        let html = renderHTML(
            FormBuilder(FormBuilderData(id: "f", ariaLabel: "Sign up")).render()
        )
        #expect(html.contains("aria-label=\"Sign up\""))
    }

    // MARK: - Error summary

    private func summaryForm(
        validationMethod: FormValidationMethod = .errorSummary,
        formErrors: [LocalizedText]? = nil,
        fields: [FormField]
    ) -> String {
        renderHTML(
            FormBuilder(
                FormBuilderData(
                    id: "registration",
                    fields: fields,
                    errorMessages: formErrors.map {
                        ErrorMessageData(errorMessages: $0)
                    },
                    validationMethod: validationMethod
                )
            )
            .render()
        )
    }

    private func emailField(_ messages: [LocalizedText]? = nil) -> FormField {
        .input(
            InputFieldData(
                id: "email",
                label: LabelData(id: "email", title: "Email"),
                errorMessages: messages.map {
                    ErrorMessageData(errorMessages: $0)
                }
            )
        )
    }

    private func countryField(_ messages: [LocalizedText]? = nil) -> FormField {
        .dropdown(
            DropdownData(
                id: "country",
                label: LabelData(id: "country", title: "Country"),
                errorMessages: messages.map {
                    ErrorMessageData(errorMessages: $0)
                }
            )
        )
    }

    @Test("renders an error summary above the first field with count and links")
    func rendersErrorSummary() throws {
        let html = summaryForm(fields: [
            emailField(["Enter a valid email address"]),
            countryField(["Pick a country"]),
        ])
        let summary = try #require(
            position(of: "id=\"registration-error-summary\"", in: html)
        )
        let field = try #require(position(of: "name=\"email\"", in: html))
        #expect(summary < field)
        #expect(
            html.contains(
                "aria-labelledby=\"registration-error-summary-heading\""
            )
        )
        #expect(html.contains("There are 2 problems with your submission"))
        #expect(html.contains("href=\"#email\""))
        #expect(html.contains("href=\"#country\""))
        #expect(html.contains("Enter a valid email address"))
        #expect(html.contains("src=\"/js/raccoon-error-summary.js\""))
    }

    @Test("the summary is focusable but not in the tab order, and not a live region")
    func summaryFocusAndRole() throws {
        let html = summaryForm(fields: [emailField(["bad"])])
        let start = try #require(
            html.range(of: "id=\"registration-error-summary\"")
        )
        let tag = html[start.lowerBound...].prefix { $0 != ">" }
        #expect(tag.contains("tabindex=\"-1\""))
        #expect(!tag.contains("role="))
        #expect(!tag.contains("aria-live"))
    }

    @Test("does not render a summary unless opted in")
    func noSummaryByDefault() {
        let html = summaryForm(
            validationMethod: .none,
            fields: [emailField(["bad"])]
        )
        #expect(!html.contains("error-summary"))
    }

    @Test("renders a hidden empty summary when there are no problems")
    func hiddenEmptySummary() throws {
        let html = summaryForm(fields: [emailField()])
        let start = try #require(
            html.range(of: "id=\"registration-error-summary\"")
        )
        let tag = html[start.lowerBound...].prefix { $0 != ">" }
        #expect(tag.contains("hidden"))
        #expect(!html.contains("href=\"#email\""))
    }

    @Test("counts fields, not messages")
    func countsFields() {
        let html = summaryForm(fields: [emailField(["a", "b"])])
        #expect(html.contains("There is 1 problem with your submission"))
    }

    @Test("lists problems of fields nested in groups and rows")
    func listsNestedProblems() {
        let html = summaryForm(fields: [
            .group(
                FormGroupData(
                    legend: "Details",
                    fields: [.row([emailField(["bad"]), countryField(["bad"])])]
                )
            )
        ])
        #expect(html.contains("There are 2 problems with your submission"))
        #expect(html.contains("href=\"#email\""))
        #expect(html.contains("href=\"#country\""))
    }

    @Test("folds form-level errors into the summary and links to the first field")
    func foldsFormLevelErrors() {
        let html = summaryForm(
            formErrors: ["Sign in failed"],
            fields: [emailField()]
        )
        #expect(html.contains("Sign in failed"))
        #expect(html.contains("href=\"#email\""))
        #expect(!html.contains("role=\"alert\""))
    }

    @Test("keeps the separate error block for forms without a summary")
    func keepsErrorBlockWithoutSummary() {
        let html = summaryForm(
            validationMethod: .none,
            formErrors: ["Sign in failed"],
            fields: [emailField()]
        )
        #expect(html.contains("role=\"alert\""))
    }

    @Test("gives the script the texts and classes to rebuild the summary")
    func summaryClientData() {
        let html = summaryForm(fields: [emailField(["bad"])])
        #expect(
            html.contains(
                "data-heading-one=\"There is 1 problem with your submission\""
            )
        )
        #expect(
            html.contains(
                "data-heading-other=\"There are {{count}} problems with your submission\""
            )
        )
        #expect(html.contains("data-item-class=\""))
        #expect(html.contains("data-link-class=\""))
    }

    @Test("adds no script or client data to forms without a summary")
    func noClientDataWithoutSummary() {
        let html = summaryForm(validationMethod: .none, fields: [emailField()])
        #expect(!html.contains("error-summary"))
        #expect(!html.contains("data-heading-one"))
    }

    @Test("submit validation renders no summary, but the script and the marker")
    func submitValidation() {
        let html = summaryForm(
            validationMethod: .submit,
            formErrors: ["Sign in failed"],
            fields: [emailField(["bad"])]
        )
        #expect(html.contains("data-validation=\"submit\""))
        #expect(html.contains("src=\"/js/raccoon-error-summary.js\""))
        #expect(!html.contains("data-error-summary"))
        // The form-level error keeps its own block
        #expect(html.contains("Sign in failed"))
        #expect(html.contains("role=\"alert\""))
    }

    @Test("no marker for the other validation methods")
    func noSubmitMarker() {
        #expect(
            !summaryForm(validationMethod: .none, fields: [emailField()])
                .contains("data-validation")
        )
        #expect(
            !summaryForm(validationMethod: .errorSummary, fields: [emailField()])
                .contains("data-validation")
        )
    }
}
