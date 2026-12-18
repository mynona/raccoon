---
name: skill-form-builder
description: How to use Raccoon's `FormBuilder` (FormBuilderData, FormField, FormGroupData, FormAction, FormLayout, FormValidationMethod) and how cms, oauth_server and Raccoon's own components apply it. Always use this skill when building, migrating, reviewing or testing any `<form>` in Raccoon or in an app that depends on Raccoon, or when changing the FormBuilder itself.
---

# FormBuilder

Renders a complete `<form>` from ordered fields and actions. **Only the form**: headings, steppers, breadcrumbs and page templates stay outside.

Code: `Sources/Raccoon/Components/FormBuilder/`. Tests: `Tests/RaccoonTests/FormBuilderTests.swift`. Preview: `/preview/form-builder` (`FormBuilderView.swift`), `/preview/form-builder-dialog`, plus `FormErrorSummaryView.swift`.

## 1. API

```swift
FormBuilder(
    FormBuilderData(
        id: "login.with-email",       // DOM id, form name, Matomo form name: unique per page/app
        action: "/auth2/login-with-email/", // nil = submit to the current URL
        method: .post,                // default; .get for navigation/consent forms
        ariaLabel: nil,               // LocalizedText?
        csrfToken: context.csrfToken, // renders hidden "X-CSRF-Token" when non-nil
        fields: [ /* FormField */ ],
        actions: [ /* FormAction */ ],
        errorMessages: formErrors,    // form-level errors only (e.g. failed login)
        validationMethod: .none,      // .none | .errorSummary | .submit
        layout: .page,                // .page | .dialog | .banner | .widget (action alignment only)
        isTracked: true               // adds data-matomo-name=<id>
    )
).render()
```

### `FormField` (rendered in order)

| Case | Component |
|---|---|
| `.input .textArea .password .check .checkboxSelect .radioGroup .dropdown .singleSelect .multiSelect .datePicker .inputList .hidden` | `InputField`, `TextAreaField`, `PasswordInput`, `Check`, `CheckboxSelect`, `RadioGroup`, `Dropdown`, `SingleSelect`, `MultiSelect`, `DatePicker`, `InputList`, `HiddenField` (each with its own `*Data`) |
| `.singleFileUpload .multipleFileUpload` | **Only these** set `enctype="multipart/form-data"` (also nested in `.group`/`.row`) |
| `.group(FormGroupData)` | `<fieldset>` + `<legend>`; `isLegendVisible: false` (default) keeps the legend `sr-only` |
| `.row([FormField])` | side by side, stacked on small screens |
| `.custom(any TemplateRepresentable & Sendable)` | any other widget; uploads inside `.custom` are **not** detected; never listed in the error summary |

### `FormAction` (below the fields)

- `.button(ActionButtonData)`: default `htmlType: .submit`; `.button` + `clickAction` e.g. to close a dialog.
- `.link(LinkButtonData)`: plain `<a>` (Cancel, "Already registered?"). **Never** a GET-submit button for Cancel: it puts all field values and the CSRF token into the URL.

### `validationMethod`

- `.none`: form-level errors in a separate error block (live region) above the fields.
- `.errorSummary`: `ErrorSummary` above the first field lists every field error (link to the field) plus form-level errors; focus moves to it after a failed submit. Replaces the separate block. Hidden and `.custom` fields are not listed.
- `.submit`: no summary; submit button is `aria-disabled` while a field has a client-side error (loads `raccoon-error-summary.js`, sets `data-validation="submit"`). Used by the `Rating` feedback form.

### Set automatically

`novalidate`, `method`, `id`, `name`, `action` (only if given), multipart `enctype`, hidden CSRF field, localized `aria-label`, `data-matomo-name` (if `isTracked`), vertical rhythm `flex flex-col gap-y-4` (no wrapper `Div` with `space-y-*`).

## 2. Rules

1. **Field ids/names are the contract with the server.** Keep `id`/`name` identical to the DTO / `Validatable` field names; migrating to `FormBuilder` must not touch controllers, DTOs or contexts.
2. **CSRF:** pass `csrfToken:`, never add your own `X-CSRF-Token` field. It is only *checked* if the route group has the app's `CSRFProtectMiddleware`.
3. **Errors:** field errors into each field's `errorMessages` (`ErrorMessageData`), form-level errors into `FormBuilderData.errorMessages`.
4. **Matomo:** `id` unique across forms; `isMaskedInMatomo: true` on sensitive input; `isTracked: false` for admin forms.
5. **Texts** are `LocalizedText` (string literals or `LocalizedText(verbatim:)` are fine for app texts; see `skill-localization`).
6. **Button-only forms** are fine: `fields: []` with `.get`/`.post` and `.button` actions.
7. Use the real field case, not `.custom`, for anything that has one (uploads must be detected).
8. Public API changes follow `skill-component-data`; styles follow `skill-component-styles`.

