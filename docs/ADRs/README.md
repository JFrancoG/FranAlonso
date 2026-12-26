# Architecture Decision Records

Los ADR se escriben antes de implementar una decisión no trivial y no se reescriben una vez aceptados; cualquier cambio posterior crea otro ADR que lo sustituye.

## Estados

`Propuesto` → `Aceptado` → `Sustituido` o `Obsoleto`. También puede quedar `Rechazado`.

## Índice

| ADR | Decisión | Estado |
|---|---|---|
| [0001](0001-clean-architecture-observable.md) | Clean Architecture, ViewModel y Store opcional | Sustituido por 0011 |
| [0002](0002-swiftdata-local-sot-firestore-remote-sot.md) | SwiftData local y Firestore remoto | Aceptado |
| [0003](0003-swift-testing-only.md) | Swift Testing sin tests UI nativos | Aceptado |
| [0004](0004-no-jsonserialization.md) | Codable como única serialización JSON | Aceptado |
| [0005](0005-warnings-as-errors.md) | Warnings como errores | Aceptado |
| [0006](0006-sync-conflicts-tombstones.md) | Conflictos, revisiones y tombstones | Aceptado |
| [0007](0007-firebase-temporary-vapor-exit.md) | Excepción temporal Firebase y salida a Vapor | Aceptado |
| [0008](0008-atomic-billing-numbering.md) | Numeración atómica e idempotente | Aceptado |
| [0009](0009-client-consent-activation.md) | Consentimiento y activación offline-first | Sustituido parcialmente por 0028 |
| [0010](0010-on-device-assistant-provider-strategy.md) | Asistente local en el MVP y proveedor remoto pos-MVP | Aceptado; secuencia ajustada por 0030 y alcance de la primera entrega por 0035/0036 |
| [0011](0011-swiftui-boundaries-specialized-reviews.md) | Límites SwiftUI y revisiones especializadas | Aceptado |
| [0012](0012-firestore-incremental-change-feed.md) | Feed incremental ordenado para Firestore | Aceptado |
| [0013](0013-durable-sync-retry-scheduling.md) | Reintentos durables y cancelables de sincronización | Aceptado |
| [0014](0014-product-sync-feed-and-retry.md) | Feed incremental y reintentos de Product | Aceptado |
| [0015](0015-service-sync-decimal-and-shared-retry-kernel.md) | Sync de Service, decimal exacto y núcleo compartido de retry | Aceptado |
| [0016](0016-sale-sync-exact-timestamps-and-draft-discard.md) | Sync de Sale, timestamps exactos y descarte de borrador | Aceptado |
| [0017](0017-published-swiftdata-schema-migrations.md) | Historial y migraciones de todos los esquemas SwiftData publicados | Sustituido por 0018 |
| [0018](0018-swiftdata-baseline-from-phase-five-ten-c.md) | Baseline SwiftData oficial desde 05.10c | Aceptado |
| [0019](0019-mvp-email-password-authentication.md) | Email y contraseña para la autenticación del MVP | Aceptado |
| [0020](0020-local-biometric-session-unlock.md) | Desbloqueo biométrico local de una sesión existente | Aceptado |
| [0021](0021-local-store-principal-authorization.md) | Autorización de un principal para el almacén local | Aceptado |
| [0022](0022-native-ios-wcag22-accessibility.md) | Objetivo de accesibilidad nativa basado en WCAG 2.2 A/AA | Aceptado |
| [0023](0023-develop-only-non-live-auth-fixture.md) | Fixture de autenticación no-live exclusiva de Develop | Aceptado |
| [0024](0024-develop-only-clients-error-fixture.md) | Error determinista de Clientes exclusivo de Develop | Aceptado |
| [0025](0025-develop-only-auth-root-error-fixtures.md) | Errores deterministas de raíz de autenticación exclusivos de Develop | Aceptado |
| [0026](0026-iphone-portrait-only-product-exception.md) | iPhone solo portrait como excepción de producto | Aceptado |
| [0027](0027-freehand-signature-input-product-exception.md) | Firma a mano alzada; excepción limitada a la entrada por trayectoria | Aceptado |
| [0028](0028-client-signed-information-and-photo-authorization.md) | Información firmada y autorización opcional de fotografía | Aceptado |
| [0029](0029-progressive-accessibility-validation.md) | Entrega funcional y validación progresiva de accesibilidad | Aceptado; orden de ejecución sustituido parcialmente por0030 |
| [0030](0030-reusable-demo-and-early-foundation-models.md) | Demo reutilizable y adelanto textual de Foundation Models | Aceptado; orden pendiente sustituido por 0035 |
| [0031](0031-sale-decimal-coefficient-certification.md) | Certificar la precisión decimal del calculador de ventas | Aceptado para implementación local de 11.2 |
| [0032](0032-provisional-global-sale-discount.md) | Global provisional y snapshot comercial versionado | Aceptado para implementación local11.7 |
| [0033](0033-immutable-stock-movement-sync.md) | Feed inmutable de Stock y metadata durable | Aceptado para implementación12.7 |
| [0034](0034-sale-stock-compensation.md) | Anulación local y compensación Stock versionada | Aceptado para implementación12.8 |
| [0035](0035-stock-and-manual-billing-first.md) | Inventario y facturación manual sin fichas como primera entrega en iPad | Aceptado; entrada y orden del dictado precisados por 0036 |
| [0036](0036-reviewed-dictation-for-manual-entry.md) | Categorías, solo PVP y dictado opcional para rellenar formularios de V1 | Aceptado para planificación |
| [0037](0037-standalone-counter-practice.md) | Práctica de mostrador independiente desde el icono del iPad | Aceptado, excepción a 0025 y 0030 solo en esa demo |

