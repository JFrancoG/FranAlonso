# Plan SDD — Fran Alonso

Índice operativo para reconstruir la aplicación mediante Spec Driven Development, TDD y subfases revisables.

## Documentos obligatorios

- [AGENTS.md](../../AGENTS.md): reglas del repositorio y flujo Xcode MCP-only.
- [DEVELOPMENT_GUIDE.md](../DEVELOPMENT_GUIDE.md): protocolo obligatorio y Definition of Done de cada subfase.
- [Progress.md](../Progress.md): estado actual, evidencia, trabajo pendiente y bloqueos.
- [PULL_REQUEST_CHECKLIST.md](../PULL_REQUEST_CHECKLIST.md): checklist de entrega.
- [Índice de ADRs](../ADRs/README.md): decisiones propuestas, aceptadas y sustituidas.
- [Identidad cromática](../design/brand-palettes.md): paleta activa, alternativas y reglas de accesibilidad.
- [Navegación y Jornada](../design/navigation.md): shell simple, secciones y cierre operativo.

## Orden vigente desde el 4 de noviembre de 2026

1. **Poner inventario y facturación manual en el iPad de Fran (20.1–20.8).** Aprovechar 06–07 y 09–13; adelantar el endurecimiento y la entrega de 17–18 para el alcance real de esta versión. V1 incluye catálogo con categorías, solo PVP y formularios que Fran puede escribir o dictar y revisar (20.3a y 20.4a). Sin fichero de clientes; las recetas siguen en su agenda.
2. **Estabilizar esa versión con Fran (20.9).** Resolver lo que dificulte su trabajo diario; acordar qué merecería probar después.
3. **Preparar la demo integrada (20.10–20.12).** Última receta recuperable y clientes opcionales → informes y agenda demo → dictado y Foundation Models evaluados → recorrido completo con Fran. Conservar lo ya entregado y el camino manual.
4. **Ampliar el uso real solo según el resultado de la demo.** Completar la validación restante de 17–18 para las funciones que Fran adopte. La evaluación remota 19 queda después de la entrega integrada y del ensayo local.

La [spec de entregas 20](20_stock_first_roadmap.md) define cada paso, sus dependencias y el criterio de salida. **20 es
transversal: su primera fila se atiende ahora, no después de 19.** El [ADR 0035](../ADRs/0035-stock-and-manual-billing-first.md)
y el [ADR 0036](../ADRs/0036-reviewed-dictation-for-manual-entry.md) precisan la prioridad y el dictado acotado respecto de [0030](../ADRs/0030-reusable-demo-and-early-foundation-models.md). El trabajo
integrado hasta 13.13 y el adelanto textual de 16 se conservan. Hasta el cambio, «MVP» en la documentación histórica
designaba la app integrada 01–18; en adelante se distinguen **V1 de uso real**, **demo integrada** y **entrega ampliada**.

## Mapa de fases y subfases

Los IDs son estables para que cada issue, test y evidencia siga apuntando al mismo trabajo. En cada enlace están
las filas originales y su aceptación; la siguiente tabla asigna esas filas a la entrega correspondiente.

