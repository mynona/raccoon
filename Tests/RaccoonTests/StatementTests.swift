import HTML
import SGML
import Testing

@testable import Raccoon

private func renderHTML(_ elements: [any Element]) -> String {
    elements.map { Document(root: $0).render(indent: 0) }.joined()
}

@Suite("Statement")
struct StatementTests {

    @Test("title and text are one paragraph with the classes of the about page")
    func rendersOneParagraph() {
        let html = renderHTML(
            Statement(
                StatementData(
                    id: "building",
                    title: "Building meaningful products.",
                    content: "Good answers follow."
                )
            ).render()
        )
        #expect(html.components(separatedBy: "<p").count - 1 == 1)
        #expect(html.contains("id=\"building\""))
        #expect(html.contains("font-serif"))
        #expect(html.contains("text-2xl md:text-3xl lg:text-4xl print:text-lg"))
        #expect(html.contains("font-semibold\">Building meaningful products.</span> Good answers follow."))
    }

    @Test("the text is inline markdown without its own paragraph")
    func rendersInlineMarkdown() {
        let html = renderHTML(
            Statement(StatementData(title: "T", content: "A **strong** word")).render()
        )
        #expect(html.contains("<strong>strong</strong>"))
        #expect(html.components(separatedBy: "<p").count - 1 == 1)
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
}
