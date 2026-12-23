# Plan de entrega a Fran · 17 de diciembre de 2026

**Recomendación.** Conservar el motor de venta, stock y documentos. Concentrar el trabajo en que Fran pueda
encontrar un producto, cobrar sin ficha y volver a abrir el mismo PDF después de un fallo. El primer resultado
que conviene enseñarle es el inventario con datos ficticios. El primer uso con datos del salón requiere también
facturación y recuperación verificadas. Sigue abierta [20.1 / PLU-112](https://linear.app/plusprojects/issue/PLU-112).
Por indicación de Jesús, [20.2, 20.3, 20.3a, 20.4, 20.4a y parte de 20.5, 20.6 y 20.7](phase-20.md) avanzan en paralelo a esas respuestas. El trabajo local cubre
entrada, sesión, reintento de apertura, listado con saldo, PVP y ajuste, cobro sin ficha y consulta de documentos
ya generados. Quedan pendientes los ensayos físicos de [dictado de catálogo](20-3a-ensayo-ipad.md),
[venta y factura](20-4a-ensayo-ipad.md) y [documentos](20-5-ensayo-documentos.md).
El [inventario de QA](20-7-calidad-candidato.md) identifica la evidencia y la deuda por recorrido.
La [guía de práctica](20-7-guia-fran.md) separa cobro, solicitud y entrega del original. Pendiente probar
con Fran. No hay candidato para uso real.

Este plan desarrolla la [spec 20](../specs/20_stock_first_roadmap.md) y los ADR
[0035](../ADRs/0035-stock-and-manual-billing-first.md) y [0036](../ADRs/0036-reviewed-dictation-for-manual-entry.md).
Las casillas son resultados por demostrar. No abren subfases ni autorizan cambios de código o de servicios.

## Qué tenemos y dónde se interrumpe el recorrido

| Recorrido | Evidencia reutilizable | Qué impide entregarlo hoy |
|---|---|---|
| Entrar y trabajar | [Sesión y persistencia](phases-00-06.md), SwiftData y vínculo del titular. [20.2](phase-20.md) recupera la apertura y limita el mostrador a cuatro secciones. | Probar instalación, reapertura y cambio de titular en iPad. La demo conserva la navegación integrada. |
| Contar y vender | [Productos](phase-09.md), [servicios](phase-10.md), [venta](phase-11.md) y [salida al pagar](phase-12.md). [20.3](phase-20.md) muestra saldo y PVP, permite buscar variantes y abrir el ajuste. | Categorías y búsqueda por grupo en local. Ensayar el recuento inicial y su recuperación. Los [ajustes](../../FranAlonso/Features/Products/Domain/ValueObjects/StockAdjustmentQuantity.swift) admiten unidades enteras. |
| Cobrar sin ficha | [20.4](20-4-ensayo-mostrador.md) separa cobro y documento, revisa antes de registrar el pago y conserva la solicitud local sin emitir. | Ensayar en iPad y confirmar con Fran los descuentos aplicables. La tarjeta solo registra el pago externo. |
| Emitir | [13.1–13.13](phase-13.md) aportan solicitud, transacción, plantillas, PDF, cierre y administración de series. | La [composición normal](../../FranAlonso/App/Composition/BillingDocumentComposition.swift) deja la reserva y el almacenamiento remoto inactivos. Faltan criterio de la asesoría, plantillas definitivas y permisos comprobados. |
| Recuperar y entregar | El [cierre](../../FranAlonso/Features/Sales/Domain/Policies/SaleClosureAcceptancePolicy.swift) admite documento confirmado con PDF local, aunque queden pendientes la copia o el correo. | [20.5](20-5-ensayo-documentos.md) abre el original desde Historial y conecta el correo a petición tras la subida. Falta comprobar [Mail](../accessibility/evidence/13-11-native-mail-boundary.md) en iPad, reanudar subidas tras cierre y probar restauración física con custodia acordada. |
| Dictar y corregir | [PLU-47](phase-16.md) propone campos de un servicio a partir de texto escrito en demo. | 20.3a incorpora captura local y revisión en catálogo y movimientos. 20.4a incorpora venta y factura. Faltan categorías y [prueba física](20-4a-ensayo-ipad.md). |

## Próximas 48 horas propuestas · 20.1

Jesús reenvió las [preguntas para Fran](20-1-preguntas-para-fran.md) el 17 de diciembre. Mientras se completan
las respuestas, preparar la lista histórica de categorías y los ejemplos de la [ficha de mostrador](20-1-counter-workflow.md).

- [x] **Versión mínima.** Según Jesús, la captura del 27 de noviembre mostraba iPadOS 27.2.1. El proyecto
  requiere 27.0. Basta anotar la versión efectiva al ensayar la instalación, sin pedir otra captura.
- [x] **Consumo compartido.** Fran descuenta una unidad al agotar el envase. El ajuste entero existente
  cubre este consumo. Mientras se usa en varios lavados el saldo sigue incluyendo el envase abierto.
- [x] **Decisión de catálogo.** Fran quiere crear categorías propias sin ninguna fija. Implementado en local en [20.3](20-3-categorias-propuesta.md).
- [ ] **Jesús y Fran.** Probar teclado, idioma y Mail en su iPad de 9.ª generación sin Apple Intelligence. Probar «Color»,
  distinguir envases y pactar el recuento inicial. Concretar categorías de partida,
  pertenencia múltiple, renombrado y archivo. No presuponer un importador.
- [ ] **Consulta con Fran y la asesoría.** Identificar sistema y dispositivos que emiten hoy, transición de series, responsable
  del corte, emisor, plantillas, conservación, rectificaciones y requisitos aplicables al software. Acordar qué
  hacer si se cobra sin conexión. Mantener identificadores y numeración real fuera del repositorio.
- [ ] **En la sesión con Fran, reservar 30 minutos.** Repasar los tres casos, incluido iniciar y terminar cada línea de producto antes del
  pago. Confirmar descuentos que se necesitan, umbrales de dictado y cuántos cambios sería admisible perder
  al restaurar. Identificar quién restaura y qué comprobar antes de volver a operar.

**Al terminar la sesión.** Anotar en la ficha los acuerdos, las dudas con responsable y la fecha de seguimiento.
Fijar la fecha de ensayo según la disponibilidad de Fran y del iPad. Comprobar la instalación y ensayar
el recorrido manual aunque quede pendiente la prueba de dictado.
Reestimar la entrega cuando estén acotadas las exigencias de emisión y el mecanismo de recuperación. Si la
respuesta fiscal tarda, avanzar tras la aprobación de cada subfase con el catálogo y el cobro de prueba.
Mantener el sistema actual para emitir mientras falten esas comprobaciones.

## Orden de ejecución y prueba de salida

| Hito | Resultado que se enseña o verifica | Condición para avanzar |
|---|---|---|
| 20.2 · Entrar | Accesos directos a inventario, cobrar e histórico. Conservar catálogo de servicios. | Instalación limpia y reapertura con cero clientes. Ninguna ruta secundaria da acceso a fichas, informes, agenda o asistente general. Un error de lectura o cambio de titular preserva el almacén. |
| 20.3 y 20.3a · Primer ensayo con Fran | Alta, búsqueda, saldo y ajuste con motivo. Buscar «Color» devuelve Mechas y Baño de brillo. El producto de consumo interno no requiere precio. | Con datos ficticios, pasar de 2 a 6 y después a 5. Reabrir y repetir la misma entrada sin sumar otras cuatro. Distinguir cero de error. Probar categorías por teclado. Separar dictado asistido en otro equipo compatible. |
| 20.4 y 20.4a · Cobrar | Servicio solo, artículo solo y venta mixta. Efectivo y registro de tarjeta, sin procesar cargos. Solo catálogo al PVP, sin línea ni precio libres. | El servicio deja intacto el saldo. El artículo descuenta una sola vez. Ticket sin destinatario y factura con datos de esa operación. Dictar líneas y destinatario solo modifica el borrador revisado. |
| 20.5 · Emitir y consultar | Tras validación fiscal, ensayar en entorno controlado dos series, generación, custodia, histórico y correo bajo petición. | Sin red queda pendiente. Perder la respuesta y reintentar devuelve el mismo número. Tras cerrar la venta y reiniciar, abrir los mismos bytes del PDF. Cancelar o repetir Mail sin reemitir ni exigir contacto. |
| 20.6 · Recuperar | Interrumpir antes y después de movimiento, pago, reserva y PDF. Restaurar la copia en un almacén limpio autorizado. | Conciliar catálogo, categorías y pertenencias, saldos, pagos, series, PDF y pendientes hasta el punto de recuperación pactado. Denegar acceso a otra cuenta. Documentar cómo identificar lo que falta y resolverlo sin repetir el cobro. |
| 20.7 · Candidato | Completar [integración](../specs/17_sync_integration_hardening.md) y [QA](../specs/18_qa_release.md) para todas las rutas disponibles. | Build identificada, migración, suite y diagnósticos por Xcode MCP, cero avisos, privacidad, revisiones y accesibilidad integral. Ensayo manual en el iPad de Fran y dictado asistido en otro compatible. Guía breve de uso y recuperación. |
| 20.8 y 20.9 · Entrega y soporte | Con autorizaciones separadas para servicios y distribución, instalar por TestFlight, verificar titular, stock inicial y corte de series. Acompañar el primer turno. | Fran completa el recorrido. Al cierre compara saldos y documentos. Ante discrepancia, detener la operación afectada, conservar pendientes y conciliar antes de volver al procedimiento anterior. Priorizar incidencias del salón. |

**Prueba decisiva con datos ficticios.** Partir de 2 envases. Recibir 4 y consumir 1. Cobrar un corte y un
envase por 39,70 € con ticket, después dos envases por 31,00 € con factura. Simular pérdida de respuesta tras la
reserva de factura. Tras reabrir, reintentar y restaurar deben quedar **2 envases, 2 pagos por 70,70 €, 1 ticket,
1 factura y 0 fichas**. Conservar números y PDF originales. El [ensayo local de 20.6](20-6-ensayo-recuperacion.md)
confirma esos resultados con dos interrupciones alternativas. En 20.7 se protegió la copia y también
se comprobó el traslado entre dos iPad simulados ante una subida interrumpida antes de guardar el PDF.
En el [mostrador de prueba](20-7-guia-fran.md#prueba-la-copia-temporal-con-jesús) ya se pueden guardar archivos
independientes y restaurar para consulta. El traslado lógico se probó entre simuladores. Para uso real
faltan custodia y almacenamiento acordados, último punto fiable y reanudación en una instalación nueva.
Falta comprobar el caso con los servicios reales autorizados y recuperar la copia acordada en otro iPad.
Un destino sin vínculo de titular no permite reclamar datos existentes.

## Refactorización mínima y pruebas que la justifican

1. **Arranque y navegación (20.2).** Separar el fallo de apertura de una instalación vacía y ofrecer reintento
   sin borrar ni recrear el almacén. Mantener la comprobación de [titular](../ADRs/0021-local-store-principal-authorization.md).
   Delimitar en App las rutas de V1 y probar aparte la Jornada integrada que cubre
   [AppShellViewModelTests](../../FranAlonsoTests/AppShellViewModelTests.swift).
2. **Catálogo (20.3).** Añadir clasificación y búsqueda conservando el identificador de cada artículo y servicio.
   Mantener un solo PVP en el concepto cobrable y el vínculo al producto físico. Probar migración sin cambios
   de saldo, precio histórico o documentos. Evitar duplicar el catálogo para el dictado.
3. **Emisión y consulta (20.5).** Reutilizar la [transacción](../../FranAlonso/Features/Billing/Data/DataSources/FirebaseBillingTransactionDataSource.swift)
   y la [consulta por cierre](../../FranAlonso/Features/Billing/Domain/UseCases/ReadSaleDocumentUseCase.swift).
   La consulta local ya está separada de la emisión. El [contrato remoto de PDF](../../FranAlonso/Features/Billing/Domain/Repositories/BillingDocumentPDFStorageRepository.swift)
   solo contempla subida. Definir desde 20.1 cómo se recuperará el original, sin asumir que sincronizar sea hacer
   una copia. Probar titular, documento equivocado, copia pendiente, pérdida del iPad y reenvío independiente.

4. **Recuperación (20.6).** Compartir entre pruebas de stock y cierre la comprobación de liberación del
   contenedor antes de reabrir. Conservar la prueba de retención real. Al decidir el mecanismo de copia,
   verificar origen y titular antes de abrir el destino y separar la recuperación de una instalación vacía.

Mantener los cálculos, las transacciones de pago y las compensaciones. Protegerlos con
[pago atómico](../../FranAlonsoTests/AtomicSalePaymentTests.swift),
[recuperación de movimientos](../../FranAlonsoTests/SaleStockMovementRecoveryTests.swift) y
[cierre](../../FranAlonsoTests/BillingSaleClosurePresentationTests.swift). Para cada cambio, propuesta revisada
y prueba que reproduzca el fallo antes de modificar el código. Aplazar la limpieza general de tipos
([PLU-18](https://linear.app/plusprojects/issue/PLU-18)) y la división de archivos por tamaño.

## Comprobaciones que conviene adelantar

- **Entornos.** El esquema Develop local activa la demo de Jornada en memoria. El proyecto local fija
  `Fran DEV` incluso en Release-Production y en el catálogo en español. Revisar estos cambios por separado,
  verificar el nombre efectivo y ensayar persistencia en composición normal sin datos del salón.
- **Permisos.** Las [reglas versionadas](../../firebase/firestore.rules) deniegan las rutas nuevas y mantienen
  permisos anónimos de compatibilidad para rutas antiguas. Revisar de forma prioritaria qué está desplegado
  y quién depende de ello. No reutilizar esos permisos para V1 ni interrumpir la app anterior. Validar acceso
  mínimo a Firestore y Storage en entorno controlado, incluidos rechazo de terceros y datos inválidos.
  [Referencia de Firebase](https://firebase.google.com/docs/firestore/security/rules-structure?hl=es-419).
- **Accesibilidad por recorrido estable.** Inventario y servicios PLU-54/57/65/67. Venta y cobro PLU-77/79/81/89/91.
  Histórico y documentos PLU-84/101/108/110. Atender pronto los [recortes en AX 5 al pagar](../accessibility/evidence/12-4-sale-stock-confirmation.md).
  Incluir sesión, navegación, dictado y componentes compartidos. Justificar exclusiones por ruta, con responsable
  y momento de recuperación. Probar multitarea, teclado, VoiceOver, Control por voz y Control por botón en iPad.
- **Dictado.** Contrastar las métricas propuestas en la ficha con teclado, ruido, cancelación y permisos denegados.
  Cero escrituras sin confirmación. Si una ayuda falla, mantener el formulario manual y acordar el alcance con
  Jesús antes de entregar. La falta de modelo y la incompatibilidad del sistema operativo son problemas distintos.

Tras estabilizar V1 quedan clientes, consentimiento y fotos, recetas recuperables, informes, agenda de demo y
asistente general. Las recetas siguen en la agenda del iPad. La evaluación del proveedor remoto sigue siendo opcional.
