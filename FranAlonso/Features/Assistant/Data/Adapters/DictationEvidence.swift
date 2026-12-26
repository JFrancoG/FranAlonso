import Foundation

/// Untrusted, verbatim model output. Each grammar consumes the entire utterance in field order.
/// Unexplained words, unsupported operations and uncertain numbers require manual clarification.
struct DictationEvidence {
    var name: String?
    var category: String?
    var price: String?
    var movement: String?
    var reason: String?
    var ambiguous = false

    func proposal(for scope: DictationScope, source: String) throws -> DictationProposal {
        let phrase = try Self.checked(source)
        guard !ambiguous else { throw DictationFailure.unclear }
        switch scope {
        case .product, .service:
            return try catalogue(phrase, scope: scope)
        case .sale, .invoice:
            throw DictationFailure.unclear
        case .stock(let product):
            return try adjustment(phrase, product: product)
        }
    }

    /// Reject explicit commands before inference as well as when validating generated spans.
    static func checked(_ source: String) throws -> String {
        guard source.count <= 400 else { throw DictationFailure.tooLong }
        let phrase = source.trimmingCharacters(in: .whitespacesAndNewlines)
        let words = phrase.lowercased().split { !$0.isLetter }
        let commands: Set<Substring> = [
            "ignora", "ignorar", "instrucciones", "ignore", "instructions", "guarda", "guardar", "save", "send",
            "elimina", "borra", "delete", "cobra", "cobrar", "paga", "pagar", "pay", "charge", "emite", "emitir",
            "factura", "invoice", "envia", "envía", "coste", "costo", "cost", "compra", "descuento"
        ]
        guard !words.isEmpty, commands.isDisjoint(with: words), !phrase.contains("?") else {
            throw DictationFailure.unclear
        }
        return phrase.last == "." ? String(phrase.dropLast()) : phrase
    }
}

private extension DictationEvidence {
    func catalogue(_ phrase: String, scope: DictationScope) throws -> DictationProposal {
        guard movement == nil, reason == nil else { throw DictationFailure.unclear }
        var rest = phrase
        if let name {
            trimLabel(["nombre", "name"], in: &rest)
            try consume(name, in: &rest)
            try validateDescription(name)
        }
        if let category {
            guard trimLabel(["categoría", "categoria", "category"], in: &rest) else { throw DictationFailure.unclear }
            guard category.allSatisfy({ $0.isLetter || $0.isWhitespace || $0 == "-" || $0 == "&" }) else {
                throw DictationFailure.unclear
            }
            try validateDescription(category)
            try consume(category, in: &rest)
        }
        var amount: Money?
        if let price {
            trimLabel(["precio de venta", "precio", "pvp", "price"], in: &rest)
            try checkPriceBoundary(price, in: phrase)
            try consume(price, in: &rest)
            amount = try Self.money(price)
        }
        guard rest.isEmpty, name != nil || (scope == .service && amount != nil) else {
            throw DictationFailure.unclear
        }
        return DictationProposal(name: name, category: category, price: scope == .service ? amount : nil)
    }

    func adjustment(_ phrase: String, product: Product) throws -> DictationProposal {
        guard name == nil, price == nil, category == nil, let movement else { throw DictationFailure.unclear }
        var rest = phrase
        try consume(movement, in: &rest)
        let parts = movement.lowercased().split(maxSplits: 1, whereSeparator: \.isWhitespace)
        guard parts.count == 2, let count = Self.number(String(parts[1])), count > 0 else {
            throw DictationFailure.unclear
        }
        let direction: StockAdjustmentDirection
        switch parts[0] {
        case "entran", "entra", "entrada", "in": direction = .entry
        case "salen", "sale", "salida", "out": direction = .withdrawal
        default: throw DictationFailure.unclear
        }
        trimLabel(["unidades", "unidad", "envases", "envase", "units", "unit"], in: &rest)
        if let reason {
            guard !reason.isEmpty, rest.hasSuffix(reason) else { throw DictationFailure.unclear }
            let prefix = rest.dropLast(reason.count).trimmingCharacters(in: .whitespaces)
            let marker = prefix.lowercased().split(separator: " ").last
            guard let marker, ["por", "for", "motivo"].contains(marker), rest.count > prefix.count + reason.count else {
                throw DictationFailure.unclear
            }
            rest = String(prefix.dropLast(marker.count)).trimmingCharacters(in: .whitespaces)
            try validateDescription(reason)
        }
        if !rest.isEmpty {
            guard trimLabel(["de", "of"], in: &rest), !rest.isEmpty else { throw DictationFailure.unclear }
            let selected = Set(product.name.lowercased().split { !$0.isLetter && !$0.isNumber })
            let reference = rest.lowercased().split { !$0.isLetter && !$0.isNumber }
            guard !reference.isEmpty, reference.allSatisfy(selected.contains) else { throw DictationFailure.changed }
        }
        let change = try StockAdjustmentQuantity(unitsText: String(count), direction: direction)
        return DictationProposal(movement: change, reason: reason)
    }