## 3. Usage in the repos

Apps depend on `https://github.com/mynona/raccoon.git` (and `raccoon-raumnebenan`) pinned by git `revision:` in `Package.swift`; **bump the pin to get FormBuilder changes** (`swift package resolve && swift build`).

### raccoon

- `DeleteModal`: `fields: []`, `csrfToken`, `.post`, Yes/No `.button` actions.
- `CookieBanner`: `method: .get`, `fields: []`, `layout: .banner`. GET is deliberate for the opt-in / opt-out redirects; do not change it to POST.
- `Rating`: `validationMethod: .submit`, no CSRF.

### oauth_server (21 files, `Sources/App/Modules/`)

`Auth/` (registration, e-mail validation, sign-in, 2FA, password forgotten/reset), `CMS/` (client, role, server, user roles, user view), `UserProfile/`. Tests: `Tests/AppTests/AuthFormTests.swift`, `CmsFormTests.swift`, `UserProfileFormTests.swift`.

Pattern: the **view declares the whole `FormBuilderData` inline**, with `context.errors?.forKey("<field>")` mapped to `ErrorMessageData(id:errorMessages:)` (`LocalizedText(verbatim:)` per message).

- Auth forms: heading outside, `hasFullWidth: true` buttons, `.link` for "Forgot password?" / "Already registered?", failed login via `errorMessages`, `isMaskedInMatomo: true` on credentials/codes, hidden `token` as `.hidden`.
- Admin forms: `.group` with `isLegendVisible: true`, `isTracked: false`, ids like `cms.role-create`.
- Action-only status pages: `fields: []`, `method: .get`, one `.button`.

### cms (`Sources/App/Modules/`)

Pattern: **thin shared helpers + per-entity field functions** (many similar forms).

- `Templates/cmsForm.swift`: `cmsForm(id:action:csrfToken:fields:actions:)` wraps `FormBuilder` (`method: .post`, `validationMethod: .errorSummary`) in a `Div` with `x-data="{ open: false }"` and `my-8 p-4` (the `x-data` serves the DeleteModal in the action bar, keep it outside the form); `cmsFormActions(label:cancelHref:)` gives primary submit + Cancel as `.link`.
- `Templates/formFields<Entity>.swift` (Tag, Article, Story, Page, Image, Document, TTS, GlossaryEntry, Topic): `formFieldsTag(tag:errors:) -> [FormField]`, no CSRF parameter, fields in `.group(FormGroupData(legend:..., isLegendVisible: true))`.
- Views: `cmsForm(id: "tag-create", csrfToken: context.csrfToken, fields: formFieldsTag(...), actions: cmsFormActions(label: "Create", cancelHref: "/cms/tags"))`. Ids: `<entity>-create`, `<entity>-edit`.
- Direct `FormBuilder(` use: item inline update (`ItemFormFields(context).fields()`), item move, dashboard maintenance form, feedback delete dialog (`Templates/feedbackDeleteDialog.swift`).
- Gotchas: `MultiSelect` name must stay `tags[]`; uploads (image/document/tts) must use the real upload fields so multipart is set; `CSRFProtectMiddleware` is applied via `form = cms.grouped(CSRFProtectMiddleware())` in `Modules/Cms/Router.swift` and only on some routes, so other forms render a token that is not verified.
- Tests: `Tests/AppTests/CmsFormTests.swift`, `CmsFormViewTests.swift`, `ItemFormDataTests.swift`.

`raccoon-raumnebenan`, `blog`, `mcp`, `oauth_client` and `api-cms` have no `FormBuilder(` usage. For a new form follow the oauth_server inline pattern (single form) or the cms helper pattern (many similar forms).

## 4. Adding or migrating a form

1. Unique `id`; decide `method`, `action`, `layout`, `validationMethod`.
2. Map each existing field 1:1 to a `FormField` case; keep ids/names; wrap sections in `.group` (`isLegendVisible: true` for visible titles).
3. Drop manual CSRF fields, `Fieldset`/`Legend` markup, per-field `Div` wrappers and manual `enctype`.
4. Cancel/secondary navigation = `.link`.
5. Add tests asserting the rendered form: field `name=` list, `enctype` for uploads, CSRF field, Cancel is an `<a>`, errors under the right fields (examples above).
6. `swift build && swift test` (`swift test --filter FormBuilderTests` in raccoon); check manually: valid POST, invalid POST (errors + preserved values), missing CSRF, real upload, dark/light mode, mobile spacing.
