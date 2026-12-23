---
name: skill-localization
description: How localization (i18n) works in Raccoon and how consumers use it. Always use this skill when adding or changing any user-visible text in a component, adding or editing a `Translations+*.swift` table, using `LocalizedText`, `I18n.render`, `I18n.scripts()` or the `LanguageSwitcher`, or when explaining to an app developer how to render a Raccoon page in a language.
---

# Localization in Raccoon

Raccoon renders HTML on the server in **one page language** and ships a small browser store (`Public/js/raccoon-i18n.js`) for live switching without reload. Components never take a language parameter.

Code in `Sources/Raccoon/LittleHelpers/Localization/`: `LocalizedText.swift` (value type, `.localized(...)` modifiers, `alpineExpression`), `I18n.swift` (`I18nContext`, `I18n.render`, `scripts()`, `engine()`, `alpine()`, `include(namespaces:)`, and the `Translations.all` registry), `Translations+<Component>.swift` (one table per component, 20 languages). Browser store: `window.RaccoonI18n` (`register`, `t`, `pick`, `language`). Tests: `Tests/RaccoonTests/I18n*Tests.swift`, `LocalizedTextTests.swift`.

## 1. The three kinds of `LocalizedText`

| Kind | Create with | Translations from | Marker for live switching |
|---|---|---|---|
| Built-in | `LocalizedText("label.required", "(required)")` | Raccoon (`Translations`) | yes (`data-i18n`) |
| Consumer text | `LocalizedText(en: "Save", translations: ["de": "Speichern"])` | the consumer | yes (`data-i18n-values`) |
| Plain | `"Save"` (literal) or `LocalizedText(verbatim:)` | none | no |

- Placeholders are `{{name}}` (no spaces), values in `variables:`. No Swift `\(...)` interpolation in built-in texts. `.with(variables:)` declares once, fills later.
- Consumer language codes are **lower-case base codes** (`de`, not `de-AT`; an `assert` enforces it). `en` is the required base text; a missing translation falls back to English.
- `no`/`nn` map to `nb` (`I18nContext.baseLanguage(_:)`).
- Never interpolate a `LocalizedText` into a `String` (`"\(data.title)"`): it yields English only. Use `.resolved`.
- Built-in languages (20): `en de fr es it pt nl lb da sv nb fi is el tr hu hr pl sk cs`.
- **German wording:** use "Super", **never "Klasse"**. Existing German texts address the user informally ("du", "dir").

## 2. Consumer usage

### 2.1 Render a page in a language

```swift
let html = I18n.render(language: "de", collectsUsedKeys: true) {
    page.renderString(type: .html5, minify: false, indent: 0)
}
```

- `language` may be a full tag (`de-AT` → `de`); the default context is English.
- The context is a `@TaskLocal`: it applies to everything rendered in the closure, also on concurrent requests. Resolve the language per request; the Preview app does it in `Sources/Preview/Shared/Helpers/TemplateRenderer.swift` (`?lang=de`, remembered in the `preview-lang` cookie).
- `collectsUsedKeys: true` whenever the page writes `I18n.scripts()`.

### 2.2 Texts passed into components

Every user-facing `*Data` field (`label`, `ariaLabel`, `tooltip`, ...) is a `LocalizedText`. A plain literal is the same in all languages; `nil` on an optional text means the component's translated built-in default.

### 2.3 Live language switching (optional)

Write the scripts **once, after the body content** and before the Alpine bundle; `<html lang>` is the single source of truth:

```swift
Body {
    content
    I18n.scripts()                     // dictionary + store + Alpine helper
    Script().src("/js/raccoon-alpine-csp-bundle.js")
}
```

- `I18n.scripts()` = JSON dictionary (only the built-in keys rendered, via `collectsUsedKeys`) + `engine()` (`/js/raccoon-i18n.js`, idempotent) + `alpine()` (`/js/raccoon-alpine-helper.js`, provides `$t` / `$pick`). The consumer must serve these files.
- A changed `<html lang>` re-translates all marked elements. Consumer texts carry their translations in `data-i18n-values`; built-in texts come from the dictionary.
- Components inserted later (e.g. a fetched form) are not in the dictionary: call `I18n.include(namespaces: [...])` while rendering the page (needs `collectsUsedKeys`).
- Content the browser cannot translate (markdown/HTML demo content) must be re-rendered on the server. Preview: `preview-lang.js` observes `<html lang>`, sets the cookie and reloads (`Sources/Preview/Shared/Templates/Basic.swift`).

### 2.4 `LanguageSwitcher`

```swift
LanguageSwitcher(LanguageSwitcherData(
    languages: LanguageOption.builtIn,   // or a subset / custom LanguageOption(code:name:)
    fallbackLanguage: "en"
)).render()
```

Names are in their own language with a `lang` attribute, no flags. It sets `<html lang>` to the base subtag. There is no default language: the caller chooses.

### 2.5 Texts in Alpine expressions

`text.alpineExpression` emits `$t('key', vars, 'Fallback')` (built-in) or `$pick({...}, vars, 'Fallback')` (consumer text), safe in a double-quoted attribute. It needs `raccoon-alpine-helper.js`; see `skill-csp-alpine`.

## 3. Contributor usage: texts inside components

Never hard-code a visible or accessible string in a component.

1. **Declare** a static built-in text, key `namespace.key`:
   ```swift
   private static let required = LocalizedText("label.required", "(required)")
   ```
   Namespace: lowercase letters/digits, usually the lowercased component name. The English default must equal the table's `en` entry.
2. **Translate** in `Translations+<Component>.swift` (`extension Translations { static let <namespace>: [String: [String: String]] = [key: [lang: text]] }`) in **all 20 languages**, and register the table in `Translations.all` (`I18n.swift`). Placeholder sets must equal English in every language.
3. **Render** with `.resolved` plus a marker:
   ```swift
   Span(Self.required.resolved).localized(Self.required)                // text of a leaf element
   Button { ... }.localized(.ariaLabel, data.ariaLabel ?? Self.label)   // aria-label / title / placeholder / alt
   ```
   `.localized(_:)` only on leaf elements without children; plain texts get no marker. Attributes: `LocalizableAttribute` (`ariaLabel`, `title`, `placeholder`, `alt`). For texts shown only by a script, call `recordUse()` (internal) or use `alpineExpression`.
4. **Data API:** user-facing strings are `LocalizedText` / `LocalizedText?` in `*Data` (see `skill-component-data`); document that `nil` falls back to the translated default and that `LocalizedText(en:translations:)` adds translations.
5. Fallback chain: requested language → English. No language-specific logic in components.

Keys used only in hand-written Alpine expressions are invisible to the validator: add them to `allowedUnusedKeys` in `I18nValidationTests.swift` with a Swift comment next to the usage (`carousel.slide` is the example).

## 4. Verify

```sh
swift test --filter I18nValidationTests   # 20 languages present, placeholders match, Swift default == en, no unknown/unused keys
swift test --filter I18nPageTests         # one store script, one dictionary, each key once
swift test --filter I18nStoreTests
swift test --filter LocalizedTextTests
swift test                                # before finishing
```

`I18nValidationTests` scans `Sources/Raccoon` for `LocalizedText("ns.key", "English")` literals: write key and English default as plain string literals on the call (no constants, no interpolation). Also check the new text in the Preview app in a non-English language (`?lang=de`).
