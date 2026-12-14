/// Configuration data for the `Statement` component: a large statement with a bold title and a text that continues it.
public struct StatementData: Sendable {

    // MARK: - 1. Identity & Alpine Bindings
    public let id: String?

    // MARK: - 2. Content & Accessibility
    public let title: LocalizedText?

    // MARK: - 3. Value & Options
    public let content: LocalizedText?

    /// Creates a new configuration instance for `Statement`.
    ///
    /// - Parameters:
    ///   - id: Optional DOM id of the statement, for example as the target of a link in a table of contents.
    ///   - title: Optional bold start of the statement. It is shown as plain text.
    ///   - content: Optional markdown text that continues the title in the same paragraph.
    public init(
        // 1. Identity & Alpine Bindings
        id: String? = nil,

        // 2. Content & Accessibility
        title: LocalizedText? = nil,

        // 3. Value & Options
        content: LocalizedText? = nil
    ) {
        // 1. Identity & Alpine Bindings
        self.id = id

        // 2. Content & Accessibility
        self.title = title

        // 3. Value & Options
        self.content = content
    }
}