| Fase y subfases | Qué se hace con ellas en el nuevo orden |
|---|---|
| [00 Gobernanza](../progress/phases-00-06.md) y [01 Constitución](01_constitution.md) | Base completada; rige ambas entregas. |
| [02 Bootstrap](02_project_bootstrap.md) · 02.1–02.10 | Entregadas; mantener configuración y esquemas de build. |
| [03 Arquitectura](03_clean_architecture_observable.md) · 03.1–03.6 | Entregadas; mantener límites de las features, sin crear otra app. |
| [04 Dominio](04_domain_model.md) · 04.1–04.8 | Entregadas; producto físico, concepto cobrable, venta y documento siguen separados. |
| [05 Persistencia/sync](05_data_swiftdata_firestore_sync.md) · 05.1–05.11, incluidos checkpoints de 05.10 | Reutilizar base entregada y migraciones. Probar recuperación de V1; los motores inactivos no acreditan sincronización real. |
| [06 Sesión](06_auth_session.md) · 06.1–06.7 | Entregadas. En V1 comprobar titular y recuperación del almacén; no confundir al operador con un cliente del salón. |
| [07 Navegación/diseño](07_design_system_navigation.md) · 07.1–07.7 | Reutilizar componentes; 07.4 remitida a 12.3–12.4. Delimitar entrada y rutas de V1 en 20.2; preservar la Jornada integrada para la demo. |
| [09 Productos/stock](09_products_stock.md) · 09.1–09.7 | Entrega funcional existente, núcleo de V1. Añadir categorías y la entrada asistida de 20.3a. Validar catálogo, saldos, ajustes e idempotencia en 20.3/20.6; completar accesibilidad. |
| [10 Catálogo comercial](10_services_catalog.md) · 10.1–10.7 | Entrega funcional existente. V1 añade categorías comerciales y entrada manual o dictada en borrador; reutiliza el PVP del concepto cobrable y su vínculo al producto vendido. Sin precio de compra. |
| [11 Jornada/ventas](11_sales_engine.md) · 11.1–11.9 | Entrega funcional existente. Reutilizar venta sin ficha, pago e histórico. Ratificar descuentos provisionales si se exponen en V1. |
| [12 Venta y stock](12_stock_sale_integration.md) · 12.1–12.8 | Entrega funcional existente. V1 conserva ajustes manuales y movimientos por venta diferenciados; comprobar avisos, reintentos y compensaciones aplicables. |
| [13 Facturación](13_billing_pdf_email_counters.md) · 13.1–13.13 | Entrega funcional existente. 13.1–13.12 sustentan documento y cierre; probar servicios y canal reales; en 20.4a el destinatario puede dictarse sin acceso a la numeración. 13.13 es capacidad administrativa separada, sin acceso implícito. |
| [17 Integración](17_sync_integration_hardening.md) · 17.1–17.11 | **Dos pasadas:** 17.1–17.8 según dependencias/servicios expuestos, 17.9 con datos controlados y 17.10–17.11 sobre el recorrido V1. Después, completar todas las colecciones, cruces y recuperación del integrado. |
| [18 QA y entrega](18_qa_release.md) · 18.1–18.10 | **Dos pasadas:** pruebas, builds, migración, dispositivo/accesibilidad, privacidad y guía (18.1–18.7), candidato, distribución y feedback (18.8–18.10) para V1. Reabrir la validación por impacto al ampliar; no cerrar la fase global por el piloto. |
| [08 Clientes/consentimiento](08_clients_consent.md) · 08.1–08.8, 08.8a, 08.9 | Fuera de V1. Conservar el trabajo de 08.1–08.8 con sus pendientes y 08.8a como infraestructura sintética. Tras 20.9, retomar 08.9 completa (detalle, foto opcional y autorización) y la protección de recetas de 20.10. |
| [14 Informes](14_monthly_income_reports.md) · 14.1–14.7 | Después de V1, para la demo integrada: resúmenes y rankings sobre ventas pagadas y ajustes. |
| [15 Agenda demo](15_appointments_demo.md) · 15.1–15.8 | Después de V1, solo agenda local sintética. No sustituye ni importa la agenda del iPad. |
| [16 Asistente local](16_on_device_voice_assistant.md) · 16.1–16.10 | Conservar el adelanto escrito **parcial** de 16.1/.2/.3/.8/.9. V1 reutiliza y amplía solo lo necesario de 16.1–16.4/.8/.9 en 20.3a/20.4a. Después completar el alcance restante, incluido 16.5–16.7 y el ensayo 16.10; medir antes de la demo. |
| [19 Proveedor remoto opcional](19_remote_assistant_luna.md) · 19.1–19.7 | Solo tras 16.10, entrega integrada y nueva decisión de privacidad, coste y proveedor. No es dependencia de V1 ni de la demo local. |
| [20 Cortes de entrega](20_stock_first_roadmap.md) · 20.1–20.12 | Coordina dependencias y aceptación entre fases en el orden indicado arriba. No renumera ni cierra las anteriores. |

[ADR 0029](../ADRs/0029-progressive-accessibility-validation.md) permite deuda vinculada en demo. Para **cada
candidato de uso real** se cierra la evidencia aplicable de toda ruta alcanzable, incluidas las compartidas; la deuda
de funciones excluidas sigue abierta para su entrega posterior. Cada inicio, activación real y distribución mantiene
su puerta propia.

