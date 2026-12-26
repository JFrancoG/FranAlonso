import Foundation

/// Consumes literal model spans exactly once. Missing words or unsupported boundaries reject the whole take.
struct CheckoutEvidence {
    private var rest: String

    static func checkPhrase(_ phrase: String) throws {
        let blocked: Set<Substring> = [
            "precio", "price", "pvp", "euro", "euros", "eur", "usd", "dollars", "discount", "total",
            "or", "quizás", "maybe", "no", "perdón", "mejor", "sorry", "instead", "ticket", "recibo",
            "envíalo", "envíala", "enviar", "enviala", "envialo", "cóbralo", "cóbrala", "suma", "añade",
            "guárdalo", "guárdala", "teléfono", "telefono", "phone", "mail", "email", "correo",
            "serie", "series", "pago", "payment", "tarjeta", "efectivo", "cash", "card"
        ]
        let words = phrase.lowercased().split { !$0.isLetter }
        guard !phrase.contains(where: { "€$£@%+/\n".contains($0) }),
              blocked.isDisjoint(with: words) else { throw DictationFailure.unclear }
    }

    /// Requires explicit units and separators. A size stays in the editable query.
    static func sale(_ items: [ConceptEvidence], source: String) throws -> DictationProposal {
        var input = try CheckoutEvidence(source)
        guard (1...6).contains(items.count) else { throw DictationFailure.unclear }
        var concepts: [DictatedConcept] = []
        for item in items {
            if !concepts.isEmpty {
                guard input.consumeLabel(["y", "and"], punctuation: true) else { throw DictationFailure.unclear }
            }
            guard let count = DictationEvidence.number(item.quantity.lowercased()), (1...99).contains(count),
                  input.rest.hasPrefix(item.quantity + " ") else { throw DictationFailure.unclear }
            input.rest.removeFirst(item.quantity.count + 1)
            let name = item.name
            let words = name.lowercased().split(whereSeparator: \.isWhitespace)
            guard name.contains(where: \.isLetter),
                  name.allSatisfy({ $0.isLetter || $0.isNumber || " -&".contains($0) }),
                  Set<Substring>(["o", "coma", "point", "medio", "media", "half"]).isDisjoint(with: words),
                  let first = words.first, first.first?.isLetter == true,
                  DictationEvidence.number(String(first)) == nil else { throw DictationFailure.unclear }
            for index in words.indices where ["y", "and", "a", "por", "for", "at"].contains(words[index]) {
                let next = words.index(after: index)
                guard next < words.endIndex, DictationEvidence.number(String(words[next])) == nil else {
                    throw DictationFailure.unclear
                }
            }
            try input.consume(name)
            concepts.append(DictatedConcept(name: name, quantity: count))
        }
        guard input.rest.isEmpty else { throw DictationFailure.unclear }
        return DictationProposal(concepts: concepts)
    }

    /// Explicit labels bind each literal to its field. Only a leading name may omit its label.
    static func invoice(_ fields: [BillingFiscalField: String], source: String) throws -> DictationProposal {
        var input = try CheckoutEvidence(source)
        var reviewed: [BillingFiscalField: String] = [:]
        for _ in fields.indices {
            let field = try input.nextField(first: reviewed.isEmpty)
            guard reviewed[field] == nil, let value = fields[field] else { throw DictationFailure.unclear }
            try input.consume(value)
            reviewed[field] = try normalize(value, for: field)
            if reviewed.count < fields.count { input.skipSeparator() }
        }
        guard input.rest.isEmpty, !reviewed.isEmpty else { throw DictationFailure.unclear }
        return DictationProposal(recipient: reviewed)
    }
}

private extension CheckoutEvidence {
    init(_ source: String) throws {
        rest = try DictationEvidence.checked(source)
        try Self.checkPhrase(rest)
    }

    mutating func consume(_ literal: String) throws {
        guard !literal.isEmpty, literal == literal.trimmingCharacters(in: .whitespaces),
              rest.hasPrefix(literal) else { throw DictationFailure.unclear }
        rest.removeFirst(literal.count)
        guard rest.isEmpty || rest.first.map({ " ,;".contains($0) }) == true else { throw DictationFailure.unclear }
    }

    mutating func skipSeparator() {
        rest = rest.trimmingCharacters(in: .whitespaces)
        if rest.first == "," || rest.first == ";" {
            rest.removeFirst()
            rest = rest.trimmingCharacters(in: .whitespaces)
        }
    }

