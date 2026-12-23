import SwiftData
import SwiftUI

/// A synthetic, permission-free recording and extraction path for the interactive form previews.
struct FormDictationPreview: PreviewModifier {
    static func makeSharedContext() throws -> AppPreviewModifier.Context {
        let context = try AppPreviewModifier.makeSharedContext()
        let dependencies = AppDependencies.preview(modelContainer: context.modelContainer, formDictation: samples)
        return .init(modelContainer: context.modelContainer, dependencies: dependencies)
    }

    func body(content: Content, context: AppPreviewModifier.Context) -> some View {
        content
            .modelContainer(context.modelContainer)
            .environment(\.appDependencies, context.dependencies)
    }

    @MainActor
    static func salePicker(repository: InMemoryServiceRepository? = nil) -> SaleServicePickerViewModel {
        let services = repository ?? InMemoryServiceRepository(services: ServicePreviewFixtures.standard.services)
        return SaleServicePickerViewModel(
            picker: ServicePickerViewModel(observeServices: ObserveServicesUseCase(repository: services)),
            canAdd: { true },
            canReview: { true },
            addLines: { _ in throw SaleServiceSelectionError.unavailable }
        )
    }

    @MainActor
    static func emptyCatalogue() async -> SaleServicePickerViewModel {
        let cut = ServicePreviewFixtures.standard.professionalService
        let repository = InMemoryServiceRepository(services: [cut])
        let model = salePicker(repository: repository)
        await model.loadCatalogue()
        if let context = model.dictationContext {
            let item = DictatedConcept(name: "corte", quantity: 1)
            _ = model.applyDictation(DictationProposal(concepts: [item]), to: context)
            try? await repository.deactivateService(cut.id)
            await model.loadCatalogue()
        }
        return model
    }

    @MainActor
    static var samples: FormDictationCapabilities {
        FormDictationCapabilities(input: SampleInput(), interpreter: SampleInterpreter())
    }

    @MainActor
    static func model(_ scope: DictationScope, denied: Bool = false) -> FormDictationViewModel {
        let id = UUID(uuid: (20, 3, 1, 0, 0, 0, 64, 0, 128, 0, 0, 0, 0, 0, 0, 1))
        let context = DictationContext(scope: scope, session: id, revision: id)
        return FormDictationViewModel(
            target: SampleTarget(context),
            context: context,
            capabilities: .init(input: SampleInput(denied: denied), interpreter: SampleInterpreter()),
            locale: Locale(identifier: "es_ES")
        )
    }

    @MainActor
    private final class SampleTarget: FormDictationTarget {
        let dictationContext: DictationContext?

        init(_ context: DictationContext) {
            dictationContext = context
        }

        func applyDictation(_ proposal: DictationProposal, to context: DictationContext) -> Bool { false }
    }

    @MainActor
    private final class SampleInput: FormVoiceInput {
        let hasPermission: Bool
        private var active: UUID?

        init(denied: Bool = false) {
            hasPermission = !denied
        }

        func begin(id: UUID, locale: Locale) async throws {
            guard hasPermission else { throw DictationFailure.permission }
            active = id
        }

        func finish(id: UUID) async throws -> String {
            active = nil
            return "Ejemplo"
        }

        func isRecording(id: UUID) -> Bool { id == active }

        func cancel(id: UUID) {
            active = nil
        }
    }

    private struct SampleInterpreter: FormDictationInterpreter {
        func checkAvailability(locale: Locale) throws {}

        func interpret(_ text: String, for scope: DictationScope, locale: Locale) async throws -> DictationProposal {
            switch scope {
            case .sale:
                return DictationProposal(concepts: [
                    DictatedConcept(name: "corte", quantity: 1),
                    DictatedConcept(name: "champús Brisa de 250", quantity: 2)
                ])
            case .invoice:
                return DictationProposal(recipient: [
                    .displayName: "Estudio Ejemplo", .taxIdentifier: "DEMO-ID", .streetLine: "Calle de la Muestra, 12",
                    .postalCode: "01001", .city: "Villa Muestra", .province: "Provincia Ejemplo"
                ])
            case .product:
                return DictationProposal(name: "Champú Brisa 250 ml")
            case .service:
                return try DictationProposal(name: "Corte", category: "Corte y acabado", price: Money(
                    amount: 24.2,
                    currency: .eur
                ))
            case .stock:
                let change = try StockAdjustmentQuantity(unitsText: "4", direction: .entry)
                return DictationProposal(movement: change, reason: "Recepción")
            }
        }
    }
}
