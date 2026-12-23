import HTML
import SGML
import Testing

@testable import Raccoon

private func renderHTML(_ elements: [any Element]) -> String {
    elements.map { Document(root: $0).render(indent: 0) }.joined()
}

@Suite("Statement")
struct StatementTests {

    @Test("title and text render as separate paragraphs")
    func rendersSeparateParagraphs() {
        let html = renderHTML(
            Statement(
                StatementData(
                    id: "building",
                    title: "Building meaningful products.",
                    content: "Good answers follow."
                )
            ).render()
        )
        #expect(html.components(separatedBy: "<p").count - 1 == 2)
        #expect(html.contains("id=\"building\""))
        #expect(html.contains("font-serif"))
        #expect(html.contains("text-2xl md:text-3xl lg:text-4xl print:text-lg"))
        #expect(html.contains("font-semibold\">Building meaningful products.</p>"))
        #expect(html.contains("<p>Good answers follow.</p>"))
    }

    @Test("markdown paragraphs remain separate")
    func rendersMarkdownParagraphs() {
        let html = renderHTML(
            Statement(StatementData(title: "T", content: "A **strong** word\n\nAnother paragraph.")).render()
        )
        #expect(html.contains("<strong>strong</strong>"))
        #expect(html.components(separatedBy: "<p").count - 1 == 3)
    }

    @Test("the title is plain text: markup is escaped")
    func escapesTitle() {
        let html = renderHTML(
            Statement(StatementData(id: "a\"b", title: "<i>T</i>")).render()
        )
        #expect(!html.contains("<i>"))
        #expect(html.contains("&lt;i&gt;T&lt;/i&gt;"))
        #expect(!html.contains("id=\"a\"b"))
    }

    @Test("a statement without title or text renders an empty paragraph")
    func rendersEmpty() {
        let html = renderHTML(Statement(StatementData()).render())
        #expect(html.contains("<p"))
        #expect(!html.contains("<span"))
    }

    @Test("text without a title has no title spacing")
    func textWithoutTitle() {
        let html = renderHTML(Statement(StatementData(content: "Text")).render())
        #expect(html.contains("<p>Text</p>"))
        #expect(!html.contains("mt-4"))
    }
}
