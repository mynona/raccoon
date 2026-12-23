import HTML
import Raccoon
import SGML
import SVG
import Vapor
import WebBuilders

struct PopOverView: TemplateRepresentable {

    var variants: [PreviewVariant<PopOverData>] {
        [
            #previewVariant(
                tr(
                    "Markdown with title",
                    de: "Markdown mit Titel",
                    fr: "Markdown avec titre",
                    es: "Markdown con título",
                    it: "Markdown con titolo"
                ),
                PopOverData(
                    label: tr("Dimensions", de: "Abmessungen", fr: "Dimensions", es: "Dimensiones", it: "Dimensioni"),
                    title: tr("Dimensions", de: "Abmessungen", fr: "Dimensions", es: "Dimensiones", it: "Dimensioni"),
                    content: .markdown(
                        tr(
                            "Set the dimensions for the **layer**.",
                            de: "Lege die Abmessungen für die **Ebene** fest.",
                            fr: "Définissez les dimensions du **calque**.",
                            es: "Define las dimensiones de la **capa**.",
                            it: "Imposta le dimensioni del **livello**."
                        )
                    )
                )
            ),
            #previewVariant(
                tr(
                    "Form elements, preferred side right",
                    de: "Formularelemente, bevorzugte Seite rechts",
                    fr: "Éléments de formulaire, côté préféré à droite",
                    es: "Elementos de formulario, lado preferido derecho",
                    it: "Elementi di modulo, lato preferito destro"
                ),
                PopOverData(
                    label: tr("Edit size", de: "Größe ändern", fr: "Modifier la taille", es: "Editar tamaño", it: "Modifica dimensione"),
                    title: tr("Size", de: "Größe", fr: "Taille", es: "Tamaño", it: "Dimensione"),
                    content: .element {
                        InputField(
                            InputFieldData(
                                id: "popover-width",
                                label: LabelData(
                                    id: "popover-width",
                                    title: tr("Width", de: "Breite", fr: "Largeur", es: "Ancho", it: "Larghezza"),
                                    isRequired: false
                                ),
                                value: "100%"
                            )
                        )
                        .render()
                    },
                    position: .right,
                    buttonType: .primary
                )
            ),
            #previewVariant(
                tr(
                    "Help button",
                    de: "Hilfe-Button",
                    fr: "Bouton d'aide",
                    es: "Botón de ayuda",
                    it: "Pulsante di aiuto"
                ),
                PopOverData(
                    label: tr("Password rules", de: "Passwortregeln", fr: "Règles du mot de passe", es: "Reglas de contraseña", it: "Regole per la password"),
                    title: tr("Password rules", de: "Passwortregeln", fr: "Règles du mot de passe", es: "Reglas de contraseña", it: "Regole per la password"),
                    content: .markdown(
                        tr(
                            "- At least 12 characters\n- One number",
                            de: "- Mindestens 12 Zeichen\n- Eine Zahl",
                            fr: "- Au moins 12 caractères\n- Un chiffre",
                            es: "- Al menos 12 caracteres\n- Un número",
                            it: "- Almeno 12 caratteri\n- Un numero"
                        )
                    ),
                    icon: .question_circle,
                    buttonType: .icon
                )
            ),
            #previewVariant(
                tr(
                    "HTML, preferred side top, no close button",
                    de: "HTML, bevorzugte Seite oben, ohne Schließen-Button",
                    fr: "HTML, côté préféré en haut, sans bouton de fermeture",
                    es: "HTML, lado preferido arriba, sin botón de cierre",
                    it: "HTML, lato preferito in alto, senza pulsante di chiusura"
                ),
                PopOverData(
                    label: tr("Details", de: "Details", fr: "Détails", es: "Detalles", it: "Dettagli"),
                    content: .html(
                        tr(
                            "<p>Press <em>Esc</em> or click outside to close.</p>",
                            de: "<p>Zum Schließen <em>Esc</em> drücken oder außerhalb klicken.</p>",
                            fr: "<p>Appuyez sur <em>Échap</em> ou cliquez à l'extérieur pour fermer.</p>",
                            es: "<p>Pulsa <em>Esc</em> o haz clic fuera para cerrar.</p>",
                            it: "<p>Premi <em>Esc</em> o fai clic fuori per chiudere.</p>"
                        )
                    ),
                    size: .sm,
                    position: .top,
                    hasCloseButton: false
                )
            ),
            #previewVariant(
                tr(
                    "Disabled",
                    de: "Deaktiviert",
                    fr: "Désactivé",
                    es: "Desactivado",
                    it: "Disattivato"
                ),
                PopOverData(
                    label: tr("Dimensions", de: "Abmessungen", fr: "Dimensions", es: "Dimensiones", it: "Dimensioni"),
                    content: .markdown("-"),
                    state: .disabled
                )
            ),
        ]
    }

    func makeHtml(ctx: PopOverData) -> String {
        let html = renderFragments(PopOver(ctx).render())
        let formattedHtml = prettyHTML(html)
        let escapedHtml = escapeHTML(formattedHtml)
        return escapedHtml
    }

    @Builder<Element>
    func render() -> [Element] {

        Basic {

            Div {

                showComponentTitle("PopOver")

                for variant in variants {

                    showVariantTitle(variant.label, variant.data)

                    showComponentPreview(
                        data: variant.code,
                        html: makeHtml(ctx: variant.data)
                    ) {
                        Div { PopOver(variant.data).render() }
                            .class("flex justify-center my-12")
                    }

                }

            }
            .class("mt-4 space-y-6")

        }
        .render()

    }
}
