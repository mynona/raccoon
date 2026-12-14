/// Configuration data for the `EntryList` component: an optional heading and a list of plain text entries.
public struct EntryListData: Sendable {

    // MARK: - 1. Identity & Alpine Bindings
    public let id: String?

    // MARK: - 2. Content & Accessibility
    public let title: LocalizedText?

    // MARK: - 3. Value & Options
    public let entries: [LocalizedText]

    /// Creates a new configuration instance for `EntryList`.
    ///
    /// - Parameters:
    ///   - id: Prefix of the DOM id of the heading, which names the list for screen readers. Falls back to a
    ///     deterministic hash of the title.
    ///   - title: Optional heading of the list. Without a title the list has no heading and no accessible name.
    ///   - entries: The entries, one list item each. They are shown as plain text (never as markdown or HTML).
    public init(
        // 1. Identity & Alpine Bindings
        id: String? = nil,

        // 2. Content & Accessibility
        title: LocalizedText? = nil,

        // 3. Value & Options
        entries: [LocalizedText]
    ) {
        // 1. Identity & Alpine Bindings
        self.id = id

        // 2. Content & Accessibility
        self.title = title

        // 3. Value & Options
        self.entries = entries
    }
}
