import HTML
import SGML
import SVG
import WebBuilders

public struct ByMeACoffee: TemplateRepresentable {
    let data: ByMeACoffeeData
    typealias styles = ByMeACoffeeStyles

    public init(
        _ data: ByMeACoffeeData
    ) {
        self.data = data
    }

    @Builder<Element>
    public func render() -> [Element] {

        let bmc = LocalizedText("bymeacoffee.buy", "Buy me a coffee")

        DebugComment(bmc.english)
        Div {

            A {

                Img(
                    src: "\(data.imageSrc)",
                    alt: ""
                )
                .width(data.imageWidth)
                .height(data.imageHeight)
                .loading(.lazy)

            }
            .href("https://buymeacoffee.com/\(data.dataSlug)")
            .target(.blank)
            .setAttribute(
                name: "rel",
                value: "noopener noreferrer"
            )
            .class(styles.link)
            .localized(.ariaLabel, bmc)
            // Matomo
            .flagAttribute("data-track-content")
            .setAttribute(
                name: "data-content-name",
                value: "buy-me-a-coffee"
            )
            .setAttribute(
                name: "data-content-piece",
                value: "link.buy-me-a-coffee"
            )
            .setAttribute(
                name: "data-content-target",
                value: "https://buymeacoffee.com/\(data.dataSlug)"
            )

        }
        .class(styles.container)

    }

}
