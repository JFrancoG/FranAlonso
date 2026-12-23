import Observation
import SwiftData

/// Owns application-lifetime local and remote composition without starting sync work.
@Observable
@MainActor
final class AppRuntime {
    let dependencies: AppDependencies
    /// Shares the local ledger reader with UI composition; contextual UI acceptance is the active writer.
    let stockRepository: DefaultStockRepository
    private let modelContainer: ModelContainer
    private let persistenceActor: ClientPersistenceActor
    private let observationSignal: ClientObservationSignal
    private let clientDocumentComposition: ClientDocumentComposition
    private let billingDocumentComposition: BillingDocumentComposition
    private let productPersistenceActor: ProductPersistenceActor
    private let stockPersistenceActor: StockPersistenceActor
    private let productObservationSignal: ProductObservationSignal
    private let servicePersistenceActor: ServicePersistenceActor
    private let serviceObservationSignal: ServiceObservationSignal
    private let salePersistenceActor: SalePersistenceActor
    private let saleObservationSignal: SaleObservationSignal
    private let environment: FirestoreEnvironment
    private let makeClientRemoteDataSource: (FirestoreEnvironment) -> any ClientRemoteDataSource
    private let makeProductRemoteDataSource: (FirestoreEnvironment) -> any ProductRemoteDataSource
    private let makeServiceRemoteDataSource: (FirestoreEnvironment) -> any ServiceRemoteDataSource
    private let makeSaleRemoteDataSource: (FirestoreEnvironment) -> any SaleRemoteDataSource
    private let makeStockRemoteDataSource: (FirestoreEnvironment) -> any StockRemoteDataSource
    private let makeAuthenticationRootViewModel: @MainActor (ModelContainer) -> AuthenticationRootViewModel
    private(set) var clientSyncEngine: ClientSyncEngine?
    private(set) var productSyncEngine: ProductSyncEngine?
    private(set) var serviceSyncEngine: ServiceSyncEngine?
    private(set) var saleSyncEngine: SaleSyncEngine?
    private(set) var stockSyncEngine: StockSyncEngine?
    private(set) var authenticationRootViewModel: AuthenticationRootViewModel?

    /// Creates the shared local runtime for one explicit backend environment.
    ///
    /// Remote factories remain unused until Firebase configuration succeeds. Creating the
    /// resulting engines never starts synchronization; a later approved trigger must call them.
    init(
        modelContainer: ModelContainer,
        environment: FirestoreEnvironment,
        makeClientRemoteDataSource: @escaping (FirestoreEnvironment) -> any ClientRemoteDataSource = {
            FirestoreClientRemoteDataSource(environment: $0)
        },
        makeProductRemoteDataSource: @escaping (FirestoreEnvironment) -> any ProductRemoteDataSource = {
            FirestoreProductRemoteDataSource(environment: $0)
        },
        makeServiceRemoteDataSource: @escaping (FirestoreEnvironment) -> any ServiceRemoteDataSource = {
            FirestoreServiceRemoteDataSource(environment: $0)
        },
        makeSaleRemoteDataSource: @escaping (FirestoreEnvironment) -> any SaleRemoteDataSource = {
            FirestoreSaleRemoteDataSource(environment: $0)
        },
        makeStockRemoteDataSource: @escaping (FirestoreEnvironment) -> any StockRemoteDataSource = {
            FirestoreStockRemoteDataSource(environment: $0)
        },
        makeAuthenticationRootViewModel: @escaping @MainActor (
            ModelContainer
        ) -> AuthenticationRootViewModel = { modelContainer in
            let dataSource = FirebaseAuthenticationDataSource()
            let repository = DefaultAuthenticationRepository(dataSource: dataSource)
            let localDataSource = KeychainLocalPrincipalDataSource(modelContainer: modelContainer)
            let localAuthorizer = LocalPrincipalAuthorizer(localDataSource: localDataSource)

            return AuthenticationRootViewModel(
                signIn: SignInUseCase(repository: repository),
                observeSession: ObserveSessionUseCase(repository: repository),
                signOut: SignOutUseCase(repository: repository),
                biometricAuthenticator: .localAuthentication(),
                authorizeLocalPrincipal: AuthorizeLocalPrincipalUseCase(authorizer: localAuthorizer)
            )
        }
    ) {
        let persistenceActor = ClientPersistenceActor(modelContainer: modelContainer)
        let observationSignal = ClientObservationSignal()
        let clientDocumentComposition = ClientDocumentComposition(
            modelContainer: modelContainer,
            observationSignal: observationSignal
        )
        let productPersistenceActor = ProductPersistenceActor(modelContainer: modelContainer)
        let productObservationSignal = ProductObservationSignal()
        let stockPersistenceActor = StockPersistenceActor(modelContainer: modelContainer)
        stockRepository = DefaultStockRepository(
            persistenceActor: stockPersistenceActor,
            observationSignal: productObservationSignal
        )
        let servicePersistenceActor = ServicePersistenceActor(modelContainer: modelContainer)
        let serviceObservationSignal = ServiceObservationSignal()
        let salePersistenceActor = SalePersistenceActor(modelContainer: modelContainer)
        let saleObservationSignal = SaleObservationSignal()
        let billingDocumentComposition = BillingDocumentComposition(
            modelContainer: modelContainer,
            observationSignal: saleObservationSignal
        )

        self.modelContainer = modelContainer
        self.persistenceActor = persistenceActor
        self.observationSignal = observationSignal
        self.clientDocumentComposition = clientDocumentComposition
        self.billingDocumentComposition = billingDocumentComposition
        self.productPersistenceActor = productPersistenceActor
        self.stockPersistenceActor = stockPersistenceActor
        self.productObservationSignal = productObservationSignal
        self.servicePersistenceActor = servicePersistenceActor
        self.serviceObservationSignal = serviceObservationSignal
        self.salePersistenceActor = salePersistenceActor
        self.saleObservationSignal = saleObservationSignal
        self.environment = environment
        self.makeClientRemoteDataSource = makeClientRemoteDataSource
        self.makeProductRemoteDataSource = makeProductRemoteDataSource
        self.makeServiceRemoteDataSource = makeServiceRemoteDataSource
        self.makeSaleRemoteDataSource = makeSaleRemoteDataSource
        self.makeStockRemoteDataSource = makeStockRemoteDataSource
        self.makeAuthenticationRootViewModel = makeAuthenticationRootViewModel
        dependencies = .live(
            persistenceActor: persistenceActor,
            observationSignal: observationSignal,
            productPersistenceActor: productPersistenceActor,
            productObservationSignal: productObservationSignal,
            stockRepository: stockRepository,
            servicePersistenceActor: servicePersistenceActor,
            serviceObservationSignal: serviceObservationSignal,
            salePersistenceActor: salePersistenceActor,
            saleObservationSignal: saleObservationSignal,
            makeClientConsentServices: clientDocumentComposition.makeServices,
            billingComposition: billingDocumentComposition
        )
    }