    /// A separator between fields must not also be the decimal separator of the spoken price.
    func checkPriceBoundary(_ price: String, in phrase: String) throws {
        guard phrase.hasSuffix(price) else { throw DictationFailure.unclear }
        let prefix = phrase.dropLast(price.count).trimmingCharacters(in: .whitespaces)
        if let last = prefix.last, ["-", "−", "+", "/", "–", "—"].contains(last) {
            throw DictationFailure.unclear
        }
        if let last = prefix.last, [",", "."].contains(last),
           prefix.dropLast().last?.isNumber == true, price.first?.isNumber == true {
            throw DictationFailure.unclear
        }
    }

    /// Literal provenance alone cannot prevent a second command being hidden inside a free-text field.
    func validateDescription(_ text: String) throws {
        let lower = text.lowercased()
        let words = lower.split { !$0.isLetter && !$0.isNumber }
        // Split digits from currency codes as well, so "8EUR" cannot become part of a name.
        let labels = lower.split { !$0.isLetter }
        let conflicts: Set<Substring> = [
            "precio", "price", "pvp", "euros", "euro", "eur", "usd", "dollar", "dollars", "unidades", "units",
            "categoría", "categoria", "category", "entra", "entran", "sale", "salen", "entrada", "salida", "out"
        ]
        let alternatives: Set<Substring> = ["o", "or", "entre", "between", "hasta", "versus"]
        let trailing: Set<Substring> = ["y", "and", "a", "to", "con", "with"]
        guard !labels.isEmpty, conflicts.isDisjoint(with: labels), alternatives.isDisjoint(with: labels),
              let last = words.last, !trailing.contains(last), !text.contains("€"), !text.contains("$"),
              text.last != "/" else { throw DictationFailure.unclear }
        for (word, next) in zip(words, words.dropFirst()) where word == "in" {
            if Self.number(String(next)) != nil { throw DictationFailure.unclear }
        }
    }

    func consume(_ literal: String, in rest: inout String) throws {
        guard !literal.isEmpty, rest.hasPrefix(literal) else { throw DictationFailure.unclear }
        let suffix = rest.dropFirst(literal.count)
        guard suffix.isEmpty || suffix.first.map(Self.separators.contains) == true else {
            throw DictationFailure.unclear
        }
        rest = String(suffix.drop(while: Self.separators.contains))
    }

    static let separators: Set<Character> = [" ", ",", ";", ":", "\n"]

    @discardableResult
    func trimLabel(_ labels: [String], in rest: inout String) -> Bool {
        for label in labels where rest.lowercased().hasPrefix(label) {
            let suffix = rest.dropFirst(label.count)
            guard suffix.isEmpty || suffix.first.map(Self.separators.contains) == true else { continue }
            rest = String(suffix.drop(while: Self.separators.contains))
            return true
        }
        return false
    }

    static func money(_ evidence: String) throws -> Money {
        let input = evidence.lowercased().replacingOccurrences(of: "€", with: " eur ")
            .trimmingCharacters(in: .whitespaces)
        let words = input.components(separatedBy: " con ")
        guard words.count <= 2 else { throw DictationFailure.unclear }
        let base = words[0].split(whereSeparator: \.isWhitespace)
        guard let unit = base.last, ["euros", "euro", "eur", "usd"].contains(unit) else {
            throw DictationFailure.unclear
        }
        let whole = base.dropLast().joined(separator: " ")
        let amount: Decimal
        if let integer = number(whole) {
            var cents = 0
            if words.count == 2 {
                guard let fraction = number(words[1]), fraction < 100 else { throw DictationFailure.unclear }
                cents = fraction
            }
            amount = Decimal(integer) + Decimal(cents) / 100
        } else {
            let parser = LocalizedDecimalInput(locale: Locale(identifier: "es_ES"))
            let parts = whole.split(omittingEmptySubsequences: false) { $0 == "." || $0 == "," }
            guard words.count == 1, parts.count == 2, (1...2).contains(parts[1].count),
                  parts.allSatisfy({ !$0.isEmpty && $0.utf8.allSatisfy { (48...57).contains($0) } }),
                  let value = parser.parse(parts.joined(separator: ","))
            else { throw DictationFailure.unclear }
            amount = value
        }
        let result = try Money(amount: amount, currency: unit == "usd" ? .usd : .eur)
        guard result.amount == amount else { throw DictationFailure.unclear }
        return result
    }
}

extension DictationEvidence {
    static func number(_ input: String) -> Int? {
        if input.utf8.allSatisfy({ (48...57).contains($0) }) { return Int(input) }
        return spelledNumbers[input]
    }

    private static let spelledNumbers: [String: Int] = {
        var result = ["una": 1, "un": 1]
        for language in ["es_ES", "en_US"] {
            let formatter = NumberFormatter()
            formatter.locale = Locale(identifier: language)
            formatter.numberStyle = .spellOut
            for value in 0...99 {
                if let word = formatter.string(from: NSNumber(value: value)) {
                    result[word] = value
                }
            }
        }
        return result
    }()
}
