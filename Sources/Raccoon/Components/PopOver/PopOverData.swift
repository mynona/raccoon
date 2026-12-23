import HTML
import SGML
import SVG
import WebBuilders

/// Configuration data for the `PopOver` component.
public struct PopOverData: Sendable {

    // MARK: - 1. Identity & Alpine Bindings
    /// DOM identifier of the panel. A unique one is generated if omitted.
    /// Set it to open or close the panel from your own `popovertarget` buttons.
    public let id: String?

    // MARK: - 2. Content & Accessibility
    /// Trigger button text. With `buttonType == .icon` it is the button's accessible name.
    public let label: LocalizedText
    /// Heading inside the panel.
    public let title: LocalizedText?

    // MARK: - 3. Value & Options
    /// Panel content (`html`, `markdown` or `element`).
    public let content: ComponentContent

    // MARK: - 5. Presentation & State
    /// A disabled popover renders only its button.
    public let state: ActionButtonState
    /// Width of the panel.
    public let size: ComponentSize
    /// Preferred side of the button. Without enough room the panel moves to another side by itself.
    /// `.center` is treated as `.bottom`.
    public let position: ComponentPosition
    /// Trigger icon. An icon button without one shows the info icon.
    public let icon: SvgIcon?
    /// Look of the trigger button.
    public let buttonType: ActionButtonType
    /// Whether the panel has a close button. Esc and a click outside always close it.
    public let hasCloseButton: Bool

    // MARK: - 6. Analytics & Tracking
    /// Matomo content tracking of the trigger button.
    public let contentTracker: MatomoContentTracker?

    /// Creates a new configuration instance for `PopOver`.
    ///
    /// - Parameters:
    ///   - id: DOM identifier of the panel.
    ///   - label: Trigger button text, or its accessible name for an icon button.
    ///   - title: Heading inside the panel.
    ///   - content: Panel content (`html`, `markdown` or `element`).
    ///   - state: A disabled popover renders only its button.
    ///   - size: Width of the panel.
    ///   - position: Side of the button on which the panel opens.
    ///   - icon: Trigger icon.
    ///   - buttonType: Look of the trigger button.
    ///   - hasCloseButton: Whether the panel has a close button.
    ///   - contentTracker: Matomo content tracking of the trigger button.
    public init(
        id: String? = nil,
        label: LocalizedText,
        title: LocalizedText? = nil,
        content: ComponentContent,
        state: ActionButtonState = .enabled,
        size: ComponentSize = .base,
        position: ComponentPosition = .bottom,
        icon: SvgIcon? = nil,
        buttonType: ActionButtonType = .secondary,
        hasCloseButton: Bool = true,
        contentTracker: MatomoContentTracker? = nil
    ) {
        self.id = id
        self.label = label
        self.title = title
        self.content = content
        self.state = state
        self.size = size
        self.position = position
        self.icon = icon
        self.buttonType = buttonType
        self.hasCloseButton = hasCloseButton
        self.contentTracker = contentTracker
    }

    /// Creates a new configuration instance for `PopOver` using a `@Builder` element closure.
    ///
    /// - Parameters:
    ///   - id: DOM identifier of the panel.
    ///   - label: Trigger button text, or its accessible name for an icon button.
    ///   - title: Heading inside the panel.
    ///   - content: Builder closure returning the panel elements.
    ///   - state: A disabled popover renders only its button.
    ///   - size: Width of the panel.
    ///   - position: Side of the button on which the panel opens.
    ///   - icon: Trigger icon.
    ///   - buttonType: Look of the trigger button.
    ///   - hasCloseButton: Whether the panel has a close button.
    ///   - contentTracker: Matomo content tracking of the trigger button.
    public init(
        id: String? = nil,
        label: LocalizedText,
        title: LocalizedText? = nil,
        @Builder<SGML.Element> content: () -> [any SGML.Element],
        state: ActionButtonState = .enabled,
        size: ComponentSize = .base,
        position: ComponentPosition = .bottom,
        icon: SvgIcon? = nil,
        buttonType: ActionButtonType = .secondary,
        hasCloseButton: Bool = true,
        contentTracker: MatomoContentTracker? = nil
    ) {
        self.init(
            id: id,
            label: label,
            title: title,
            content: .element(content()),
            state: state,
            size: size,
            position: position,
            icon: icon,
            buttonType: buttonType,
            hasCloseButton: hasCloseButton,
            contentTracker: contentTracker
        )
    }
}
