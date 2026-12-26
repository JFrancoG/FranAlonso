import Foundation

extension BillingViewModel {
    var selectionInstructions: LocalizedStringResource {
        preparationOnly ? "checkout.document.instructions" : "billing.selection.instructions"
    }

    var prepareTitle: LocalizedStringResource {
        preparationOnly ? "checkout.document.save" : "billing.selection.prepare"
    }

    var preparedMessage: LocalizedStringResource {
        preparationOnly ? "checkout.document.saved" : "billing.prepared.message"
    }

    var unavailableMessage: LocalizedStringResource {
        preparationOnly ? "checkout.document.unavailable" : "billing.selection.unavailable.message"
    }

    var operationErrorMessage: LocalizedStringResource {
        if preparationOnly, request == nil, !recoveryFailed, isEditing {
            return "checkout.document.saveError"
        }
        return preparationOnly ? "checkout.document.error" : "billing.document.error.message"
    }

    var progressMessage: LocalizedStringResource {
        if closedSale != nil {
            return "billing.closure.accepted"
        }
        if case .materialization(_, .closing) = state {
            return "billing.closure.working"
        }
        if isWorking {
            return "billing.document.working"
        }
        if recoveryFailed {
            return "billing.document.recover.failed"
        }
        if requiresDocumentSelection {
            return "billing.document.recover.choose"
        }
        if showsPreparationFailure {
            return operationErrorMessage
        }
        guard let delivery else { return "billing.document.recovering" }
        if delivery.document == nil {
            return preparationOnly ? "checkout.document.pending" : "billing.document.pending.number"
        }
        if delivery.pdf == nil {
            return "billing.document.pending.pdf"
        }
        return delivery.isFinal ? "billing.document.ready" : "billing.document.pending.upload"
    }

    var generationActionTitle: LocalizedStringResource {
        failure != nil || operationFailed ? "billing.document.retry" : "billing.document.generate"
    }

    var operationAnnouncement: LocalizedStringResource {
        operationFailed && !recoveryFailed ? operationErrorMessage : progressMessage
    }
}
