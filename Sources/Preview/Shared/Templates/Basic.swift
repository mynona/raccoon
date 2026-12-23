import HTML
import Raccoon
import SGML
import SVG
import WebBuilders

public struct Basic: TemplateRepresentable {
    typealias styles = BasicStyles

    let title: String?
    let contentPadding: Bool
    let toasts: [ToastItemData]
    let TEMPLATE_MAIN: [Element]

    public init(
        title: String? = nil,
        contentPadding: Bool = true,
        toasts: [ToastItemData] = [],
        @Builder<Element> _ builder: () -> [Element]
    ) {
        self.title = title
        self.contentPadding = contentPadding
        self.toasts = toasts
        self.TEMPLATE_MAIN = builder()
    }

    public init(
        contentPadding: Bool = true,
        toasts: [ToastItemData] = [],
        @Builder<Element> _ builder: () -> [Element]
    ) {
        self.title = nil
        self.contentPadding = contentPadding
        self.toasts = toasts
        self.TEMPLATE_MAIN = builder()
    }

    private func computeTitle() -> String {
        if let title = self.title, !title.isEmpty {
            return Self.pageTitle(title)
        }
        let currentPath = normalizedPath(PreviewRequest.path)
        for group in PreviewNavigation.groups {
            for section in group.sections {
                if let item = section.items.first(where: {
                    $0.url == currentPath
                }) {
                    return Self.pageTitle(item.title)
                }
            }
        }
        if currentPath == "/" || currentPath == "/preview" {
            return PreviewTexts.homeTitle
                .with(variables: ["name": PreviewTexts.productName]).resolved
        }
        return PreviewTexts.preview.resolved
    }

    /// "Preview – <name>": the name is fixed, the word around it follows the page language.
    private static func pageTitle(_ name: String) -> String {
        PreviewTexts.pageTitle.with(variables: ["title": name]).resolved
    }

    private func normalizedPath(_ path: String) -> String {
        if path.count > 1 && path.hasSuffix("/") {
            return String(path.dropLast())
        }
        return path
    }

    @Builder<Element>
    private func renderHeader() -> [Element] {
        HTML.Header {
            Div {
                Div {
                    Div {
                        // Left controls: dark/light toggle, theme switcher
                        Div {
                            // Dark-Light-Mode
                            DarkLightModeToggle(
                                DarkLightModeToggleData(
                                )
                            )
                            .render()

                            // Theme Switcher
                            ThemeSwitcher(
                                ThemeSwitcherData(
                                    align: .left,
                                )
                            )
                            .render()
                        }
                        .class(styles.topBarControls)

                        // Right controls: Language Switcher
                        Div {
                            LanguageSwitcher(
                                LanguageSwitcherData(
                                    languages: LanguageOption.builtIn,
                                    fallbackLanguage: PreviewRequest.lang
                                )
                            )
                            .render()
                        }
                        .class(styles.topBarRight)
                    }
                    .class(styles.headerRow)
                }
                .class(styles.headerContent)
            }
            .class(styles.headerContainer)
        }
        .setAttribute(name: "role", value: "banner")
        .class(styles.banner)
        .id("page-header")
    }

    /// The component names of the Preview navigation as sidebar sections. Component names are fixed terms.
    private func sidebarData() -> SidebarData {
        let currentPath = normalizedPath(PreviewRequest.path)

        return SidebarData(
            id: "preview-sidebar",
            ariaLabel: PreviewTexts.mainNavigation,
            searchPlaceholder: PreviewTexts.filterPlaceholder,
            searchAriaLabel: PreviewTexts.filterLabel,
            sections: PreviewNavigation.groups.flatMap { group in
                group.sections.map { section in
                    SidebarSection(
                        title: section.title,
                        items: section.items.map { item in
                            SidebarItem(
                                label: LocalizedText(verbatim: item.title),
                                href: item.url,
                                icon: PreviewNavigation.icons[item.title] ?? .dot,
                                isSelected: item.url == currentPath,
                                isOpenInNewTab: item.isOpenInNewTab
                            )
                        }
                    )
                }
            },
            // The LanguageSwitcher makes the header of the Preview taller
            hasTallHeader: true
        )
    }

    @Builder<Element>
    public func render() -> [Element] {
        Html {
            Head {
                Meta().charset("utf-8")
                Meta().name(.viewport)
                    .content("width=device-width, initial-scale=1")
                Title(computeTitle())
                Link(rel: .shortcutIcon).href("/images/favicon.ico")
                    .type("image/x-icon")
                Link(rel: .icon).href("/images/favicon.ico")
                    .type("image/x-icon")
                Link(rel: .stylesheet).href("/css/ibm-plex.css")
                Link(rel: .stylesheet).href("/css/raccoon-min.css")
                // Preview only: blocking scripts, so mode and theme are set before first paint
                Script().src("/js-preview/preview-detect-mode.js")
                Script().src("/js-preview/preview-detect-theme.js")
            }

            Body {
                Style("[x-cloak] { display: none !important; }")

                // Skip link (from Raccoon)
                SkipLink().render()

                // Sidebar on the left, top bar and workspace in the page column beside it
                Div {
                    Sidebar(sidebarData()).render()

                    Div {
                        // Top bar header with controls
                        renderHeader()

                        // Main CMS / Preview Workspace
                        Main {
                            if contentPadding {
                                Div {
                                    TEMPLATE_MAIN
                                }
                                .class(styles.contentContainer)
                            } else {
                                TEMPLATE_MAIN
                            }
                        }
                        .id("main")
                        .setAttribute(name: "role", value: "main")
                        .class(contentPadding ? styles.main : styles.mainNoPadding)
                    }
                    .class(SidebarStyles.page)
                }
                .class(SidebarStyles.shell)

                // Toast notifications container (pre-mounted live region)
                Toast(ToastData(initialToasts: toasts, position: .bottomEnd)).render()

                // Alpine bundle
                I18n.scripts()
                // Preview only: layout, paginator demo and toast demo components, registered before Alpine starts
                Script().src("/js-preview/preview-layout.js")
                Script().src("/js/raccoon-alpine-csp-bundle.js")
                // Preview only: a language switch is remembered in a cookie and the page is rendered again
                Script().src("/js-preview/preview-lang.js")
            }
            .setAttribute(name: "x-data", value: "")
            .class(styles.body)
            .sidebarLayout()
        }
        .lang(PreviewRequest.lang)
        .class(styles.html)
    }
}

public typealias TemplateBasic = Basic
