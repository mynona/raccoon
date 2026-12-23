import HTML
import SGML
import Testing

@testable import Raccoon

private func renderHTML(_ elements: [any Element]) -> String {
    elements.map { Document(root: $0).render(indent: 0) }.joined()
}

@Suite("Breadcrumb")
struct BreadcrumbTests {

    @Test("renders path titles as links")
    func rendersPathTitles() async throws {

        let ctx = BreadcrumbData(paths: [
            BreadcrumbPath(title: "Blog", href: "/blog/")
        ])
        let html = renderHTML(Breadcrumb(ctx).render())
        #expect(html.contains("Blog"))
        #expect(html.contains("/blog/"))
    }

    @Test("renders nav element")
    func rendersNavElement() async throws {

        let ctx = BreadcrumbData(paths: [
            BreadcrumbPath(title: "Home", href: "/")
        ])
        let html = renderHTML(Breadcrumb(ctx).render())
        #expect(html.contains("<nav"))
        #expect(html.contains("aria-label=\"Breadcrumb\""))
        #expect(html.contains(BreadcrumbStyles.list))
        #expect(html.contains("whitespace-nowrap"))
    }

    @Test("renders home link when showHome is true")
    func rendersHomeLinkWhenEnabled() async throws {

        let ctx = BreadcrumbData(
            paths: [],
            hasHome: true,
        )
        let html = renderHTML(Breadcrumb(ctx).render())
        #expect(html.contains("/home/"))
        #expect(!html.contains("hreflang"))
        #expect(html.contains("aria-label=\"Home\""))
        #expect(html.contains("data-content-piece=\"link.home\""))
        #expect(html.contains("data-content-target=\"/home\""))
        #expect(html.contains("class=\"hidden md:inline-block underline underline-offset-8"))
        #expect(html.contains("group-focus:!no-underline\">Home</span>"))
    }

    @Test("renders current segment with page semantics as span")
    func rendersCurrentSegmentWithPageSemantics() async throws {

        let ctx = BreadcrumbData(paths: [
            BreadcrumbPath(title: "Level 1", href: "/one"),
            BreadcrumbPath(
                title: "Level 2",
                href: "/one/two"
            ),
            BreadcrumbPath(
                title: "Level 3",
                href: "/one/two/three",
                isCurrentPathSegment: true
            ),
        ])
        let html = renderHTML(Breadcrumb(ctx).render())
        #expect(html.contains("aria-current=\"page\""))
        #expect(html.contains("class=\"sr-only\">Level 3</span>"))
        #expect(!html.contains("href=\"\""))
        #expect(html.contains(">…</span>"))
        #expect(html.contains(">Level 3</span>"))
    }

    @Test("renders current segment title directly for short breadcrumb trails")
    func rendersCurrentSegmentTitleForShortTrail() async throws {

        let ctx = BreadcrumbData(paths: [
            BreadcrumbPath(title: "Level 1", href: "/one"),
            BreadcrumbPath(
                title: "Level 2",
                href: "/one/two",
                isCurrentPathSegment: true
            ),
        ])
        let html = renderHTML(Breadcrumb(ctx).render())
        #expect(html.contains("aria-current=\"page\""))
        #expect(html.contains(">Level 2</span>"))
        #expect(!html.contains(">…</span>"))
    }

    @Test("renders separators as decorative only")
    func rendersSeparatorsAsDecorativeOnly() async throws {

        let ctx = BreadcrumbData(
            paths: [
                BreadcrumbPath(
                    title: "Level 1",
                    href: "/one"
                ),
                BreadcrumbPath(
                    title: "Level 2",
                    href: "/one/two",
                    isCurrentPathSegment: true
                ),
            ],
            hasHome: true,
        )
        let html = renderHTML(Breadcrumb(ctx).render())
        #expect(html.contains("aria-hidden=\"true\""))
        #expect(html.contains("data-content-piece=\"link.level-1\""))
        #expect(html.contains("data-content-target=\"/one\""))
    }

    @Test("renders empty when paths is nil")
    func rendersNothingWithNilPaths() async throws {

        let ctx = BreadcrumbData(paths: nil)
        let html = renderHTML(Breadcrumb(ctx).render())
        #expect(!html.contains("<nav"))
    }

    @Test("handles empty title in path")
    func handlesEmptyTitle() async throws {
        let ctx = BreadcrumbData(paths: [
            BreadcrumbPath(title: "", href: "/empty/")
        ])
        let html = renderHTML(Breadcrumb(ctx).render())
        #expect(html.contains("/empty/"))
    }

    @Test("handles missing href in path")
    func handlesMissingHref() async throws {
        let ctx = BreadcrumbData(paths: [
            BreadcrumbPath(title: "NoHref", href: "")
        ])
        let html = renderHTML(Breadcrumb(ctx).render())
        #expect(html.contains("NoHref"))
    }

    // MARK: localization

    @Test("the home link and the nav label are translated with markers")
    func localizedHomeAndNavigation() {
        let ctx = BreadcrumbData(paths: [], hasHome: true)
        let english = renderHTML(Breadcrumb(ctx).render())
        #expect(
            english.contains("data-i18n-aria-label=\"breadcrumb.navigation\"")
        )
        #expect(english.contains("data-i18n=\"breadcrumb.home\""))
        #expect(english.contains(">Home</span>"))

        let german = I18n.render(language: "de") {
            renderHTML(Breadcrumb(ctx).render())
        }
        #expect(german.contains("aria-label=\"Brotkrümelnavigation\""))
        #expect(german.contains("aria-label=\"Startseite\""))
        #expect(german.contains(">Startseite</span>"))
    }
}
