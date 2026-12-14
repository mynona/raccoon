import HTML
import SGML
import Testing

@testable import Raccoon

private func renderHTML(_ elements: [any Element]) -> String {
    elements.map { Document(root: $0).render(indent: 0) }.joined()
}

@Suite("Sidebar")
struct SidebarTests {

    private let data = SidebarData(
        sections: [
            SidebarSection(
                items: [
                    SidebarItem(label: "Back", href: "/home", icon: .arrow_left)
                ]
            ),
            SidebarSection(
                title: "Content",
                items: [
                    SidebarItem(
                        label: "Topics",
                        href: "/topics",
                        searchTerms: ["tags"],
                        icon: .tags
                    ),
                    SidebarItem(label: "Articles", href: "/articles"),
                    SidebarItem(
                        label: "Pages",
                        href: "/pages",
                        isSelected: true
                    ),
                    SidebarItem(
                        label: "Preview",
                        href: "/preview",
                        isOpenInNewTab: true,
                        contentTracker: MatomoContentTracker(
                            name: "menu",
                            piece: "link.preview",
                            target: "/preview"
                        )
                    ),
                ]
            ),
        ]
    )

    @Test("renders a docked sidebar with toggle button, navigation landmark and tooltip")
    func rendersSidebar() {
        let html = renderHTML(Sidebar(data).render())

        #expect(html.contains("/js/raccoon-sidebar.js"))
        #expect(html.contains("x-data=\"sidebar("))
        #expect(html.contains(SidebarStyles.sidebar))
        #expect(html.contains("<nav"))
        #expect(html.contains("id=\"sidebar\""))
        #expect(html.contains("aria-label=\"Main navigation\""))
        #expect(html.contains("@click=\"$store.sidebar.toggle()\""))
        #expect(html.contains(":aria-expanded=\"!$store.sidebar.collapsed\""))
        #expect(html.contains("aria-controls=\"sidebar\""))
        #expect(html.contains("aria-label=\"Collapse or expand sidebar\""))
        // the icon has the text color of the surface, not the (dark) default color of a button
        #expect(html.contains("text-on-surface"))
        #expect(html.contains("role=\"tooltip\""))
        #expect(html.contains("x-text=\"tip\""))
        // the sidebar takes its own space instead of overlaying the page
        #expect(html.contains("sticky top-0"))
        #expect(html.contains("mr-6"))
        #expect(!html.contains("fixed inset-y-0"))
        // no off-canvas menu: the sidebar stays visible on small screens
        #expect(!html.contains("role=\"dialog\""))
        #expect(!html.contains("lg:hidden"))
    }

    @Test("animates opening and closing with Tailwind classes that respect reduced motion")
    func animatesWidth() {
        let html = renderHTML(Sidebar(data).render())

        #expect(html.contains("motion-safe:transition-[width]"))
        #expect(html.contains("motion-safe:duration-200"))
        #expect(html.contains("motion-safe:transition-[padding]"))
    }

    @Test("renders sections, headings, links and the current item as text")
    func rendersItems() {
        let html = renderHTML(Sidebar(data).render())

        #expect(html.contains("<h2"))
        #expect(html.contains("Content"))
        #expect(html.contains("href=\"/topics\""))
        #expect(html.contains("data-search=\"topics tags\""))
        #expect(!html.contains("href=\"/pages\""))
        #expect(html.contains("Currently selected:"))
        #expect(html.contains("text-green") || html.contains(SidebarStyles.itemSelected))
        #expect(html.contains("target=\"_blank\""))
        #expect(html.contains("rel=\"noopener noreferrer\""))
        #expect(html.contains("data-content-name=\"menu\""))
        #expect(html.contains("data-content-target=\"/preview\""))
    }

    @Test("an item without an icon shows the dot, so it stays visible when collapsed")
    func fallbackIcon() {
        let item = SidebarItem(label: "Articles", href: "/articles")

        #expect(item.icon == .dot)
        #expect(renderHTML(Sidebar(data).render()).contains("bi-dot") || renderHTML(Sidebar(data).render()).contains("<svg"))
    }

