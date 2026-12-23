import HTML
import SGML
import Testing

@testable import Raccoon

private func renderHTML(_ elements: [any Element]) -> String {
    elements.map { Document(root: $0).render(indent: 0) }.joined()
}

/// Value of the first `name="..."` attribute in the markup.
private func attribute(_ name: String, in html: String) -> String? {
    guard let start = html.range(of: " \(name)=\"") else { return nil }
    let rest = html[start.upperBound...]
    return rest.firstIndex(of: "\"").map { String(rest[..<$0]) }
}

@Suite("PopOver")
struct PopOverTests {

    @Test("button and panel are wired by an id that is unique per instance")
    func wiresTriggerAndPanel() {
        let data = PopOverData(label: "Open", content: .html("Body"))
        let first = renderHTML(PopOver(data).render())
        let second = renderHTML(PopOver(data).render())

        let target = attribute("popovertarget", in: first)
        #expect(target != nil)
        #expect(first.contains("id=\"\(target ?? "")\""))
        #expect(first.contains("popover=\"auto\""))
        // Without a title the panel is named by its button
        #expect(first.contains("aria-labelledby=\"\(target ?? "")-trigger\""))
        #expect(first.contains("id=\"\(target ?? "")-trigger\""))
        #expect(attribute("popovertarget", in: second) != target)
    }

    @Test("renders html, markdown and element content")
    func rendersContent() {
        let contents: [(ComponentContent, String)] = [
            (.html("<em>raw</em>"), "<em>raw</em>"),
            (.markdown("**bold**"), "<strong>bold</strong>"),
            (.element { Span("element") }, "element</span>"),
        ]
        for (content, expected) in contents {
            let html = renderHTML(PopOver(PopOverData(label: "Open", content: content)).render())
            #expect(html.contains(expected))
        }
    }

    @Test("the close button hides its own panel and can be left out")
    func closeButton() {
        let data = PopOverData(id: "info", label: "Open", title: "Title", content: .html("Body"))
        let html = renderHTML(PopOver(data).render())
        #expect(html.contains("popovertargetaction=\"hide\""))
        #expect(html.contains("aria-label=\"Close\""))
        #expect(html.contains("aria-labelledby=\"info-title\""))

        let without = renderHTML(
            PopOver(
                PopOverData(label: "Open", content: .html("Body"), hasCloseButton: false)
            )
            .render()
        )
        #expect(!without.contains("popovertargetaction"))
    }

    @Test("a disabled popover renders only a disabled button")
    func disabled() {
        let html = renderHTML(
            PopOver(PopOverData(label: "Open", content: .html("Body"), state: .disabled)).render()
        )
        #expect(html.contains("disabled"))
        #expect(!html.contains("popover="))
        #expect(!html.contains("popovertarget="))
        #expect(!html.contains("<script"))
        #expect(!html.contains("Body"))
    }

    @Test("an icon button takes the label as its accessible name")
    func iconButton() {
        let html = renderHTML(
            PopOver(PopOverData(label: "Filter", content: .html("Body"), buttonType: .icon)).render()
        )
        #expect(html.contains("aria-label=\"Filter\""))
        #expect(!html.contains(">Filter</span>"))
        #expect(html.contains("<svg"))
    }

    @Test("escapes id and title; the trigger is an ActionButton")
    func escapes() {
        let html = renderHTML(
            PopOver(
                PopOverData(id: "a\"b", label: "Open", title: "<i>y</i>", content: .html("Body"))
            )
            .render()
        )
        #expect(html.contains("popovertarget=\"a&quot;b\""))
        #expect(html.contains("id=\"a&quot;b\""))
        #expect(html.contains("&lt;i&gt;y&lt;/i&gt;"))
        #expect(html.contains(ActionButtonStyles.secondaryButton))
        // A popover button must not submit a surrounding form
        #expect(!html.contains("type=\"submit\""))
    }
}