    /// Composes the application authentication root once Firebase is ready.
    ///
    /// Construction is idempotent and is the only point that resolves the live Firebase Auth,
    /// LocalAuthentication, Keychain and local-store inspection adapters.
    ///
    /// - Parameter firebaseIsConfigured: Whether the default Firebase app is available.
    func activateAuthentication(firebaseIsConfigured: Bool) {
        guard firebaseIsConfigured, authenticationRootViewModel == nil else { return }

        authenticationRootViewModel = makeAuthenticationRootViewModel(modelContainer)
        clientDocumentComposition.authenticationRoot = authenticationRootViewModel
        billingDocumentComposition.authenticationRoot = authenticationRootViewModel
    }

    /// Composes the inactive Clients sync engine once Firebase is ready.
    ///
    /// - Parameter firebaseIsConfigured: Whether the default Firebase app is available.
    func activateClientSync(firebaseIsConfigured: Bool) {
        guard firebaseIsConfigured, clientSyncEngine == nil else { return }

        clientSyncEngine = ClientSyncEngine(
            persistenceActor: persistenceActor,
            remoteDataSource: makeClientRemoteDataSource(environment),
            observationSignal: observationSignal
        )
    }

    /// Composes the inactive Products sync engine once Firebase is ready.
    ///
    /// - Parameter firebaseIsConfigured: Whether the default Firebase app is available.
    func activateProductSync(firebaseIsConfigured: Bool) {
        guard firebaseIsConfigured, productSyncEngine == nil else { return }

        productSyncEngine = ProductSyncEngine(
            persistenceActor: productPersistenceActor,
            remoteDataSource: makeProductRemoteDataSource(environment),
            observationSignal: productObservationSignal
        )
    }

    /// Composes the inactive Services sync engine once Firebase is ready.
    ///
    /// - Parameter firebaseIsConfigured: Whether the default Firebase app is available.
    func activateServiceSync(firebaseIsConfigured: Bool) {
        guard firebaseIsConfigured, serviceSyncEngine == nil else { return }

        serviceSyncEngine = ServiceSyncEngine(
            persistenceActor: servicePersistenceActor,
            remoteDataSource: makeServiceRemoteDataSource(environment),
            observationSignal: serviceObservationSignal
        )
    }

    /// Composes the inactive Sales sync engine once Firebase is ready.
    ///
    /// - Parameter firebaseIsConfigured: Whether the default Firebase app is available.
    func activateSaleSync(firebaseIsConfigured: Bool) {
        guard firebaseIsConfigured, saleSyncEngine == nil else { return }

        saleSyncEngine = SaleSyncEngine(
            persistenceActor: salePersistenceActor,
            remoteDataSource: makeSaleRemoteDataSource(environment),
            observationSignal: saleObservationSignal
        )
    }

    /// Composes the inactive Stock engine with the repository's shared writer and Products signal.
    /// No remote request or automatic sync trigger is created by this idempotent operation.
    func activateStockSync(firebaseIsConfigured: Bool) {
        guard firebaseIsConfigured, stockSyncEngine == nil else { return }
        stockSyncEngine = StockSyncEngine(
            persistenceActor: stockPersistenceActor,
            remoteDataSource: makeStockRemoteDataSource(environment),
            observationSignal: productObservationSignal
        )
    }

}

extension LocalPrincipalAuthorizer {
    /// Shares the first-binding permission check with the durable adapter without exposing Keychain to Domain.
    init(localDataSource: KeychainLocalPrincipalDataSource) {
        self.init { session, canClaim in
            try await localDataSource.authorize(principalID: session.id, canClaim: canClaim)
        }
    }
}
