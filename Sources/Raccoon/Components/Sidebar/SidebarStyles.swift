/// SidebarStyles
///
/// Design tokens and styling classes for the `Sidebar` component.
///
/// `group-data-[sidebar=collapsed]/body:` reacts to the `data-sidebar` attribute that `sidebarLayout()`
/// keeps in sync on the `<body>` with the collapsed state of the sidebar.
public struct SidebarStyles {

    // MARK: - Page layout
    /// The class `sidebarLayout()` adds to the `<body>`.
    public static let layout: String = "group/body"

    /// The row that holds the sidebar and the page column. The sidebar takes its own space (width and margin),
    /// so neither the header nor the content needs padding for it.
    public static let shell: String = "flex items-start min-h-dvh"

    /// The page column beside the sidebar: header and main. The right padding is as wide as the margin of the sidebar
    /// (`mr-6`), so the header and the content keep the same distance from the right edge of the window as from the sidebar.
    public static let page: String = "flex-1 min-w-0 pr-6"

    /// The padding the sidebar expects from the page header: the header is 54px high (62px from `md`,
    /// 78px from `xl`) and the toggle button is aligned with the header icons. Use it on the inner row of the header.
    /// A header with a taller row (the LanguageSwitcher makes it 14px taller) needs `SidebarData.hasTallHeader`.
    public static let headerPadding: String =
        "pt-3 pb-3 md:pt-4 md:pb-4 xl:pt-6 xl:pb-6"

    // MARK: - Animation
    // Opening and closing animate the sidebar width (the page column follows) and the padding of its
    // scrolling area; users who prefer reduced motion get no animation.
    static let animation: String = "motion-safe:transition-[padding] motion-safe:duration-200 motion-safe:ease-in-out"

    // MARK: - Container
    // The margin keeps the page 1.5rem away from the sidebar border. The toggle button sits half outside
    // (1rem), so 0.5rem stay free for its focus ring.
    public static let sidebar: String = [
        "group/sidebar sticky top-0 self-start h-dvh shrink-0 mr-6 print:hidden flex w-80 group-data-[sidebar=collapsed]/body:w-16 flex-col border-r motion-safe:transition-[width] motion-safe:duration-200 motion-safe:ease-in-out",
        CommonStyles.borderColorDefault,
        CommonStyles.backgroundLight,
    ]
    .joined(separator: " ")

    /// The scrolling area. It is `relative`, so that the absolutely positioned `sr-only` texts inside are clipped by it
    /// and cannot make the document scroll below the sidebar. Collapsed, the icons start below the header (54px, 62px from `md`, 78px from `xl`;
    /// 14px more with a tall header), clear of the toggle button.
    public static func content(isHeaderTall: Bool) -> String {
        [
            "relative flex-1 overflow-y-auto overflow-x-hidden overscroll-contain shadow-xl",
            "px-4 pt-4 xl:pt-6 group-data-[sidebar=collapsed]/body:px-0",
            animation,
            isHeaderTall
                ? "group-data-[sidebar=collapsed]/body:pt-[68px] md:group-data-[sidebar=collapsed]/body:pt-[76px] xl:group-data-[sidebar=collapsed]/body:pt-[92px]"
                : "group-data-[sidebar=collapsed]/body:pt-[54px] md:group-data-[sidebar=collapsed]/body:pt-[62px] xl:group-data-[sidebar=collapsed]/body:pt-[78px]",
            CommonStyles.backgroundLight,
        ]
        .joined(separator: " ")
    }

