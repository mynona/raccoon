import HTML

/// Configuration data for the `ActionButton` component.
public struct ActionButtonData: Sendable {

    public enum IconPosition: Sendable {
        /// Icon on left side of the label
        case left
    }

    /// What a button does with its native HTML popover.
    public enum PopoverTargetAction: String, Sendable {
        case toggle
        case show
        case hide
    }

    // MARK: - 1. Identity & Alpine Bindings
    public let id: String?
    public let bindId: String?
    public let action: String?
    public let bindAction: String?
    public let clickAction: String?
    public let method: HTML.MethodAttributeValue?
    public let popoverTarget: String?
    public let popoverTargetAction: PopoverTargetAction?
    public let bindAriaExpanded: String?
    public let bindAriaPressed: String?
    public let bindDisabled: String?

    // MARK: - 2. Content & Accessibility
    public let label: LocalizedText?
    public let ariaLabel: LocalizedText?
    public let tooltipId: String?
    public let bindTooltipId: String?
    public let tooltip: LocalizedText?
    public let tooltipPosition: ComponentPosition?

    // MARK: - 5. Presentation & State
    public let htmlType: HTML.Button.Types
    public let buttonType: ActionButtonType
    public let state: ActionButtonState
    public let size: ComponentSize
    public let hasFullWidth: Bool
    public let icon: SvgIcon?
    public let iconPosition: IconPosition

    // MARK: - 6. Analytics & Tracking
    public let contentTracker: MatomoContentTracker?

    /// Creates a new configuration instance for `ActionButton`.
    ///
    /// - Parameters:
    ///   - id: Used to reference the label. Sets id and name attribute in HTML.
    ///   - bindId: Dynamic Alpine `:id` binding. Must follow CSP expression rules.
    ///   - action: Higher-level form target value used to set `formaction`.
    ///   - bindAction: Optional binding used to set `x-bind:formaction`. Must follow CSP expression rules.
    ///   - clickAction: Low-level inline handler attached directly as `x-on:click`. Must follow CSP expression rules.
    ///   - method: HTTP method paired with `action`.
    ///   - popoverTarget: DOM id of a native HTML popover the button controls (`popovertarget`). Needs `htmlType: .button` inside a form.
    ///   - popoverTargetAction: What the button does with that popover. `nil` toggles it.
    ///   - bindAriaExpanded: Optional Alpine expression bound to `:aria-expanded`. Must follow CSP expression rules.
    ///   - bindAriaPressed: Optional Alpine expression bound to `:aria-pressed`. Must follow CSP expression rules.
    ///   - bindDisabled: Optional Alpine expression bound to `:disabled` and `:aria-disabled`. Must follow CSP expression rules.
    ///   - label: Label of the button. A string literal is shown as given in every language; pass
    ///     `LocalizedText(en:translations:)` to provide translations. The same applies to `ariaLabel` and `tooltip`.
    ///   - ariaLabel: Accessibility label override for screen readers.
    ///   - tooltipId: Optional stable id for the tooltip reference. Falls back to a deterministic hash when not provided.
    ///   - bindTooltipId: Dynamic Alpine binding for the tooltip reference. Must follow CSP expression rules.
    ///   - tooltip: Text to display in the tooltip.
    ///   - tooltipPosition: Position of the tooltip relative to the button.
    ///   - htmlType: HTML button type (`submit`, `button`, `reset`).
    ///   - buttonType: Visual style (`primary`, `secondary`, `tertiary`, `warning`, `icon`).
    ///   - state: Interaction state (`enabled`, `disabled`).
    ///   - size: Size of the button.
    ///   - hasFullWidth: Indicates if button should stretch full width of parent container.
    ///   - icon: Optional SVG icon to display alongside label.
    ///   - iconPosition: Position of icon (`left`).
    ///   - contentTracker: Matomo content tracking configuration.
    public init(
        // 1. Identity & Alpine Bindings
        id: String? = nil,
        bindId: String? = nil,
        action: String? = nil,
        bindAction: String? = nil,
        clickAction: String? = nil,
        method: HTML.MethodAttributeValue? = nil,
        popoverTarget: String? = nil,
        popoverTargetAction: PopoverTargetAction? = nil,
        bindAriaExpanded: String? = nil,
        bindAriaPressed: String? = nil,
        bindDisabled: String? = nil,

        // 2. Content & Accessibility
        label: LocalizedText? = nil,
        ariaLabel: LocalizedText? = nil,
        tooltipId: String? = nil,
        bindTooltipId: String? = nil,
        tooltip: LocalizedText? = nil,
        tooltipPosition: ComponentPosition? = nil,

        // 5. Presentation & State
        htmlType: HTML.Button.Types = .submit,
        buttonType: ActionButtonType = .primary,
        state: ActionButtonState = .enabled,
        size: ComponentSize = .base,
        hasFullWidth: Bool = false,
        icon: SvgIcon? = nil,
        iconPosition: IconPosition = .left,

        // 6. Analytics & Tracking
        contentTracker: MatomoContentTracker? = nil
    ) {
        // 1. Identity & Alpine Bindings
        self.id = id
        self.bindId = bindId
        self.action = action
        self.bindAction = bindAction
        self.clickAction = clickAction
        self.method = method
        self.popoverTarget = popoverTarget
        self.popoverTargetAction = popoverTargetAction
        self.bindAriaExpanded = bindAriaExpanded
        self.bindAriaPressed = bindAriaPressed
        self.bindDisabled = bindDisabled

        // 2. Content & Accessibility
        self.label = label
        self.ariaLabel = ariaLabel
        self.tooltipId = tooltipId
        self.bindTooltipId = bindTooltipId
        self.tooltip = tooltip
        self.tooltipPosition = tooltipPosition

        // 5. Presentation & State
        self.htmlType = htmlType
        self.buttonType = buttonType
        self.state = state
        self.size = size
        self.hasFullWidth = hasFullWidth
        self.icon = icon
        self.iconPosition = iconPosition

        // 6. Analytics & Tracking
        self.contentTracker = contentTracker
    }
}
