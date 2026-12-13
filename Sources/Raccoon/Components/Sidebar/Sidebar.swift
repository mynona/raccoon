import HTML
import SGML
import SVG
import WebBuilders

/// `Sidebar` renders a navigation that is docked on the left on every screen size. A button on its border
/// collapses it to an icon rail; hovering or focusing an icon then shows its label as tooltip on the right.
/// The collapsed state is remembered in the browser.
///
/// The sidebar takes its own space (width and a right margin) and is sticky, so the page needs no padding for it:
///
/// ```swift
/// Body {
///     Div {
///         Sidebar(data).render()
///         Div { header; main }.class(SidebarStyles.page)
///     }
///     .class(SidebarStyles.shell)
/// }
/// .setAttribute(name: "x-data", value: "")   // the body is an Alpine scope
/// .sidebarLayout()
/// ```
///
/// The header uses `SidebarStyles.headerPadding`, which the toggle button is aligned with.
///
/// While collapsed, the menu filter and the section headings are hidden and every item shows its icon
/// only (`.dot` unless the item sets one).
public struct Sidebar: TemplateRepresentable {

    public let data: SidebarData

    typealias styles = SidebarStyles

    private static let navigation = LocalizedText(
        "sidebar.navigation",
        "Main navigation"
    )
    private static let toggle = LocalizedText(
        "sidebar.toggle",
        "Collapse or expand sidebar"
    )
    private static let filter = LocalizedText(
        "sidebar.filter",
        "Filter menu..."
    )
    private static let filterLabel = LocalizedText(
        "sidebar.filterLabel",
        "Filter menu"
    )
    private static let selected = LocalizedText(
        "sidebar.selected",
        "Currently selected:"
    )

    /// Default initializer using data configuration.
    public init(_ data: SidebarData) {
        self.data = data
    }

    @Builder<Element>
    func showToggleButton() -> [Element] {
        Button {
            Span {
                Svg.icon(.arrow_bar_left, width: 16, height: 16)
            }
            .class(styles.toggleIconExpanded)
            Span {
                Svg.icon(.arrow_bar_right, width: 16, height: 16)
            }
            .class(styles.toggleIconCollapsed)
        }
        .setAttribute(name: "@click", value: "$store.sidebar.toggle()")
        .setAttribute(name: ":aria-expanded", value: "!$store.sidebar.collapsed")
        .setAttribute(name: "aria-controls", value: data.id)
        .localized(.ariaLabel, data.toggleButtonAriaLabel ?? Self.toggle)
        .class(styles.toggleButton(isHeaderTall: data.hasTallHeader))
    }

    @Builder<Element>
    func showSearch() -> [Element] {
        if data.hasSearch {
            Div {
                SearchField(
                    SearchFieldData(
                        name: "sidebarSearchInput",
                        bindModel: "search",
                        bindRef: "searchInput",
                        placeholder: data.searchPlaceholder ?? Self.filter,
                        ariaLabel: data.searchAriaLabel ?? Self.filterLabel,
                        size: .sm
                    )
                )
                .render()
            }
            .class(styles.searchWrapper(isHeaderTall: data.hasTallHeader))
            .setAttribute(name: "@keydown.enter.prevent", value: "openFirst()")
        }
    }

    @Builder<Element>
    func showLabel(_ item: SidebarItem) -> [Element] {
        Span(item.label.resolved)
            .localized(item.label)
            .flagAttribute("data-sidebar-label")
            .class(styles.label)
    }

