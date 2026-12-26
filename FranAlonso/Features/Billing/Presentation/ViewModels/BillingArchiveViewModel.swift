import Foundation
import Observation
import UIKit

/// Coordinates one read-only presentation of an original document and optional manual Mail composition.
@Observable @MainActor
final class BillingArchiveViewModel: Identifiable {
    typealias Composer = @MainActor (UIViewController) -> any BillingEmailComposing

    enum Feedback: Equatable {
        case missing, failed, revoked, invalidRecipient, mailUnavailable, result(EmailCompositionResult)
    }

    let id = UUID()
    let isDemonstration: Bool
    private let sale: Sale
    private let read: ReadSaleDocumentUseCase
    private let prepare: PrepareBillingEmailDraftUseCase?
    private let composer: Composer?
    private(set) var delivery: BillingDocumentDelivery?
    private(set) var feedback: Feedback?
    private(set) var operationID: UUID? = UUID()
    private(set) var recipient: String?
    private(set) var isClosed = false
    @ObservationIgnored private var activeID: UUID?

    init(
        sale: Sale,
        read: ReadSaleDocumentUseCase,
        isDemonstration: Bool = false,
        prepare: PrepareBillingEmailDraftUseCase? = nil,
        composer: Composer? = nil
    ) {
        self.sale = sale
        self.read = read
        self.isDemonstration = isDemonstration
        self.prepare = prepare
        self.composer = composer
    }

    var heading: LocalizedStringResource? {
        guard let document = delivery?.document else { return nil }
        let number = String(document.number.value)
        return document.kind == .invoice ? .archiveInvoice(number) : .archiveTicket(number)
    }

    /// Match the PDF's proleptic Gregorian day in GMT, including dates before the Gregorian cutover.
    static func issueDate(_ instant: Date, locale: Locale) -> String {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.timeZone = .gmt
        formatter.gregorianStartDate = Date(timeIntervalSince1970: -62_135_596_800)
        formatter.dateStyle = .long
        return formatter.string(from: instant)
    }

    var status: LocalizedStringResource {
        if isDemonstration { return .archiveDemo }
        return delivery?.isFinal == true ? .archiveUploaded : .archivePending
    }

    var isVoided: Bool { sale.status.isHistoricallyVoided }
    var isBusy: Bool { operationID != nil }
    var canOfferEmail: Bool {
        !isClosed && !isVoided && !isDemonstration && delivery?.isFinal == true && prepare != nil && composer != nil
    }

    func retryRead() {
        guard !isClosed, !isBusy, feedback != .revoked else { return }
        recipient = nil
        feedback = nil
        delivery = nil
        operationID = UUID()
    }

    func beginEmail() {
        guard canOfferEmail, !isBusy, recipient == nil else { return }
        feedback = nil
        recipient = ""
    }

    func editRecipient(_ value: String) {
        guard recipient != nil, !isBusy else { return }
        recipient = value
        feedback = nil
    }

    func cancelEmail() {
        guard !isBusy else { return }
        recipient = nil
        feedback = nil
    }

    func requestMail() {
        guard canOfferEmail, recipient != nil, !isBusy else { return }
        feedback = nil
        operationID = UUID()
    }

    /// A caller-owned task may claim its current intent only once. Closing invalidates late publications.
    func perform(_ token: UUID?, presenter: UIViewController? = nil) async {
        guard let token, operationID == token, activeID == nil, !isClosed else { return }
        activeID = token
        defer {
            activeID = nil
            if operationID == token { operationID = nil }
        }
        do {
            try check(token)
            if let recipient, let delivery, let prepare, let composer, canOfferEmail {
                let draft = try await prepare(requestID: delivery.id, recipient: recipient)
                try check(token)
                guard draft.document == delivery.document, draft.pdf == delivery.pdf,
                      draft.receipt == delivery.receipt, draft.principalID == delivery.principalID else {
                    throw BillingEmailError.invalidDraft
                }
                guard let presenter else { throw BillingEmailError.unavailable }
                let result = try await composer(presenter).compose(draft)
                try check(token)
                try await read.access.validate()
                try check(token)
                feedback = .result(result)
                if result == .queued || result == .saved { self.recipient = nil }
            } else {
                let original = try await read(sale)
                try check(token)
                delivery = original
            }
        } catch {
            guard operationID == token else { return }
            if Task.isCancelled || error is CancellationError {
                close()
                return
            }
            switch error {
            case BillingEmailError.invalidRecipient:
                feedback = .invalidRecipient
            case BillingEmailError.unavailable, BillingEmailError.busy:
                feedback = .mailUnavailable
            case BillingAssetError.unauthorized, BillingDocumentPersistenceError.unauthorized,
                 BillingEmailError.unauthorized:
                clear(.revoked)
            case BillingDocumentPersistenceError.notFound, BillingEmailError.documentNotFound:
                clear(.missing)
            default:
                clear(.failed)
            }
        }
    }

    /// Discards private presentation state, without changing the sale, its PDF or Mail's outbox.
    func close() {
        isClosed = true
        operationID = nil
        clear(nil)
    }

    private func clear(_ reason: Feedback?) {
        delivery = nil
        recipient = nil
        feedback = reason
    }

    private func check(_ token: UUID) throws {
        try Task.checkCancellation()
        guard operationID == token, !isClosed else { throw CancellationError() }
    }
}

extension BillingArchiveViewModel.Feedback {
    var message: LocalizedStringResource {
        switch self {
        case .missing: .archiveAbsent
        case .failed: .archiveFailed
        case .revoked: .archiveDenied
        case .invalidRecipient: .archiveInvalid
        case .mailUnavailable: .archiveUnavailable
        case .result(.cancelled): .archiveCancelled
        case .result(.failed): .archiveMailFailure
        case .result(.queued): .archiveQueued
        case .result(.saved): .archiveSaved
        }
    }
}
