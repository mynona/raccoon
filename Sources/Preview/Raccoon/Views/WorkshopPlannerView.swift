import HTML
import Raccoon
import SGML
import Vapor
import WebBuilders

struct WorkshopPlannerView: TemplateRepresentable {

    let variants: [PreviewVariant<WorkshopPlannerData>] = [
        #previewVariant(
            """
            // Default On-site WorkshopPlanner
            """,
            WorkshopPlannerData(
                id: "workshop-planner-onsite",
                defaultFormat: .onsite,
                defaultStartTime: "09:00",
                defaultParticipants: 8
            )
        ),
        #previewVariant(
            """
            // Remote WorkshopPlanner preset
            """,
            WorkshopPlannerData(
                id: "workshop-planner-remote",
                storageKey: "raccoon.workshopPlanner.remote",
                defaultFormat: .remote,
                defaultStartTime: "10:00",
                defaultParticipants: 12,
                buttonType: .secondary
            )
        ),
    ]

    func makeHtml(ctx: WorkshopPlannerData) -> String {
        let html = renderFragments(WorkshopPlanner(ctx).render())
        let formattedHtml = prettyHTML(html)
        return escapeHTML(formattedHtml)
    }

    @Builder<Element>
    func render() -> [Element] {
        Basic {
            Div {
                showComponentTitle("WorkshopPlanner")

                for variant in variants {
                    showVariantTitle(variant.label, variant.data)

                    showComponentPreview(
                        data: variant.code,
                        html: makeHtml(ctx: variant.data)
                    ) {
                        Div { WorkshopPlanner(variant.data).render() }
                            .class("mb-4 mt-8")
                    }
                }
            }
            .class("mt-4 space-y-6")
        }
        .render()
    }
}
