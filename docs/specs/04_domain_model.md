# Fase 04 — Modelo de dominio

## Objetivo

Definir entidades, value objects, políticas, contratos y casos de uso puros, sin SwiftUI, UIKit, SwiftData o Firebase.

## Decisiones de modelado

- IDs estables y tipados cuando eviten mezclar entidades.
- Valores que crucen aislamiento como `struct` o `enum` inmutables cuya
  conformidad `Sendable` infiera el compilador; no repetirla cuando todos sus
  valores almacenados o asociados ya permiten demostrarla.
- Los structs usan el inicializador memberwise sintetizado cuando basta y no
  conservan inicializadores que solo copian parámetros. Una factory estática
  se reserva para nombres que expresan estado de dominio, preset o composición;
  los inicializadores con validación o requeridos por `Decodable` se declaran
  en extensiones. Ninguna ruta sintetizada o validación posterior puede
  permitir saltarse invariantes de construcción.
- `Money` basado en `Decimal` y moneda explícita; no `Double` para importes.
- `Money` normaliza al construir según las unidades menores de la moneda con
  redondeo decimal `.plain` y rechaza operaciones entre monedas distintas.
- `TaxRate` y `Discount` representan porcentajes decimales en el intervalo
  cerrado `0...100`; rechazan valores fuera del rango y no numéricos.
- `Client.draft(id:displayName:)` expresa la creación inicial; `consentPendingUpload` representa el consentimiento
  aún no persistido remotamente y `active` contiene una referencia de
  documento inicial firmado no vacía, conforme a ADR 0009 y ADR 0028. Los nombres existentes se conservan;
  la autorización fotográfica posterior tiene su propio registro y no devuelve una ficha activa al estado pendiente.
- `Product` representa solo inventario físico y no contiene precio de compra,
  precio de venta ni descuento.
- `Service` contiene precio, impuesto y descuento comercial. El tipo `product`
  exige `linkedProductID`, mientras que `professional` lo prohíbe; la misma
  invariante se revalida al decodificar.
- En V1, el catálogo debe permitir clasificar por categorías y consultar o editar el precio de venta al público
  (PVP) del concepto cobrable. Para un artículo vendido, el PVP pertenece al `Service` vinculado. V1 solo registra
  PVP. Ni la ficha física ni la entrada de stock recogen coste de adquisición. Acordar con Fran la clasificación y la
  representación de la marca, definir el contrato y validar cualquier migración antes de extender el esquema.
- Las cantidades validan sus rangos en la construcción cuando se introduzcan.
- `SaleLine` conserva snapshots de descripción, precio, descuento, impuesto y vínculo de producto para que cambios posteriores del catálogo no alteren ventas históricas.
- `SaleLineStatus` representa `upcoming`, `inProgress` y `completed`; `SaleStatus` expresa `draft`, `inProgress`, `awaitingPayment`, `awaitingDocument`, `closed` y `voided`.
- `PaymentID` y `SaleReversalID` mantienen idempotentes el pago y la anulación
  compensatoria; repetir el mismo identificador con otro payload es conflicto.
- El pago congela el payload comercial; documento, cierre y anulación compensatoria son metadatos/transiciones posteriores que no reescriben líneas o importes.
- `Service.price` y `SaleLine.unitPrice` representan el precio final con impuesto
  incluido. `SaleCalculator` aplica primero el descuento snapshot de cada línea,
  extrae después base e impuesto y redondea subtotal, descuento, base e impuesto
  por línea mediante `Money` antes de sumar los agregados.
- El cálculo vacío exige una moneda explícita y devuelve importes cero; mezclar
  monedas produce un error de dominio. El descuento global se define en 11.7 y
  no forma parte de 04.4. Los desgloses calculados son proyecciones efímeras no
  `Codable`: se reconstruyen siempre desde los snapshots persistidos.
- `StockWarningPolicy` devuelve un `StockImpact` efímero por cada `SaleLine`
  enlazada a producto y omite las líneas profesionales. Cada impacto conserva
  la cantidad disponible antes de esa línea, el consumo y la cantidad
  proyectada; las líneas del mismo producto se acumulan en su orden de entrada.
- Una proyección exactamente a cero sigue siendo suficiente. Una proyección
  negativa activa `requiresWarning` pero se devuelve normalmente y no bloquea
  la venta. La ausencia de stock conocido para un producto enlazado, una
  identidad de línea duplicada o un desbordamiento producen errores tipados.
  Los impactos no son `Codable`: se recalculan contra el inventario vigente.
  Los movimientos idempotentes y sus compensaciones permanecen en 09 y 12.
