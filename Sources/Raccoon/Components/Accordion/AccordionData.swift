import HTML
import SGML
import WebBuilders

public struct AccordionData: Sendable {

    // MARK: - 1. Identity & Alpine Bindings
    /// If no value provided it will use StableIdentifier(hash: label)
    public let id: String?

    // MARK: - 2. Content & Accessibility
    /// Header label text (a `LocalizedText`, with live-switch marker).
    public let label: LocalizedText

    // MARK: - 3. Value & Options
    public let content: ComponentContent

    // MARK: - 5. Presentation & State
    public let icon: SvgIcon?
    public let keyboardKey: String?
    public let isLabelMonospaced: Bool
    public let isContentSansSerif: Bool
    public let hasBorder: Bool

    /// Creates a new configuration instance for `Accordion` with a `ComponentContent` payload.
    ///
    /// - Parameters:
    ///   - id: Optional identifier. Falls back to a hash of the label if omitted.
    ///   - label: Header label text for the accordion section (a `LocalizedText`).
    ///   - content: Content payload (`html`, `markdown`, or `element`).
    ///   - icon: Optional SVG icon to display alongside the label.
    ///   - keyboardKey: Optional keyboard shortcut key indicator.
    ///   - isLabelMonospaced: Whether the label uses a monospaced font.
    ///   - isContentSansSerif: Whether the body content uses sans-serif typography.
    ///   - hasBorder: Whether a border is rendered around the accordion.
    public init(
        id: String? = nil,
        label: LocalizedText,
        content: ComponentContent,
        icon: SvgIcon? = nil,
        keyboardKey: String? = nil,
        isLabelMonospaced: Bool = false,
        isContentSansSerif: Bool = false,
        hasBorder: Bool = true,
    ) {
        self.id = id
        self.label = label
        self.content = content
        self.icon = icon
        self.keyboardKey = keyboardKey
        self.isLabelMonospaced = isLabelMonospaced
        self.isContentSansSerif = isContentSansSerif
        self.hasBorder = hasBorder
    }

    /// Creates a new configuration instance for `Accordion` using a `@Builder` element closure.
    ///
    /// - Parameters:
    ///   - id: Optional identifier. Falls back to a hash of the label if omitted.
    ///   - label: Header label text for the accordion section (a `LocalizedText`).
    ///   - content: Builder closure returning an array of HTML/SGML elements.
    ///   - icon: Optional SVG icon to display alongside the label.
    ///   - keyboardKey: Optional keyboard shortcut key indicator.
    ///   - isLabelMonospaced: Whether the label uses a monospaced font.
    ///   - isContentSansSerif: Whether the body content uses sans-serif typography.
    ///   - hasBorder: Whether a border is rendered around the accordion.
    public init(
        id: String? = nil,
        label: LocalizedText,
        @Builder<SGML.Element> content: () -> [any SGML.Element],
        icon: SvgIcon? = nil,
        keyboardKey: String? = nil,
        isLabelMonospaced: Bool = false,
        isContentSansSerif: Bool = false,
        hasBorder: Bool = true,
    ) {
        self.id = id
        self.label = label
        self.content = .element(content())
        self.icon = icon
        self.keyboardKey = keyboardKey
        self.isLabelMonospaced = isLabelMonospaced
        self.isContentSansSerif = isContentSansSerif
        self.hasBorder = hasBorder
    }
}
