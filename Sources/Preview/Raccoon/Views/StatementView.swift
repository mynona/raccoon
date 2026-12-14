import HTML
import Raccoon
import SGML
import SVG
import Vapor
import WebBuilders

struct StatementView: TemplateRepresentable {

    let variants: [PreviewVariant<StatementData>] = [
        #previewVariant(
            tr(
                "Title and Text",
                de: "Titel und Text",
                fr: "Titre et texte",
                es: "Título y texto",
                it: "Titolo e testo"
            ),
            StatementData(
                id: "statement-1",
                title: tr(
                    "Building meaningful products starts with asking the right questions.",
                    de: "Sinnvolle Produkte entstehen, wenn man die richtigen Fragen stellt.",
                    fr: "Créer des produits utiles commence par poser les bonnes questions.",
                    es: "Crear productos con sentido empieza por hacer las preguntas correctas.",
                    it: "Creare prodotti significativi inizia dal porre le domande giuste."
                ),
                content: tr(
                    "Good answers follow naturally when the problem is understood deeply.\n\nClear questions help us find useful solutions.",
                    de: "Gute Antworten ergeben sich von selbst, wenn das Problem tief verstanden ist.\n\nKlare Fragen helfen uns, nützliche Lösungen zu finden.",
                    fr: "De bonnes réponses suivent naturellement quand le problème est bien compris.\n\nDes questions claires nous aident à trouver des solutions utiles.",
                    es: "Las buenas respuestas llegan solas cuando se entiende el problema a fondo.\n\nLas preguntas claras nos ayudan a encontrar soluciones útiles.",
                    it: "Le buone risposte arrivano da sole quando il problema è compreso a fondo.\n\nDomande chiare ci aiutano a trovare soluzioni utili."
                )
            )
        ),
        #previewVariant(
            tr(
                "Text Only",
                de: "Nur Text",
                fr: "Texte seul",
                es: "Solo texto",
                it: "Solo testo"
            ),
            StatementData(
                content: tr(
                    "I bring a metric-driven mindset, a commitment to clarity, and a belief that good solutions emerge from thoughtful questions and evidence, not assumptions.",
                    de: "Ich bringe eine kennzahlengetriebene Denkweise mit, den Anspruch auf Klarheit und die Überzeugung, dass gute Lösungen aus durchdachten Fragen und Belegen entstehen, nicht aus Annahmen.",
                    fr: "J'apporte un état d'esprit axé sur les indicateurs, un souci de clarté et la conviction que les bonnes solutions naissent de questions réfléchies et de preuves, pas d'hypothèses.",
                    es: "Aporto una mentalidad basada en métricas, un compromiso con la claridad y la convicción de que las buenas soluciones surgen de preguntas reflexivas y evidencias, no de suposiciones.",
                    it: "Porto una mentalità orientata alle metriche, un impegno per la chiarezza e la convinzione che le buone soluzioni nascano da domande ponderate e prove, non da supposizioni."
                )
            )
        ),
    ]

    func makeHtml(ctx: StatementData) -> String {
        let html = renderFragments(Statement(ctx).render())
        let formattedHtml = prettyHTML(html)
        let escapedHtml = escapeHTML(formattedHtml)
        return escapedHtml
    }

    @Builder<Element>
    func render() -> [Element] {

        Basic {

            Div {

                showComponentTitle("Statement")

                for variant in variants {

                    showVariantTitle(variant.label, variant.data)

                    showComponentPreview(
                        data: variant.code,
                        html: makeHtml(ctx: variant.data)
                    ) {
                        Div { Statement(variant.data).render() }
                            .class("mb-4 mt-12")
                    }

                }

            }
            .class("mt-4 space-y-6")

        }
        .render()

    }
}