El 4 de noviembre de 2026 el propietario confirmó el alcance de la primera versión: inventario y facturación manual
en la app. En la aclaración posterior, [0036](0036-reviewed-dictation-for-manual-entry.md) adelanta el dictado de formularios a V1; la voz general permanece para después. [0035](0035-stock-and-manual-billing-first.md) conserva la demo aislada de 0030 y el trabajo ya entregado;
pospone la ampliación de CRM, recetas y voz hasta después de poner V1 en manos de Fran.

El propietario aceptó ADR 0030 el 29 de septiembre de 2026: base de demo 08.8a, catálogo09–10, adelanto textual
acotado de16 y venta11–13; 08.9 se recupera después del feedback. Sustituye solo el orden de ejecución afectado de
ADR0010/0029 y complementa ADR0023 con un perfil sintético separado. No inicia código, Git o live ni acredita los
pendientes integrales. El índice de specs conserva el orden vigente; los registros inferiores son históricos.

El propietario aceptó ADR 0029 el 28 de septiembre de 2026 para separar entrega funcional para demo y validación
integral. ADR 0022 permanece aceptado como objetivo; únicamente su disposición de cierre queda parcialmente sustituida
por 0029. La evidencia aplazada conserva sus resultados, responsable e issue vinculada y se completa tras el feedback
de Fran, antes del primer candidato para uso real. PLU-41 sigue In Progress hasta su entrega funcional; PLU-44 recoge
la validación aplazada. No se reescribe el texto histórico de ADR 0022.

El propietario aceptó ADR 0028 el 11 de septiembre de 2026: precisa el documento inicial, conserva su firma como regla
de producto y separa la autorización posterior de foto sin desactivar la ficha. Implementación prevista en 08.5–08.9.

El propietario aceptó el ADR 0024 el 21 de agosto de 2026 como suplemento de ADR 0023: añade un fallo determinista de
Clientes subordinado a sesión restaurada y hace fail-closed cualquier intención inválida de esa fixture.

El propietario aceptó el ADR 0025 el 24 de agosto de 2026: añade dos errores deterministas de raíz, hace fail-closed
cualquier intención explícita de fixture inválida y conserva la ruta live únicamente cuando no existe intención de
fixture. Sustituye solo el comportamiento fail-open de ADR 0023 y complementa ADR 0024.

El propietario aceptó el ADR 0026 el 24 de agosto de 2026 tras dos revisiones independientes: fija iPhone portrait-only,
conserva iPad adaptativo y registra WCAG 1.3.4 como `A/No pasa — excepción de producto aceptada`. Sustituye únicamente
la decisión de orientación de ADR 0025 y excepciona de forma limitada la disposición de cierre de ADR 0022.

Los ADR 0001–0009 fueron revisados y aceptados por el propietario del producto el 14 de julio de 2026. El propietario aceptó el ADR 0010 el 23 de julio de 2026 al incorporar Foundation Models al MVP, preparar GPT-5.6 Luna para después y mantener GPT Realtime únicamente como opción. El mismo día aceptó el ADR 0011 al especializar los revisores y aprobar la frontera efímera de `ModelContext`; esta decisión sustituye el ADR 0001. El propietario aceptó los ADR 0012 y 0013 el 26 de julio de 2026 al aprobar respectivamente los alcances exactos de 05.8 y 05.9, y el ADR 0014 el 27 de julio de 2026 al autorizar el checkpoint Products de 05.10 con su motor inactivo y una puerta live separada. El 30 de julio de 2026 aceptó el ADR 0015 al aprobar el checkpoint Services con decimales canónicos, extracción del núcleo puro de retry y motor inactivo. Ese mismo día aceptó el ADR 0016 al aprobar el checkpoint Sales con fechas exactas, snapshot local, descarte exclusivo de borrador y motor inactivo; ADR 0016 sustituye únicamente la propiedad y el nombre Service-owned del decimal fijados por ADR 0015. También el 30 de julio de 2026 aceptó inicialmente el ADR 0017. Su primer gate demostró que las versiones retrospectivas no existían en disco; tras confirmar que los checkpoints internos anteriores no contenían datos que debieran conservarse, el propietario aceptó el ADR 0018, que sustituye al 0017 y declara 05.10c/`1.0.0` como primera baseline oficial. Ese mismo día aceptó el ADR 0019 al elegir email y contraseña como único acceso del MVP, con cuentas provisionadas externamente, mensajes resistentes a enumeración y cancelación limitada a las garantías reales del proveedor. La configuración live conserva una puerta operativa separada. El 1 de agosto de 2026 aceptó el ADR 0020 al aprobar el desbloqueo biométrico de una sesión local existente mediante un contexto fresco y cancelable, sin passcode, companion device ni almacenamiento de credenciales. El 2 de agosto de 2026 aceptó el ADR 0021 al confirmar que la app nueva no contiene datos SwiftData reales previos, exigir un binding Keychain fail-closed y mantener email/password como recuperación cuando la biometría no funciona. El 11 de agosto de 2026 aceptó el ADR 0022 como objetivo interno de accesibilidad nativa basado en la correspondencia aplicable de WCAG 2.2 A/AA, WCAG2ICT, convenciones Apple y comportamiento real de iOS 26, sin declarar certificación WCAG ni conformidad legal. El 21 de agosto de 2026 aceptó el ADR 0023 para disponer de una fixture determinista exclusiva de `Debug-Develop`, cortada antes de Firebase y sin estado durable ni composición remota. Cualquier cambio posterior en estas decisiones requiere un nuevo ADR que las sustituya.