    // MARK: - Toggle button
    // Sits on the border line between sidebar and page, aligned with the header icons.
    // With a mouse it only shows while the sidebar is hovered or the button has keyboard focus;
    // touch screens have no hover, so the button stays visible there.
    // A tall header (for example with the LanguageSwitcher) centers its icons 7px lower.
    public static func toggleButton(isHeaderTall: Bool) -> String {
        [
            "pointer-fine:opacity-0 pointer-fine:group-hover/sidebar:opacity-100 focus-visible:opacity-100 motion-safe:transition-opacity",
            isHeaderTall
                ? "absolute right-0 top-[19px] md:top-[23px] xl:top-[31px]"
                : "absolute right-0 top-3 md:top-4 xl:top-6",
            "z-30 translate-x-1/2 inline-flex items-center justify-center size-8 rounded-full border shadow-xs",
            CommonStyles.cursorPointer,
            // Without a text color the icon takes the default button color, which is dark in dark mode
            "text-on-surface print:text-print",
            CommonStyles.borderColorDefault,
            CommonStyles.backgroundLight,
            toggleRings,
        ]
        .joined(separator: " ")
    }

    // The default rings use a black offset in dark mode, which shows as a black halo around the round button
    // and its icon. The offset takes the surface color of the sidebar instead.
    static let toggleRings: String =
        "hover:ring-2 hover:ring-offset-2 hover:ring-offset-surface hover:ring-hoverring focus:outline-none focus-within:ring-2 focus-within:ring-offset-2 focus-within:ring-offset-surface focus-within:ring-focusring"

    public static let toggleIconExpanded: String =
        "group-data-[sidebar=collapsed]/body:hidden"

    public static let toggleIconCollapsed: String =
        "hidden group-data-[sidebar=collapsed]/body:block"

    // MARK: - Menu filter
    // Centers the 51px search field on the toggle button: its middle is at 28px, 32px (md) and 40px (xl),
    // while the content padding is 16px (24px from xl), so the wrapper is pulled up by the difference.
    // With a tall header the toggle button is 7px lower, so the field moves with it.
    public static func searchWrapper(isHeaderTall: Bool) -> String {
        [
            isHeaderTall
                ? "px-4 pb-4 shrink-0 -mt-[6.5px] md:-mt-[2.5px]"
                : "px-4 pb-4 shrink-0 -mt-[13.5px] md:-mt-[9.5px]",
            collapsedHidden,
        ]
        .joined(separator: " ")
    }

    // MARK: - Sections and items
    public static let sectionTitle: String = [
        CommonStyles.textColorDefault,
        CommonStyles.borderColorDefault,
        CommonStyles.textSizeExtraLarge,
        CommonStyles.fontWeightBold,
        "p-4 border-b",
        collapsedHidden,
    ]
    .joined(separator: " ")

    public static let collapsedHidden: String =
        "group-data-[sidebar=collapsed]/body:hidden"

    public static let item: String =
        "border-b p-4 group-data-[sidebar=collapsed]/body:text-center"

    public static let itemDefault: String = "text-on-surface border-outline"

    public static let itemSelected: String = [
        "-mt-px border-t",
        CommonStyles.textColorSuccess,
        CommonStyles.borderColorTheme,
        CommonStyles.fontWeightSemibold,
        "bg-overlay-hover",
    ]
    .joined(separator: " ")

    public static let link: String = [
        "inline-flex items-center gap-2 p-1 max-w-full !no-underline",
        HyperLinkStyles.link,
        HyperLinkStyles.focus,
    ]
    .joined(separator: " ")

    public static let selectedRow: String = "inline-flex items-center gap-2"

    public static let icon: String = "flex-none"

    /// The label becomes screen-reader-only while collapsed; the tooltip shows it instead.
    public static let label: String =
        "min-w-0 break-words leading-normal group-data-[sidebar=collapsed]/body:sr-only"

    public static let externalIcon: String = "flex-none \(collapsedHidden)"

    // MARK: - Tooltip of the collapsed sidebar
    // Fixed, because the scrolling content area would clip an absolutely positioned tooltip.
    public static let tooltip: String = [
        "fixed left-[4.5rem] z-50 -translate-y-1/2 px-2 py-1 pointer-events-none",
        TooltipStyles.text,
        TooltipStyles.cornerRadius,
        TooltipStyles.backgroundColor,
    ]
    .joined(separator: " ")
}