## Uso con Codex

Para iniciar una subfase, proporcionar o cargar:

- `AGENTS.md` y `docs/DEVELOPMENT_GUIDE.md`.
- `docs/specs/01_constitution.md`.
- La fase y fila activa.
- Los ADR aceptados aplicables.
- Los contratos, `docs/Progress.md` y el diff del que dependa.

Invocar `$ios-development-standards` para implementar. Tras validar, crear un subagente nuevo con `$franalonso-review-ios-standards` para arquitectura, datos y concurrencia. Si existe alcance SwiftUI, crear en paralelo otro con `$franalonso-review-accessibility`; si no, registrar esa puerta como `N/A`. Corregir los hallazgos válidos o registrar el aplazamiento accesible permitido por ADR 0029; repetir solo la auditoría especializada cuyo ámbito cambie. Actualizar `docs/Progress.md` con la evidencia y el siguiente paso.

## Decisiones transversales

- Deployment target, SDK y Swift se obtienen del proyecto real; ninguna beta se adopta implícitamente.
- Xcode MCP es la única vía autorizada para builds, tests, previews y diagnósticos salvo autorización explícita del usuario.
- SwiftData es la fuente de verdad local; Firestore es la remota mientras siga vigente la excepción Firebase.
- La UI observa estado local y la sincronización es bidireccional, offline-first e idempotente.
- Cada pantalla conserva un `ViewModel` `@Observable @MainActor`. Un `Store` se extrae solo por complejidad o responsabilidad cohesiva demostrable.
- Las Views son declarativas, contienen un único tipo `View` por archivo, delegan acciones al ViewModel, usan las formas trailing closure de SwiftUI, limitan `@ViewBuilder` a composición real y escalan dimensiones custom no textuales con `@ScaledMetric` cuando deben seguir Dynamic Type.
- Las mutaciones del contexto principal siguen `View → ViewModel → closure @MainActor → adaptador Data`: la View solo pasa `ModelContext`, App compone la closure, Domain no conoce SwiftData y Data conserva CRUD/mapping/local-first sin importar Presentation.
- Cada `View` tiene un `#Preview` con el trait compartido `PreviewModifier`, `ModelContainer` de test y datos navegables; las pantallas afectadas se inspeccionan mediante Xcode MCP en `Large`, `XXX Large` y `AX 5` cuando estén soportados, también para demo. ADR 0029 permite estados/apariencias representativos y aplazar la matriz exhaustiva restante hasta el cierre integral.
- Se aplica TDD con Swift Testing. No se crean XCTest, XCUITest ni tests UI nativos.
- Solo se permiten frameworks Apple, excepto los productos aprobados `FirebaseCore`, `FirebaseAuth`, `FirebaseFirestore`, `FirebaseStorage`, `FirebaseAnalyticsCore` y `FirebaseCrashlytics`; backend y telemetría conservan fronteras de sustitución independientes.
- El asistente de la entrega integrada usa APIs Apple estables y procesamiento local detrás de contratos propios. No se eleva el target, no se adoptan betas ni se activa un fallback cloud.
- GPT-5.6 Luna queda preparado como proveedor textual posterior a la entrega integrada; GPT Realtime no forma parte del plan y requeriría una decisión nueva.
- Toda decisión no trivial se documenta en `docs/ADRs/` antes de implementar.

## Reglas de producto invariantes

- Todo elemento cobrable es un `Service`; `Product` representa exclusivamente stock físico.
- Un servicio de tipo producto requiere `linkedProductID`.
- Las variantes de tamaño son productos distintos y, si se venden, servicios distintos.
- Stock insuficiente muestra advertencia y confirmación, pero no bloquea la venta.
- Ticket y factura usan secuencias remotas independientes y atómicas.
- Los documentos se generan como PDF. Para ticket y factura, V1 entrega el PDF por correo a petición (13.11), con adjunto y envío manual. No se exige email para emitir.
- La agenda del iPad sigue externa; la agenda de la app solo se ofrece como demo local posterior.
- La voz solo consulta, navega y rellena borradores. Nunca guarda ni confirma por voz; no retiene audio, transcripciones, prompts o respuestas y el flujo manual permanece completo.
