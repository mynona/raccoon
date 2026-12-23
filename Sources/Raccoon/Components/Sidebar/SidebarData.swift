/// One menu entry of the `Sidebar`.
public struct SidebarItem: Sendable {

    // MARK: - 2. Content & Accessibility
    /// Visible text. While the sidebar is collapsed it stays available to screen readers and is shown as tooltip.
    public let label: LocalizedText
    /// Destination URL.
    public let href: String

    // MARK: - 3. Value & Options (Data Payload)
    /// Extra words the menu filter matches besides the label, for example the route name. Defaults to none.
    public let searchTerms: [String]

    // MARK: - 5. Presentation & State
    /// Icon shown in front of the label. It is the only thing visible while the sidebar is collapsed.
    /// Defaults to `.dot`, so an item without a dedicated icon stays visible.
    public let icon: SvgIcon
    /// Whether this entry is the current page. It is then rendered as plain text instead of a link.
    public let isSelected: Bool
    /// Whether the link opens in a new tab. Adds `target="_blank"`, `rel="noopener noreferrer"` and an indicator icon.
    public let isOpenInNewTab: Bool

    // MARK: - 6. Analytics & Tracking
    /// Matomo content tracking of clicks on the link.
    public let contentTracker: MatomoContentTracker?

    /// Creates a new menu entry for `Sidebar`.
    ///
    /// - Parameters:
    ///   - label: Visible text. A string literal is shown as given in every language.
    ///   - href: Destination URL.
    ///   - searchTerms: Extra words the menu filter matches besides the label. Defaults to none.
    ///   - icon: Icon shown in front of the label. Defaults to `.dot`.
    ///   - isSelected: Whether this entry is the current page. Defaults to `false`.
    ///   - isOpenInNewTab: Whether the link opens in a new tab. Defaults to `false`.
    ///   - contentTracker: Matomo content tracking of clicks on the link. Defaults to `nil`.
    public init(
        // 2. Content & Accessibility
        label: LocalizedText,
        href: String,

        // 3. Value & Options
        searchTerms: [String] = [],

        // 5. Presentation & State
        icon: SvgIcon = .dot,
        isSelected: Bool = false,
        isOpenInNewTab: Bool = false,

        // 6. Analytics & Tracking
        contentTracker: MatomoContentTracker? = nil
    ) {
        self.label = label
        self.href = href
        self.searchTerms = searchTerms
        self.icon = icon
        self.isSelected = isSelected
        self.isOpenInNewTab = isOpenInNewTab
        self.contentTracker = contentTracker
    }
}

/// A group of menu entries of the `Sidebar` with an optional heading.
public struct SidebarSection: Sendable {

    // MARK: - 2. Content & Accessibility
    /// Heading of the group. It is hidden while the sidebar is collapsed. Defaults to `nil` (no heading).
    public let title: LocalizedText?

    // MARK: - 3. Value & Options (Data Payload)
    /// The menu entries of the group.
    public let items: [SidebarItem]

    /// Creates a new group for `Sidebar`.
    ///
    /// - Parameters:
    ///   - title: Heading of the group. Defaults to `nil` (no heading).
    ///   - items: The menu entries of the group.
    public init(
        title: LocalizedText? = nil,
        items: [SidebarItem]
    ) {
        self.title = title
        self.items = items
    }
}

/// Configuration data for the `Sidebar` component. Serves as the public API contract.
public struct SidebarData: Sendable {

    // MARK: - 1. Identity & Alpine Bindings
    /// HTML `id` attribute of the navigation landmark. Defaults to `"sidebar"`.
    public let id: String
    /// Key under which the collapsed state is remembered in the browser (`localStorage`). Sidebars of
    /// different pages or apps that must not share their state need different keys. Defaults to `id`.
    public let storageKey: String

    // MARK: - 2. Content & Accessibility
    /// Accessible name of the navigation landmark. Defaults to the translated "Main navigation".
    public let ariaLabel: LocalizedText?
    /// Accessible name of the collapse/expand button. Defaults to the translated "Collapse or expand sidebar".
    public let toggleButtonAriaLabel: LocalizedText?
    /// Placeholder of the menu filter. Defaults to the translated "Filter menu...".
    public let searchPlaceholder: LocalizedText?
    /// Accessible name of the menu filter. Defaults to the translated "Filter menu".
    public let searchAriaLabel: LocalizedText?

    // MARK: - 3. Value & Options (Data Payload)
    /// The groups of menu entries.
    public let sections: [SidebarSection]

    // MARK: - 5. Presentation & State
    /// Whether the menu filter is shown while the sidebar is expanded. Defaults to `true`.
    public let hasSearch: Bool
    /// Whether the page header is 14px taller than the default, for example because it holds the
    /// `LanguageSwitcher`. The toggle button, the menu filter and the collapsed icons then move down with it.
    /// Defaults to `false`.
    public let hasTallHeader: Bool

    /// Creates a new configuration instance for `Sidebar`.
    ///
    /// The sidebar is docked on every screen size and can be collapsed to an icon rail with a button.
    /// The collapsed state is remembered in the browser. The page needs a header with the padding of
    /// `SidebarStyles.headerPadding`, a `<body>` that is an Alpine scope and calls `sidebarLayout()`,
    /// and a row (`SidebarStyles.shell`) that holds the sidebar and the page column (`SidebarStyles.page`).
    ///
    /// - Parameters:
    ///   - id: HTML `id` attribute of the navigation landmark. Defaults to `"sidebar"`.
    ///   - storageKey: Key under which the collapsed state is remembered in the browser. `nil` uses `id`.
    ///   - ariaLabel: Accessible name of the navigation landmark. `nil` uses the translated built-in default.
    ///   - toggleButtonAriaLabel: Accessible name of the collapse/expand button. `nil` uses the translated built-in default.
    ///   - searchPlaceholder: Placeholder of the menu filter. `nil` uses the translated built-in default.
    ///   - searchAriaLabel: Accessible name of the menu filter. `nil` uses the translated built-in default.
    ///   - sections: The groups of menu entries.
    ///   - hasSearch: Whether the menu filter is shown while expanded. Defaults to `true`.
    ///   - hasTallHeader: Whether the page header is 14px taller than the default. Defaults to `false`.
    public init(
        // 1. Identity & Alpine Bindings
        id: String = "sidebar",
        storageKey: String? = nil,

        // 2. Content & Accessibility
        ariaLabel: LocalizedText? = nil,
        toggleButtonAriaLabel: LocalizedText? = nil,
        searchPlaceholder: LocalizedText? = nil,
        searchAriaLabel: LocalizedText? = nil,

        // 3. Value & Options
        sections: [SidebarSection],

        // 5. Presentation & State
        hasSearch: Bool = true,
        hasTallHeader: Bool = false
    ) {
        self.id = id
        self.storageKey = storageKey ?? id
        self.ariaLabel = ariaLabel
        self.toggleButtonAriaLabel = toggleButtonAriaLabel
        self.searchPlaceholder = searchPlaceholder
        self.searchAriaLabel = searchAriaLabel
        self.sections = sections
        self.hasSearch = hasSearch
        self.hasTallHeader = hasTallHeader
    }
}
