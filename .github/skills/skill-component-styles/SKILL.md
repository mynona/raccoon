---
name: skill-component-styles
description: Standards and architecture for component styling (*Styles.swift, CommonStyles.swift). Always use this skill when creating, reviewing, refactoring, or updating styles in Sources/Raccoon/Components, Sources/Raccoon/Templates, or Sources/Raccoon/Theme.
---

# Component Styling (*Styles.swift)

Styling is decoupled from markup: all Tailwind utility classes and theme tokens live in style structs, never in the render code.

## 1. Rules

1. **Dedicated style file.** Every component has `<Name>Styles.swift` next to `<Name>.swift` and `<Name>Data.swift`. A component that borrows styles from another (`ActionButtonStyles`, `InputFieldStyles`) still has its own `*Styles.swift` that defines or delegates them.
2. **No direct `CommonStyles` in render code.** Components access styles only through style structs (`styles.x`, `buttonStyles.x`, `inputFieldStyles.x`). Only `*Styles.swift` files reference `CommonStyles`.
3. **Typealias binding.** Alias the primary style struct at the top of the component, plus explicit secondary aliases for shared ones:
   ```swift
   public struct Accordion: TemplateRepresentable {
       let data: AccordionData
       typealias styles = AccordionStyles
       typealias buttonStyles = ActionButtonStyles      // if needed
       typealias inputFieldStyles = InputFieldStyles    // if needed
   }
   ```
4. **Shared providers.** Button styling comes from `ActionButtonStyles`, text input / textarea / select-search / form container styling from `InputFieldStyles`, search bars from `SearchFieldStyles`. Delegate to or alias them instead of copying classes.
5. **Compose in the style struct.** Aggregate related classes into one `String` (`[...].joined(separator: " ")`) so markup applies one `.class(styles.x)` instead of many `.addClass(...)` (this is also a performance rule, see `skill-component-performance`).
6. **Interactive clearance: adjacent interactive elements need a gap of at least `gap-3` (12px).** `focusDefault`/`hoverDefault` draw a ring with `ring-offset-4` + `ring-2`, which extends 6px on every side; two neighbours need 12px or their rings overlap. Use `CommonStyles.gapInteractive` (`gap-3`) or `gapInteractiveRem` (`0.75rem`) via the `*Styles.swift` (e.g. `PaginationStyles.listGap`, `DatePickerStyles.steppersGap`). Use flex/grid `gap`, never `space-x-*`/`space-y-*` on lists of interactive elements (hidden children break the margins).

## 2. CommonStyles vs component styles

`Sources/Raccoon/Theme/CommonStyles/CommonStyles.swift` is the single root for primitive tokens, named without component prefix, `<property><Variant/State>`:

- Cursor and fonts: `cursorPointer`, `cursorNotAllowed`, `cursorGrab`, `fontSans`/`fontMono`/`fontSerif`, `fontWeightNormal`/`Medium`/`Semibold`/`Bold`, `textNoWrap`
- Text sizes: `textSizeTiny`/`Small`/`Base`/`Large`/`ExtraLarge`
- Text colors: `textColorDefault`, `textColorInverse`, `textColorEmphasized`, `textColorInput`, `textColorPlaceholder`, `textColorError`, `textColorSuccess`, `textColorDisabled`, `textColorWhite`
- Borders and radii: `inputBorder`, `inputBorderError`, `borderColorDefault`/`Theme`/`Error`/`Success`/`Disabled`, `cornerRadiusTiny`/`Medium`/`Large`/`Full`
- Backgrounds: `backgroundTransparent`, `backgroundLight`, `backgroundDark`, `backgroundInverse`, `backdropColor`
- Resets: `focusReset`, `inputReset`, `proseReset`
- Rings: `focusDefault`, `focusError`, `focusDefaultCheckbox`, `focusDefaultRadio`, `hoverDefault`, `hoverError`, `hoverDefaultCheckbox`, `hoverDefaultRadio`
- Gaps: `gapInteractive`, `gapInteractiveRem`
- Button primitives: `buttonTextColor*`, `buttonBackgroundColor*`, `buttonBorder*`, `buttonPadding*` for `Primary`/`Secondary`/`Tertiary`/`Warning`/`Icon`/`Disabled`

