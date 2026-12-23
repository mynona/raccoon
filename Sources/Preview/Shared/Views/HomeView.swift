import HTML
import Raccoon
import SGML
import SVG
import Vapor
import WebBuilders

struct HomeView: TemplateRepresentable {

    @Builder<Element>
    func render() -> [Element] {

        let name = ["name": PreviewTexts.productName]

        Basic(title: PreviewTexts.overview.resolved, contentPadding: false) {

            Div {
                showComponentTitle(
                    PreviewTexts.homeTitle.with(variables: name).resolved
                )

                P(PreviewTexts.homeIntro.with(variables: name).resolved)
                    .localized(PreviewTexts.homeIntro.with(variables: name))
                    .class(["mb-8 text-base", CommonStyles.textColorDefault].joined(separator: " "))
            }
            .class("max-w-6xl mx-auto p-6 md:p-8 lg:p-10")

        }
        .render()

    }
}
