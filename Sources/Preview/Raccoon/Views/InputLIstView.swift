import HTML
import Raccoon
import SGML
import SVG
import Vapor
import WebBuilders

struct InputListView: TemplateRepresentable {

    let variants: [PreviewVariant<InputListData>] = [
        #previewVariant(
            tr(
                "Dynamic URL List",
                [
                    "de": "Dynamische URL-Liste",
                    "fr": "Liste d'URL dynamique",
                    "es": "Lista de URL dinámica",
                    "it": "Elenco URL dinamico",
                    "pt": "Lista dinâmica de URLs",
                    "nl": "Dynamische URL-lijst",
                    "da": "Dynamisk URL-liste",
                    "sv": "Dynamisk URL-lista",
                    "nb": "Dynamisk URL-liste",
                    "fi": "Dynaaminen URL-luettelo",
                    "is": "Kvikur vefslóðalisti",
                    "el": "Δυναμική λίστα διευθύνσεων URL",
                    "tr": "Dinamik URL listesi",
                    "hu": "Dinamikus URL-lista",
                    "hr": "Dinamički popis URL-ova",
                    "pl": "Dynamiczna lista adresów URL",
                    "sk": "Dynamický zoznam URL",
                    "cs": "Dynamický seznam URL",
                    "lb": "Dynamesch URL-Lëscht",
                ]
            ),
            InputListData(
                id: "refs",
                label: LabelData(id: "refs", title: "References"),
                values: ["https://vapor.codes", "https://swift.org"],
                validationType: .url,
                isReorderable: true
            )
        ),
        #previewVariant(
            tr(
                "Limited to 3 Entries (full)",
                de: "Auf 3 Einträge begrenzt (voll)",
                fr: "Limitée à 3 entrées (pleine)",
                es: "Limitada a 3 entradas (llena)",
                it: "Limitata a 3 voci (piena)"
            ),
            InputListData(
                id: "limited",
                label: LabelData(id: "limited", title: "Entries"),
                values: ["Swift", "Vapor", "PostgreSQL"],
                validationType: .custom(
                    pattern: "^.{1,200}$",
                    message: "1 to 200 characters"
                ),
                maxEntries: 3
            )
        ),
        #previewVariant(
            tr(
                "Limited to 3 Entries (initial values above the limit)",
                de: "Auf 3 Einträge begrenzt (Startwerte über dem Limit)",
                fr: "Limitée à 3 entrées (valeurs initiales au-dessus de la limite)",
                es: "Limitada a 3 entradas (valores iniciales por encima del límite)",
                it: "Limitata a 3 voci (valori iniziali oltre il limite)"
            ),
            InputListData(
                id: "overlimit",
                label: LabelData(id: "overlimit", title: "Entries"),
                values: ["a", "b", "c", "d"],
                validationType: .custom(
                    pattern: "^.{1,200}$",
                    message: "1 to 200 characters"
                ),
                maxEntries: 3
            )
        ),
        #previewVariant(
            tr(
                "Free Text, Limited to 15 Entries",
                de: "Freitext, auf 15 Einträge begrenzt",
                fr: "Texte libre, limitée à 15 entrées",
                es: "Texto libre, limitada a 15 entradas",
                it: "Testo libero, limitata a 15 voci"
            ),
            InputListData(
                id: "freetext",
                label: LabelData(id: "freetext", title: "Skills"),
                values: ["Design Research"],
                validationType: .custom(
                    pattern: "^.{1,200}$",
                    message: "1 to 200 characters"
                ),
                maxEntries: 15
            )
        ),
    ]

    func makeHtml(ctx: InputListData) -> String {
        let html = renderFragments(InputList(ctx).render())
        let formattedHtml = prettyHTML(html)
        let escapedHtml = escapeHTML(formattedHtml)
        return escapedHtml
    }

    @Builder<Element>
    func render() -> [Element] {

        Basic {

            Div {

                showComponentTitle("InputList")

                for variant in variants {

                    showVariantTitle(variant.label, variant.data)

                    showComponentPreview(
                        data: variant.code,
                        html: makeHtml(ctx: variant.data)
                    ) {
                        Div { InputList(variant.data).render() }
                            .class("mb-4 mt-12")
                    }

                }

            }
            .class("mt-4 space-y-6")

        }
        .render()

    }
}
