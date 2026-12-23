import Foundation
import SwiftData
import Testing
@testable import FranAlonso

@MainActor
@Suite("Dictation review and interruptions", .timeLimit(.minutes(1)))
struct FormDictationSessionTests {
    @Test
    func `review requires explicit choices and never saves`() async throws {
        let target = productForm()
        target.name = "Manual"
        let source = TestMicrophone()
        let model = try makeModel(target, source)
        #expect(source.active == nil)
        model.start()
        await model.perform(model.work)
        #expect(model.state == .listening)
        model.stop()
        await model.perform(model.work)
        #expect(source.active == nil)
        #expect(model.state == .review)
        #expect(!model.canApply)
        #expect(target.name == "Manual")
        model.useName = true
        #expect(model.apply())
        #expect(target.name == "Champú")
        #expect(model.proposal == nil)
        #expect(target.state == .editing)
        #expect(!model.apply())
    }

    @Test(arguments: [true, false])
    func `interruption or manual edit wins over a late result`(interrupt: Bool) async throws {
        let target = productForm()
        let source = TestMicrophone()
        let gate = AsyncStream<Void>.makeStream()
        let model = try makeModel(target, source, interpreter: TestInterpreter(gate: gate.stream))
        model.start()
        await model.perform(model.work)
        model.stop()
        let work = model.work
        let processing = Task { await model.perform(work) }
        var events = source.finished.stream.makeAsyncIterator()
        _ = await events.next()
        if interrupt {
            model.interrupt()
        } else {
            target.name = "Corrección"
        }
        gate.continuation.finish()
        await processing.value
        #expect(model.proposal == nil)
        #expect(!model.apply())
        #expect(target.name == (interrupt ? "" : "Corrección"))
        #expect(source.active == nil)
    }

    @Test
    func `permission is never requested when the model is missing`() async throws {
        let input = TestMicrophone()
        let model = try makeModel(productForm(), input, interpreter: TestInterpreter(unavailable: true))
        model.start()
        await model.perform(model.work)
        #expect(input.begins == 0)
        #expect(model.state == .failed(.model))
    }

    @Test
    func `explicit retry permission loss and timeout all preserve the draft`() async throws {
        let target = productForm()
        target.name = "Original"
        let input = TestMicrophone()
        input.hasPermission = false
        let model = try makeModel(target, input)
        model.start()
        await model.perform(model.work)
        #expect(model.state == .failed(.permission))
        input.hasPermission = true
        model.start()
        await model.perform(model.work)
        #expect(model.state == .listening)
        input.hasPermission = false
        model.tick(elapsed: 1)
        #expect(input.active == nil)
        input.hasPermission = true
        model.start()
        await model.perform(model.work)
        model.tick(elapsed: 20)
        #expect(model.state == .failed(.tooLong))
        #expect(input.active == nil)
        #expect(target.name == "Original")
    }

    @Test
    func `cancel before permission returns cannot arm an old lease`() async throws {
        let source = TestMicrophone()
        let model = try makeModel(productForm(), source)
        model.start()
        let stale = model.work
        model.interrupt()
        await model.perform(stale)
        #expect(source.active == nil)
        #expect(source.begins == 0)
        #expect(model.proposal == nil)
    }

    @Test
    func `review of adjustment requires acknowledgement of the exact selected product`() async throws {
        let container = try ModelContainer.inMemory(for: .franAlonso)
        let product = try stockTestProduct()
        try seedStockTestProduct(product, in: container)
        let target = AppDependencies.preview(modelContainer: container)
            .makeStockAdjustment(.init(id: UUID(), productID: product.id))
        await target.load()
        let model = try makeModel(target, TestMicrophone())
        model.start()
        await model.perform(model.work)
        model.stop()
        await model.perform(model.work)
        model.useMovement = true
        #expect(!model.canApply)
        model.confirmProduct = true
        #expect(model.apply())
        #expect(target.unitsText == "4")
        #expect(target.reason.isEmpty)
        #expect(target.loadedProduct == product)
        #expect(target.acceptedMovement == nil)
    }

    @Test
    func `interrupt while permission is suspended rejects its late return`() async throws {
        let input = TestMicrophone()
        let gate = AsyncStream<Void>.makeStream()
        input.permissionGate = gate.stream
        let model = try makeModel(productForm(), input)
        model.start()
        let request = model.work
        let task = Task { await model.perform(request) }
        var events = input.requested.stream.makeAsyncIterator()
        _ = await events.next()
        model.interrupt()
        gate.continuation.finish()
        await task.value
        #expect(input.active == nil)
        #expect(model.state == .failed(.interrupted))
        #expect(model.proposal == nil)
    }

    @Test
    func `permission loss clears an unaccepted review`() async throws {
        let source = TestMicrophone()
        let target = productForm()
        target.name = "Original"
        let model = try makeModel(target, source)
        model.start()
        await model.perform(model.work)
        model.stop()
        await model.perform(model.work)
        model.useName = true
        source.hasPermission = false
        model.tick(elapsed: 0)
        #expect(model.state == .failed(.permission))
        #expect(model.proposal == nil)
        #expect(!model.apply())
        #expect(target.name == "Original")
    }

    private func productForm() -> ProductFormViewModel {
        AppDependencies.preview().makeProductForm(
            .init(id: UUID(), productID: ProductID(rawValue: UUID()), mode: .create)
        )
    }

    private func makeModel(
        _ target: any FormDictationTarget,
        _ input: TestMicrophone,
        interpreter: TestInterpreter = TestInterpreter()
    ) throws -> FormDictationViewModel {
        FormDictationViewModel(
            target: target,
            context: try #require(target.dictationContext),
            capabilities: .init(input: input, interpreter: interpreter),
            locale: Locale(identifier: "es_ES")
        )
    }
}

@MainActor
private final class TestMicrophone: FormVoiceInput {
    var hasPermission = true
    var begins = 0
    var active: UUID?
    let finished = AsyncStream<Void>.makeStream()
    let requested = AsyncStream<Void>.makeStream()
    var permissionGate: AsyncStream<Void>?

    func begin(id: UUID, locale: Locale) async throws {
        begins += 1
        requested.continuation.yield(())
        if let permissionGate {
            for await _ in permissionGate {}
        }
        guard hasPermission else { throw DictationFailure.permission }
        active = id
    }

    func finish(id: UUID) async throws -> String {
        guard active == id else { throw DictationFailure.interrupted }
        active = nil
        finished.continuation.yield(())
        return "Champú"
    }

    func isRecording(id: UUID) -> Bool { active == id && hasPermission }

    func cancel(id: UUID) {
        if active == id {
            active = nil
        }
    }
}

private struct TestInterpreter: FormDictationInterpreter {
    var unavailable = false
    var gate: AsyncStream<Void>?

    func checkAvailability(locale: Locale) throws {
        if unavailable { throw DictationFailure.model }
    }

    func interpret(_ text: String, for scope: DictationScope, locale: Locale) async throws -> DictationProposal {
        if let gate {
            for await _ in gate {}
        }
        if case .stock = scope {
            let change = try StockAdjustmentQuantity(unitsText: "4", direction: .entry)
            return DictationProposal(movement: change, reason: "Recepción")
        }
        return DictationProposal(name: text)
    }
}
