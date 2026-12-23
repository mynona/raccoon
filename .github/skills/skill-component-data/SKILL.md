---
name: skill-component-data
description: Defines the public API contract standards for Raccoon component data models (*Data.swift). Always use this skill when creating, reviewing, refactoring, or adding properties to any *Data.swift struct in Sources/Raccoon/Components.
---

# Component Data API Contract (*Data.swift)

Every component in `Sources/Raccoon/Components/<Name>/` takes its configuration through `<Name>Data.swift`, the component's public API contract.

## Rules

1. `public struct <Name>Data: Sendable`.
2. All stored properties are `public let`.
3. Booleans use the `is*` or `has*` prefix (`hasFullWidth`, `isSelected`, `isMaskedInMatomo`).
4. Property declarations, `init` parameters and `self.x = x` assignments are in the **same order**.
5. Every property and every `init` is documented with `///`; the `init` lists every parameter under `- Parameters:`.
6. Give `init` parameters defaults where sensible (`nil`, `.enabled`, `.base`, `false`) to keep call sites short.
7. User-visible text (`label`, `ariaLabel`, `title`, `text`, `tooltip`, `placeholder`, `caption`) is `LocalizedText`, not `String`. A string literal is shown as given in every language. See `skill-localization`.
8. Alpine expressions (`bind*`, `clickAction`, `bindAction`) must follow the CSP expression rules. Say so in the parameter doc and see `skill-csp-alpine`.

## Slot order

Properties and init parameters follow this order. Skip slots a component does not need.

1. **Identity & Alpine bindings**: `id`, `bindId`, `name`; `action`, `bindAction`, `clickAction`, `method`; `bindAriaExpanded`, `bindAriaPressed`, `bindDisabled`.
2. **Content & accessibility**: `label`, `ariaLabel`, `title`, `text`, `caption`, `placeholder`; `tooltip`, `tooltipId`, `bindTooltipId`, `tooltipPosition` (`ComponentPosition?`); `href`, `hreflang`, `target`, `rel`.
3. **Value & options**: `value`, `values`, `options`, `items`, `entries`, `content`.
4. **Feedback & validation**: `errorMessages` (`ErrorMessageData?`), `helperText` (`HelperTextData?`), `validation` (`FieldValidationType?`).
5. **Presentation & state**: `state` (`ComponentState`: `enabled`, `disabled`, `hidden`, `info`; buttons use `ActionButtonState`), `isSelected`, `size` (`ComponentSize`: `sm`, `base`, `xl`), `hasFullWidth`, `align`, `icon` (`SvgIcon?`), `iconPosition`, `iconSize`, `htmlType`, `buttonType`, `hasBorder`, `backgroundColor`.
6. **Analytics**: `contentTracker` (`MatomoContentTracker?`), `isMaskedInMatomo` (`Bool`).

`// MARK: - 1. Identity & Alpine Bindings` style headers in the struct (and `// 1. ...` comments in the `init`) are the convention in `ActionButtonData` and `InputFieldData`.

## Example

```swift
/// Configuration data for the `Example` component.
public struct ExampleData: Sendable {

    // MARK: - 1. Identity & Alpine Bindings
    public let id: String?

    // MARK: - 2. Content & Accessibility
    public let label: LocalizedText?
    public let tooltipPosition: ComponentPosition?

    // MARK: - 5. Presentation & State
    public let state: ComponentState
    public let size: ComponentSize
    public let hasFullWidth: Bool

    // MARK: - 6. Analytics & Tracking
    public let contentTracker: MatomoContentTracker?

    /// Creates a new configuration instance for `Example`.
    ///
    /// - Parameters:
    ///   - id: Unique DOM identifier.
    ///   - label: Visible label text.
    ///   - tooltipPosition: Position of the tooltip relative to the element.
    ///   - state: Interaction state.
    ///   - size: Visual size.
    ///   - hasFullWidth: Whether the component stretches to the parent width.
    ///   - contentTracker: Matomo content tracking configuration.
    public init(
        id: String? = nil,
        label: LocalizedText? = nil,
        tooltipPosition: ComponentPosition? = nil,
        state: ComponentState = .enabled,
        size: ComponentSize = .base,
        hasFullWidth: Bool = false,
        contentTracker: MatomoContentTracker? = nil
    ) {
        self.id = id
        self.label = label
        self.tooltipPosition = tooltipPosition
        self.state = state
        self.size = size
        self.hasFullWidth = hasFullWidth
        self.contentTracker = contentTracker
    }
}
```

## Checklist

- [ ] `Sendable`, all `public let`, booleans `is*`/`has*`.
- [ ] Slot order identical in properties, `init` parameters and assignments.
- [ ] `///` on every property and `init` parameter; docs updated when a property changes.
- [ ] User-visible text is `LocalizedText`.