**Colors are semantic theme tokens** (`text-on-surface`, `bg-surface`, `border-on-surface`, `ring-focusring`, …) defined in `Theming/src/input.css` (values: `Theming/theme-values.md`). The theme resolves light and dark, so do not add raw `dark:` color classes; add a `print:` variant where print needs its own color (`text-on-surface print:text-print`). Ring offsets are the exception (`ring-offset-white dark:ring-offset-black`). See `light-dark-mode`.

Component `*Styles.swift` expose semantic properties for the component and delegate primitives to `CommonStyles`, `ActionButtonStyles`, `InputFieldStyles` or `SearchFieldStyles`.

## 3. Composed styles

Order the tokens: cursor, font family and weight, size, padding, text color, background, border and radius, focus and hover state.

```swift
public struct ActionButtonStyles {
    public static let font = [
        CommonStyles.fontSans,
        CommonStyles.fontWeightMedium,
        CommonStyles.textNoWrap,
    ]
    .joined(separator: " ")

    public static let primaryButton: String = [
        CommonStyles.cursorPointer,
        font,
        textSizeBase,
        primaryPadding,
        textColorPrimary,
        backgroundColorPrimary,
        borderPrimary,
        focusDefault,
        hoverDefault,
    ]
    .joined(separator: " ")
}
```

## 4. Reusing shared styles

- **Delegate** in the component's `*Styles.swift` (preferred for re-exports):
  ```swift
  public struct CheckboxSelectStyles {
      public static let inputFieldReset = InputFieldStyles.inputReset
      public static let inputContainerBorder = InputFieldStyles.inputContainerBorder
      public static let searchContainerPadding = SearchFieldStyles.searchContainerPadding
      public static let actionButton = SearchFieldStyles.actionButton
  }
  ```
- **Alias** (`typealias buttonStyles = ActionButtonStyles`) when the component uses the standard button/input classes directly, as `PasswordInput` does.
- **Embed the canonical component** when a composite needs search: use `SearchField` instead of rebuilding search markup (`Glossary`, `CheckboxSelect`, `SimpleTable` do):
  ```swift
  SearchField(SearchFieldData(bindModel: "filterText", bindRef: "filterInput", placeholder: "Search", ariaLabel: "Search items")).render()
  ```
  `SearchFieldStyles.container(hasTransparentBackground:)` holds the composed container classes.

## 5. Component blueprint

```swift
// MyWidgetStyles.swift
public struct MyWidgetStyles {
    public static let font = [CommonStyles.fontSans, CommonStyles.fontWeightMedium].joined(separator: " ")

    public static let container: String = [
        "flex items-center gap-2",
        CommonStyles.cornerRadiusMedium,
        CommonStyles.backgroundLight,
        CommonStyles.borderColorDefault,
    ]
    .joined(separator: " ")

    public static let interactiveItem: String = [
        CommonStyles.cursorPointer,
        font,
        CommonStyles.textSizeBase,
        CommonStyles.textColorDefault,
        CommonStyles.focusDefault,
        CommonStyles.hoverDefault,
    ]
    .joined(separator: " ")
}

// MyWidget.swift
import HTML
import SGML
import WebBuilders

public struct MyWidget: TemplateRepresentable {
    let data: MyWidgetData
    typealias styles = MyWidgetStyles

    public init(_ data: MyWidgetData) { self.data = data }

    @Builder<Element>
    public func render() -> [Element] {
        Div { Span(data.title).addClass(styles.interactiveItem) }
            .class(styles.container)
    }
}
```

## 6. Checklist

- [ ] Own `*Styles.swift` beside the component.
- [ ] `CommonStyles` only inside `*Styles.swift`.
- [ ] `typealias styles = <Name>Styles` declared.
- [ ] Compound styles joined in the style struct, not chained `.addClass(...)` in markup.
- [ ] Semantic color tokens, `print:` where needed, no raw `dark:` colors.
- [ ] Buttons, inputs and search reuse `ActionButtonStyles`, `InputFieldStyles`, `SearchFieldStyles`.
- [ ] Adjacent interactive elements have at least `gap-3` (`CommonStyles.gapInteractive`).