- Desde13.1, `BillingDocumentRequest` conserva el snapshot inmutable de una venta pagada y un
  `BillingDocumentRequestID` estable. `BillingDocumentLocalState.pendingNumber/failed` conserva esa
  solicitud sin número definitivo; `BillingDocument` representa exclusivamente el registro numerado
  confirmado por la autoridad. Sustituye el modelo preparatorio04.6 sin persistencia Billing publicada.
- `BillingDocumentNumber` exige un entero positivo y queda ligado a una
  `BillingDocumentSeries`. Ticket y factura tienen series independientes aunque
  compartan el mismo valor numérico. Domain no expone incremento, reserva ni
  conocimiento de Firestore; la transacción remota idempotente permanece en 13.
- `Appointment.scheduled` exige que el final sea posterior al inicio, un
  `ClientID` y al menos un `ServiceID`; las referencias de servicio conservan su
  orden y no admiten duplicados mientras no exista un modelo explícito de cantidad.
  La cancelación es una transición terminal que conserva referencias y horario.
- `Appointment` pertenece a la demo local y no decide todavía solapes, actividad
  actual de cliente/servicios, agrupación diaria, zona horaria o persistencia.
  Esas reglas requieren contexto externo y permanecen en 15.1–15.3 y 15.6; no
  se introduce sincronización remota, recurrencia, notificación, recurso o pago.
- `ClientRepository`, `ProductRepository`, `ServiceRepository` y
  `SaleRepository` exponen únicamente las capacidades compartidas que la fase 05
  necesita para sus cuatro colecciones sincronizadas: observar snapshots
  materializados localmente y guardar un snapshot por la frontera local-first.
  Completar un guardado confirma aceptación local, no convergencia remota.
- Cada capacidad se presenta mediante un UseCase feature-owned. No existe un
  repositorio CRUD genérico ni se anticipan búsquedas, tombstones, filtros,
  conflictos o sync. Los contratos de Billing y Appointment permanecen en 13.2
  y 15.2 porque tienen autoridades y alcance de persistencia diferentes.
- Estados finitos mediante enums con associated values, no combinaciones de booleanos.
- Errores de dominio tipados; Presentation es quien los convierte en texto localizado.

## Subfases

| ID | Tarea | Test primero | Validación |
|---|---|---|---|
| 04.1 | Crear `Money`, `TaxRate`, `Discount` e IDs. | Rangos, redondeo y monedas incompatibles. | Sin `Double` ni estado inválido. |
| 04.2 | Crear `Client`, `BillingAddress`, `Product` y `Service`. | `Product` sin precio; servicio producto exige `linkedProductID`. | Invariantes compilables y Sendable. |
| 04.3 | Crear `Sale`, `SaleLine`, `SaleLineStatus`, `SaleStatus`, `PaymentMethod` y los IDs operativos de pago/anulación. | Estados de servicio, pago pendiente, documento pendiente, cierre, anulación, idempotencia y transiciones inválidas. | Jornada y cierre expresados sin booleanos combinados; payload pagado inmutable y snapshots históricos completos. |
| 04.4 | Crear `SaleCalculator`. | Subtotal, descuentos, base, IVA y total con redondeo. | Política determinista. |
| 04.5 | Crear `StockWarningPolicy` y `StockImpact`. | Stock suficiente, cero, negativo y múltiples líneas. | Avisa sin bloquear. |
| 04.6 | Crear `BillingDocument` y conceptos de secuencia. | Ticket/factura, estados pendientes y series independientes. | Toda operación cerrada tiene documento; sin detalle Firestore en Domain. |
| 04.7 | Crear `Appointment` y reglas mínimas. | Inicio/fin, cancelación y referencias. | Alcance demo explícito. |
| 04.8 | Definir contratos Repository y UseCases necesarios por feature. | Dobles de test por capacidad. | Protocolos pequeños, propiedad de Domain. |

Los `SaveFeatureUseCase` de Domain permanecen libres de `ModelContext`. Tras ADR 0011, una acción de UI que deba escribir específicamente en el contexto principal usa la closure `@MainActor` compuesta en App sobre un adaptador Data; no añade SwiftData al UseCase, no ignora el contexto entregado y no ejecuta también el Save UseCase de forma que duplique la persistencia. Los Save UseCases context-free siguen disponibles para callers que no dependen del entorno SwiftUI.

## Resultado de fase

Dominio puro, expresivo, `Sendable` y cubierto con Swift Testing, sin tipos de infraestructura.

## Cierre obligatorio de cada subfase

Ejecutar las puertas especializadas de [DEVELOPMENT_GUIDE.md](../DEVELOPMENT_GUIDE.md).
