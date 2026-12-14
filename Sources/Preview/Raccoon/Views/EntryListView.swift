import HTML
import Raccoon
import SGML
import SVG
import Vapor
import WebBuilders

struct EntryListView: TemplateRepresentable {

    let variants: [PreviewVariant<EntryListData>] = [
        #previewVariant(
            tr(
                "With Heading",
                de: "Mit Überschrift",
                fr: "Avec titre",
                es: "Con título",
                it: "Con titolo"
            ),
            EntryListData(
                id: "skills",
                title: tr(
                    "Skills",
                    de: "Fähigkeiten",
                    fr: "Compétences",
                    es: "Habilidades",
                    it: "Competenze"
                ),
                entries: [
                    tr(
                        "Digital Service and Product Design",
                        de: "Digitales Service- und Produktdesign",
                        fr: "Conception de services et de produits numériques",
                        es: "Diseño de servicios y productos digitales",
                        it: "Progettazione di servizi e prodotti digitali"
                    ),
                    tr(
                        "Product Strategy",
                        de: "Produktstrategie",
                        fr: "Stratégie produit",
                        es: "Estrategia de producto",
                        it: "Strategia di prodotto"
                    ),
                    tr(
                        "Design Research",
                        de: "Designforschung",
                        fr: "Recherche en design",
                        es: "Investigación de diseño",
                        it: "Ricerca di design"
                    ),
                ]
            )
        ),
        #previewVariant(
            tr(
                "Without Heading",
                de: "Ohne Überschrift",
                fr: "Sans titre",
                es: "Sin título",
                it: "Senza titolo"
            ),
            EntryListData(
                entries: [
                    "2026 | Product Strategy and Product Roadmap (Roman Pichler)",
                    "2024 | Accessibility for Designers & Developers (Deque)",
                ]
            )
        ),
    ]

    func makeHtml(ctx: EntryListData) -> String {
        let html = renderFragments(EntryList(ctx).render())
        let formattedHtml = prettyHTML(html)
        let escapedHtml = escapeHTML(formattedHtml)
        return escapedHtml
    }

    @Builder<Element>
    func render() -> [Element] {

        Basic {

            Div {

                showComponentTitle("EntryList")

                for variant in variants {

                    showVariantTitle(variant.label, variant.data)

                    showComponentPreview(
                        data: variant.code,
                        html: makeHtml(ctx: variant.data)
                    ) {
                        Div { EntryList(variant.data).render() }
                            .class("mb-4 mt-12")
                    }

                }

            }
            .class("mt-4 space-y-6")

        }
        .render()

    }
}
