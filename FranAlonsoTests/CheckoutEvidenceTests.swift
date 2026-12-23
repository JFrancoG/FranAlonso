import Foundation
import Testing
@testable import FranAlonso

@Suite("Checkout literal evidence")
struct CheckoutEvidenceTests {
    @Test
    func mixedUnitsAndSizesAreNotPrices() throws {
        let items = [
            ConceptEvidence(quantity: "Un", name: "corte"),
            ConceptEvidence(quantity: "dos", name: "champús Brisa de 250")
        ]
        let proposal = try CheckoutEvidence.sale(items, source: "Un corte y dos champús Brisa de 250.")
        #expect(proposal.concepts == [
            DictatedConcept(name: "corte", quantity: 1),
            DictatedConcept(name: "champús Brisa de 250", quantity: 2)
        ])
        #expect(proposal.price == nil)
        let english = [ConceptEvidence(quantity: "two", name: "Bright shampoo 250 ml")]
        #expect(try CheckoutEvidence.sale(english, source: "two Bright shampoo 250 ml").concepts.first?.quantity == 2)
    }

    @Test(arguments: [
        "corte y dos tintes", "corte por quince euros", "corte cobra", "corte o tinte", "corte 2,50",
        "corte precio 10", "corte, dos tintes", "corte y paga", "corte guarda", "corte envía", "corte a 30 €"
    ])
    func oneNameCannotHideActionsOrAnotherLine(_ name: String) {
        #expect(throws: DictationFailure.unclear) {
            try CheckoutEvidence.sale([ConceptEvidence(quantity: "un", name: name)], source: "un " + name)
        }
    }

    @Test(arguments: ["0", "-1", "1.5", "1,5", "100", "half", "un par", ""])
    func rejectsUnsupportedUnits(_ quantity: String) {
        #expect(throws: DictationFailure.unclear) {
            try CheckoutEvidence.sale([ConceptEvidence(quantity: quantity, name: "corte")], source: quantity + " corte")
        }
    }

    @Test
    func cannotInventOrReorderTerms() {
        let cut = ConceptEvidence(quantity: "1", name: "corte")
        for text in ["1 corte por 5", "1 Corte", "1 corte y 2 lavados", "11 corte", "1corte"] {
            #expect(throws: DictationFailure.unclear) {
                try CheckoutEvidence.sale([cut], source: text)
            }
        }
        #expect(throws: DictationFailure.unclear) {
            try CheckoutEvidence.sale(Array(repeating: cut, count: 7), source: Array(
                repeating: "1 corte",
                count: 7
            ).joined(separator: ", "))
        }
    }

    @Test
    func recipientRequiresExactLabelsAndRetainsZeros() throws {
        let source = "Estudio Ejemplo; calle de la Muestra, doce; código postal cero uno cero cero uno; "
            + "población Villa Muestra; provincia Provincia Ejemplo"
        let fields: [BillingFiscalField: String] = [
            .displayName: "Estudio Ejemplo", .streetLine: "calle de la Muestra, doce",
            .postalCode: "cero uno cero cero uno", .city: "Villa Muestra", .province: "Provincia Ejemplo"
        ]
        var expected = fields
        expected[.postalCode] = "01001"
        #expect(try CheckoutEvidence.invoice(fields, source: source).recipient == expected)
        let spoken = "D E M O guion I D"
        let nif = try CheckoutEvidence.invoice([.taxIdentifier: spoken], source: "NIF " + spoken)
        #expect(nif.recipient == [.taxIdentifier: "DEMO-ID"])
        let english = try CheckoutEvidence.invoice(
            [.taxIdentifier: "001Z", .postalCode: "zero one zero zero one"],
            source: "zip code zero one zero zero one, tax ID 001Z"
        )
        #expect(english.recipient == [.postalCode: "01001", .taxIdentifier: "001Z"])
    }

    @Test(arguments: ["0100", "010010", "010O1", "diez mil", "O uno cero cero uno", "01-001"])
    func postalCodeMustBeUnambiguous(_ text: String) {
        #expect(throws: DictationFailure.unclear) {
            try CheckoutEvidence.invoice([.postalCode: text], source: "CP " + text)
        }
    }

    @Test
    func ambiguousIdentifiersAndPartialCommandsFailClosed() throws {
        for value in ["uno o dos", "001 o 002", "uno dos o tres", "uno guion", "o dos", "uno o"] {
            #expect(throws: DictationFailure.unclear) {
                try CheckoutEvidence.invoice([.taxIdentifier: value], source: "NIF " + value)
            }
        }
        let spelling = "D E M O guion I D E N T I F I C A D O R"
        let spelled = try CheckoutEvidence.invoice([.taxIdentifier: spelling], source: "NIF " + spelling)
        #expect(spelled.recipient[.taxIdentifier] == "DEMO-IDENTIFICADOR")
        for value in ["corte a 15", "corte por veinte", "corte y medio", "corte y envíalo", "corte,50"] {
            #expect(throws: DictationFailure.unclear) {
                try CheckoutEvidence.sale([ConceptEvidence(quantity: "un", name: value)], source: "un " + value)
            }
        }
    }

    @Test(arguments: ["be o uve", "B o V", "B O V", "ce o de", "D E M O guion uno o dos"])
    func rejectsAlternativeLettersAndNumbers(_ text: String) {
        #expect(throws: DictationFailure.unclear) {
            try CheckoutEvidence.invoice([.taxIdentifier: text], source: "NIF " + text)
        }
    }

    @Test(arguments: ["D E M O guion cero dos", "D E M O dash zero two", "DEMO-02"])
    func spellingAndDigitsCanCoexistAcrossABoundary(_ text: String) throws {
        let proposal = try CheckoutEvidence.invoice([.taxIdentifier: text], source: "NIF " + text)
        #expect(proposal.recipient[.taxIdentifier] == "DEMO-02")
    }

    @Test
    func rejectsUnsupportedFieldsSmuggledIntoNames() {
        for name in ["Estudio, guardar", "Estudio, NIF DEMO-ID", "Estudio cobra", "Estudio número de factura",
                     "Estudio número 10", "Estudio teléfono 111", "Estudio envíala"] {
            #expect(throws: DictationFailure.unclear) {
                try CheckoutEvidence.invoice([.displayName: name], source: name)
            }
        }
    }

    @Test
    func rejectsCommandsOmissionsOrSwappedFields() {
        for text in ["provincia Villa", "ciudad Villa, CP 01001", "ciudad Villa y cobra", "Villa", "ciudad Villas"] {
            #expect(throws: DictationFailure.unclear) {
                try CheckoutEvidence.invoice([.city: "Villa"], source: text)
            }
        }
        #expect(throws: DictationFailure.unclear) {
            try CheckoutEvidence.invoice([.displayName: "Villa CP 01001"], source: "Villa CP 01001")
        }
    }
}