    @Test("hides the filter, headings and labels while collapsed")
    func collapsedState() {
        let html = renderHTML(Sidebar(data).render())

        #expect(html.contains("group-data-[sidebar=collapsed]/body:hidden"))
        #expect(html.contains("group-data-[sidebar=collapsed]/body:sr-only"))
        #expect(html.contains("showTip($event)"))
        #expect(html.contains("data-sidebar-label"))
    }

    @Test("filters sections and items with the menu filter")
    func filtering() {
        let html = renderHTML(Sidebar(data).render())

        #expect(html.contains("name=\"sidebarSearchInput\""))
        #expect(html.contains("x-model=\"search\""))
        #expect(html.contains("x-show=\"sectionMatches($el)\""))
        #expect(html.contains("x-show=\"matches($el)\""))
        #expect(html.contains("@keydown.enter.prevent=\"openFirst()\""))

        let withoutSearch = renderHTML(
            Sidebar(SidebarData(sections: data.sections, hasSearch: false)).render()
        )
        #expect(!withoutSearch.contains("sidebarSearchInput"))
        #expect(!withoutSearch.contains("matches($el)"))
    }

    @Test("a tall header moves the toggle button, the filter and the collapsed icons down")
    func tallHeader() {
        let standard = renderHTML(Sidebar(data).render())
        #expect(standard.contains("top-3 md:top-4 xl:top-6"))
        #expect(standard.contains("-mt-[13.5px] md:-mt-[9.5px]"))
        #expect(standard.contains("group-data-[sidebar=collapsed]/body:pt-[54px]"))

        let tall = renderHTML(
            Sidebar(SidebarData(sections: data.sections, hasTallHeader: true)).render()
        )
        #expect(tall.contains("top-[19px] md:top-[23px] xl:top-[31px]"))
        #expect(tall.contains("-mt-[6.5px] md:-mt-[2.5px]"))
        #expect(tall.contains("group-data-[sidebar=collapsed]/body:pt-[68px]"))
        #expect(!tall.contains("top-3 md:top-4 xl:top-6"))
    }

    @Test("passes the storage key to the script, so each page keeps its own collapsed state")
    func storageKey() {
        let byId = renderHTML(Sidebar(SidebarData(id: "cms", sections: [])).render())
        #expect(byId.contains("x-data=\"sidebar(&#39;cms&#39;)\"") || byId.contains("x-data=\"sidebar('cms')\""))

        let explicit = renderHTML(
            Sidebar(SidebarData(id: "cms", storageKey: "cms-articles", sections: [])).render()
        )
        #expect(explicit.contains("cms-articles"))
        #expect(!explicit.contains("sidebar('cms')"))
    }

    @Test("uses the translated texts it is given")
    func customTexts() {
        let html = renderHTML(
            Sidebar(
                SidebarData(
                    id: "main-menu",
                    ariaLabel: "Site menu",
                    toggleButtonAriaLabel: "Fold",
                    sections: []
                )
            ).render()
        )

        #expect(html.contains("id=\"main-menu\""))
        #expect(html.contains("aria-label=\"Site menu\""))
        #expect(html.contains("aria-label=\"Fold\""))
    }

    @Test("sidebarLayout connects the body to the collapsed state")
    func sidebarLayout() {
        let html = renderHTML([Body {}.sidebarLayout()])

        #expect(html.contains("data-sidebar=\"expanded\""))
        #expect(html.contains(":data-sidebar=\"$store.sidebar.collapsed ? &#39;collapsed&#39; : &#39;expanded&#39;\"") || html.contains(":data-sidebar=\"$store.sidebar.collapsed ? 'collapsed' : 'expanded'\""))
        #expect(html.contains("group/body"))
    }

    @Test("renders no syntax the Alpine CSP parser rejects")
    func cspSafe() {
        let html = renderHTML(Sidebar(data).render())

        #expect(!html.contains("??"))
        #expect(!html.contains("?."))
        #expect(!html.contains("=>"))
        #expect(!html.contains("`"))
    }

    @Test("selected item uses overlay-hover background whether expanded or collapsed")
    func selectedItemBackground() {
        let html = renderHTML(Sidebar(data).render())

        #expect(html.contains(SidebarStyles.itemSelected))
        #expect(html.contains("bg-overlay-hover"))
    }
}
