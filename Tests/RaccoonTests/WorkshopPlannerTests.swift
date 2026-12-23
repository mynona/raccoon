import Foundation
import HTML
import SGML
import Testing

@testable import Raccoon

private func renderHTML(_ elements: [any Element]) -> String {
    elements.map { Document(root: $0).render(indent: 0) }.joined()
}

@Suite("WorkshopPlanner")
struct WorkshopPlannerTests {

    @Test("renders trigger button, script, Alpine lightbox, and mount container")
    func rendersWorkshopPlannerStructure() async throws {
        let data = WorkshopPlannerData(
            id: "planner-test",
            storageKey: "test.workshopPlanner",
            defaultFormat: .remote,
            defaultStartTime: "10:00",
            defaultParticipants: 10
        )
        let html = renderHTML(WorkshopPlanner(data).render())

        #expect(html.contains("/js/raccoon-workshop-planner.js"))
        #expect(html.contains("Prototype your workshop"))
        #expect(html.contains("workshopPlannerLightbox("))
        #expect(html.contains("test.workshopPlanner"))
        #expect(html.contains("x-trap.noscroll=\"isOpen\""))
        #expect(html.contains("data-workshop-planner-root"))
        #expect(html.contains("remote"))
    }
}
