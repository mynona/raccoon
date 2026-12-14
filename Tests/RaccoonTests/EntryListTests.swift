import HTML
import SGML
import Testing

@testable import Raccoon

private func renderHTML(_ elements: [any Element]) -> String {
    elements.map { Document(root: $0).render(indent: 0) }.joined()
}

@Suite("EntryList")
struct EntryListTests {

    @Test("is a real list named by its heading, not a table")
    func rendersList() {
        let html = renderHTML(
            EntryList(
                EntryListData(
                    id: "skills",
                    title: "Skills",
                    entries: ["Swift", "Vapor"]
                )
            ).render()
        )
        #expect(html.contains("<ul"))
        #expect(html.contains("<li"))
        #expect(!html.contains("<table"))
        #expect(html.contains("<h2"))
        #expect(html.contains("id=\"skills-heading\""))
        #expect(html.contains("aria-labelledby=\"skills-heading\""))
        #expect(html.components(separatedBy: "<li").count - 1 == 2)
    }

    @Test("without a title there is no heading and no accessible name")
    func rendersWithoutTitle() {
        let html = renderHTML(EntryList(EntryListData(entries: ["One"])).render())
        #expect(html.contains("<ul"))
        #expect(!html.contains("<h2"))
        #expect(!html.contains("aria-labelledby"))
    }

    @Test("entries and title are plain text: markup is escaped")
    func escapesEntries() {
        let html = renderHTML(
            EntryList(
                EntryListData(
                    id: "a\"b",
                    title: "<i>T</i>",
                    entries: ["<b>bold</b> & more"]
                )
            ).render()
        )
        #expect(!html.contains("<b>"))
        #expect(!html.contains("<i>"))
        #expect(html.contains("&lt;b&gt;bold&lt;/b&gt; &amp; more"))
        #expect(html.contains("&lt;i&gt;T&lt;/i&gt;"))
        #expect(!html.contains("id=\"a\"b"))
    }

    @Test("an empty list renders no items")
    func rendersEmptyList() {
        let html = renderHTML(EntryList(EntryListData(entries: [])).render())
        #expect(!html.contains("<li"))
    }
}