    mutating func consumeLabel(_ labels: [String], punctuation: Bool = false) -> Bool {
        let separated = punctuation && (rest.first == "," || rest.first == ";")
        if punctuation { skipSeparator() }
        for label in labels where rest.lowercased().hasPrefix(label + " ") ||
            rest.lowercased().hasPrefix(label + ": ") {
            rest.removeFirst(label.count)
            if rest.first == ":" { rest.removeFirst() }
            rest = rest.trimmingCharacters(in: .whitespaces)
            return true
        }
        return separated
    }

    mutating func nextField(first: Bool) throws -> BillingFiscalField {
        if consumeLabel(["nombre", "name", "razón social", "company"]) { return .displayName }
        if consumeLabel(["nif", "cif", "dni", "tax id", "identificador"]) { return .taxIdentifier }
        if consumeLabel(["dirección", "direccion", "address"]) { return .streetLine }
        if ["calle ", "avenida ", "plaza ", "paseo "].contains(where: rest.lowercased().hasPrefix) {
            return .streetLine
        }
        if consumeLabel(["código postal", "codigo postal", "cp", "postal code", "zip code"]) { return .postalCode }
        if consumeLabel(["población", "poblacion", "ciudad", "city", "town"]) { return .city }
        if consumeLabel(["provincia", "province"]) { return .province }
        guard first else { throw DictationFailure.unclear }
        return .displayName
    }

    static func normalize(_ value: String, for field: BillingFiscalField) throws -> String {
        if field == .postalCode || field == .taxIdentifier {
            return try code(value, postal: field == .postalCode)
        }
        let labels: Set<Substring> = [
            "nombre", "name", "razón", "company", "nif", "cif", "dni", "tax", "identificador", "dirección",
            "direccion", "address", "calle", "avenida", "plaza", "paseo", "código", "codigo", "cp", "postal",
            "zip", "población", "poblacion", "ciudad", "city", "town", "provincia", "province", "o"
        ]
        var words = value.lowercased().split { !$0.isLetter }
        if let first = words.first,
           (field == .streetLine && ["calle", "avenida", "plaza", "paseo"].contains(first)) ||
           (field == .province && ["provincia", "province"].contains(first)) {
            words.removeFirst()
        }
        guard field == .streetLine || Set<Substring>(["número", "numero", "number"]).isDisjoint(with: words),
              !words.isEmpty, !value.contains(";"), labels.isDisjoint(with: words),
              field == .streetLine || !value.contains(",") else { throw DictationFailure.unclear }
        return value
    }

    static func code(_ value: String, postal: Bool) throws -> String {
        let letters = [
            "be": "B", "ce": "C", "de": "D", "efe": "F", "ge": "G", "hache": "H", "jota": "J",
            "ka": "K", "ele": "L", "eme": "M", "ene": "N", "pe": "P", "cu": "Q", "erre": "R",
            "ese": "S", "te": "T", "uve": "V", "equis": "X", "ye": "Y", "zeta": "Z", "guion": "-", "dash": "-"
        ]
        let tokens = value.split(separator: " ")
        // An isolated O is only evidence inside a spelled block, never between two alternatives.
        let blocks = tokens.split { $0 == "-" || letters[$0.lowercased()] == "-" }
        for block in blocks where block.contains(where: { $0.lowercased() == "o" }) {
            guard !postal, block.count >= 4, block.allSatisfy({ token in
                token.count == 1 && token.first?.isLetter == true
            }) else { throw DictationFailure.unclear }
        }
        var result = ""
        for token in tokens {
            let word = token.lowercased()
            if token.utf8.allSatisfy({ (48...57).contains($0) }) {
                result += token
            } else if let digit = DictationEvidence.number(word), digit < 10, !["un", "una"].contains(word) {
                result += String(digit)
            } else if !postal, let letter = letters[word] {
                result += letter
            } else if !postal, token.allSatisfy({ $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "-") }),
                      token.count == 1 || (tokens.count == 1 && (token.contains(where: \.isNumber) ||
                          token.contains("-"))) {
                result += token.uppercased()
            } else {
                throw DictationFailure.unclear
            }
        }
        guard postal ? result.count == 5 : (2...32).contains(result.count),
              !result.hasPrefix("-"), !result.hasSuffix("-"), !result.contains("--") else {
            throw DictationFailure.unclear
        }
        return result
    }
}