    @Builder<Element>
    func showItem(_ item: SidebarItem) -> [Element] {
        if item.isSelected {
            Span(Self.selected.resolved)
                .localized(Self.selected)
                .class("sr-only")
            InlineText(" ", isRaw: true)
            Div {
                Div { Svg.icon(item.icon, width: 16, height: 16) }
                    .class(styles.icon)
                showLabel(item)
            }
            .class(styles.selectedRow)
        }
        else {
            A {
                Div { Svg.icon(item.icon, width: 16, height: 16) }
                    .class(styles.icon)
                showLabel(item)
                if item.isOpenInNewTab {
                    Span {
                        Svg.icon(.arrow_up_right_square, width: 16, height: 16)
                    }
                    .class(styles.externalIcon)
                }
            }
            .href(item.href)
            .class(styles.link)
            .if(item.isOpenInNewTab) {
                $0.target(.blank)
                    .setAttribute(name: "rel", value: "noopener noreferrer")
            }
            .if(item.contentTracker != nil) {
                guard let tracker = item.contentTracker else { return $0 }
                return
                    $0
                    .flagAttribute("data-track-content")
                    .setAttribute(name: "data-content-name", value: tracker.name)
                    .setAttribute(name: "data-content-piece", value: tracker.piece)
                    .setAttribute(
                        name: "data-content-target",
                        value: tracker.target
                    )
            }
            .if(item.contentTracker?.impression == true) {
                $0.flagAttribute("data-track-impression")
            }
        }
    }

    @Builder<Element>
    func showSection(_ section: SidebarSection) -> [Element] {
        Div {
            if let title = section.title {
                H2(title.resolved)
                    .localized(title)
                    .class(styles.sectionTitle)
            }
            Ul {
                for item in section.items {
                    Li {
                        showItem(item)
                    }
                    .class(styles.item)
                    .addClass(
                        item.isSelected
                            ? styles.itemSelected : styles.itemDefault
                    )
                    .setAttribute(
                        name: "data-search",
                        value: ([item.label.english] + item.searchTerms)
                            .joined(separator: " ").lowercased()
                    )
                    .if(data.hasSearch) {
                        $0.setAttribute(name: "x-show", value: "matches($el)")
                    }
                }
            }
        }
        .if(data.hasSearch) {
            $0.setAttribute(name: "x-show", value: "sectionMatches($el)")
        }
    }

    @Builder<Element>
    func showTooltip() -> [Element] {
        Div {
            Span {}
                .setAttribute(name: "x-text", value: "tip")
        }
        .setAttribute(name: "role", value: "tooltip")
        .setAttribute(name: "aria-hidden", value: "true")
        .setAttribute(name: "x-show", value: "tip")
        .setAttribute(name: ":style", value: "'top:' + tipTop + 'px'")
        .flagAttribute("x-cloak")
        .class(styles.tooltip)
    }

    @Builder<Element>
    public func render() -> [Element] {
        Script()
            .src("/js/raccoon-sidebar.js")
            .setAttribute(name: "type", value: "text/javascript")

        DebugComment("Sidebar")
        Div {
            showToggleButton()

            Nav {
                showSearch()
                for section in data.sections {
                    showSection(section)
                }
            }
            .id(data.id)
            .localized(.ariaLabel, data.ariaLabel ?? Self.navigation)
            .class(styles.content(isHeaderTall: data.hasTallHeader))
            .setAttribute(name: "@mouseover", value: "showTip($event)")
            .setAttribute(name: "@mouseout", value: "hideTip()")
            .setAttribute(name: "@focusin", value: "showTip($event)")
            .setAttribute(name: "@focusout", value: "hideTip()")

            showTooltip()
        }
        .setAttribute(
            name: "x-data",
            value:
                "sidebar(\(JavaScriptEscaper.alpineStringLiteral(data.storageKey)))"
        )
        // Above the page header (z-30), which itself must stay above the item controls of article pages (z-20)
        .setAttribute(name: ":class", value: "!$store.modal && 'z-40'")
        .setAttribute(name: "@keydown.escape.window", value: "hideTip()")
        .class(styles.sidebar)
    }
}

extension ClassAttributeModifier where Self: SGML.Attributes & SGML.Mutable {

    /// Connects the page to the `Sidebar`: the `data-sidebar` attribute follows the collapsed state
    /// and `SidebarStyles.layout` lets the page react to it. Call it on `<body>`, which must be an Alpine scope.
    public func sidebarLayout() -> Self {
        setAttribute(name: "data-sidebar", value: "expanded")
            .setAttribute(
                name: ":data-sidebar",
                value: "$store.sidebar.collapsed ? 'collapsed' : 'expanded'"
            )
            .addClass(SidebarStyles.layout as? ClassAttributeValueType)
    }
}
