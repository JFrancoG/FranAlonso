# 20.7 · Deuda de cantidad y reapertura

17 de diciembre de 2026. Jesús pide continuar 20.7 en local mientras contesta Fran. Base main 4552837
con cambios anteriores preservados. [QA previo](20-7-calidad-candidato.md) con 3285/3285 en Develop,
ambos esquemas para pruebas y dos avisos de AppIntents en cada log bruto. Xcode MCP 27.3, destino mínimo
27.0, Swift 6 estricto. Linear consultado en lectura, 108 issues, PLU-112 en curso, PLU-77, 81 y 89
pendientes y sin tarea específica de 20.7.

## Ajuste de cantidad de un borrador

En la demo aislada de Jornada, simulador de iPad Air M4 de 11 pulgadas 27.2, Fran QA Quantity-22_16_47_585
expone el Stepper de SaleDraftLineRow con botones de 47 × 32 pt y nombre y valor redundantes. El centro
funciona. Aumento no responde en los puntos 22 pt por encima y por debajo del centro. La altura mínima
del contenedor no asegura el área operable. Esto afecta a una fila que también usa Cobrar.

1. Conservar si es viable el Stepper nativo, probar tamaño grande, separar texto visible y valor accesible
   evitando duplicación y permitir varias líneas en AX 5. Si los extremos no responden o no se expone
   la operación, usar dos botones SwiftUI explícitos con símbolos de menos y más, separados y con al menos
   44 × 44 pt efectivos, nombres por concepto en ES y EN, cantidad y ajuste accesible. Preferir conservar
   acción ajustable nativa o equivalente sin perder las acciones de toque simple. Comprobar límites,
   deshabilitación y focos en el contexto de la fila. No reducir la fuente ni añadir gestos de toque propios.
2. Cambiar solo Sales/Presentation/Views/SaleDraftLineRow, y si es necesario un componente de cantidad
   con preview determinista en la misma carpeta, Localizable.xcstrings y LocalizationInventory.json.
   Mantener las intenciones existentes del ViewModel, sin cálculo en View ni cambios de precios, descuentos,
   stock, confirmación, persistencia, estado de lectura o acciones destructivas. Usar antes las pruebas
   SaleDraftScreenSemanticsTests y SaleDraftStockTests, añadir cobertura si cambia alguna semántica extraíble.
   Repetir Large, XXX Large y AX 5 en las muestras afectadas de fila y pantalla, giro, límites y puntos
   de toque en la demo con cambios reversibles y datos sintéticos. Registrar límites en PLU-77 y matrices
   de la fase. No usar terminal, credenciales reales, permisos, correos ni servicios.

## Unificar verificaciones de cierre de almacén en pruebas

Ya se reprodujeron retenciones transitorias en 20.6 y 20.7. En 18.1 retirar las comprobaciones inmediatas
restantes de ModelContainer y las esperas por 100 o 128 cesiones arbitrarias. Reutilizar DiskStoreLifetime
en AtomicSalePaymentDurabilityTests, BillingDocumentsSchemaMigrationTests, BillingEmailDraftFixtures y
BillingEmailDraftPreparationTests, ProductCRUDDurabilityTests, SaleReversalDurabilityTests, SaleReversalSyncTests,
SaleStockMovementDurabilityTests, ServiceCRUDDurabilityTests, StockDurabilityTests y StockSyncSchemaMigrationTests.
En pruebas con otros propietarios mantener todas sus verificaciones débiles y componer con la sonda de 20.6.
Conservar los ámbitos de liberación, drenaje y todos los datos y expectativas. Exigir liberación antes de seguir.
En las clausuras síncronas de directorio afectadas usar withRecoveryStore. Evitar sleeps, serialización, reintentos
de operaciones y comprobaciones que permitan seguir cuando la referencia no es nula. Caracterizar primero la
cancelación y reutilización de la sonda en DiskStoreLifetimeTests, además de los controles de liberación y retención.
No asumir que todos estos tests hayan fallado ni que la referencia nula equivalga a terminar el proceso.

## Evidencia y límites

Regresión focalizada, suite completa en Develop, compilación para pruebas en los dos esquemas, diagnóstico y
logs íntegros por Xcode MCP, localización, formato, gobernanza, revisiones POST independientes. Documentar el
cambio, la matriz y límites en Progress, fase 20 e inventario de QA. Reversible retirando solo estos cambios
de presentación, textos y pruebas. Sin cambios en dependencias, esquema, código de Data, argumentos de usuario,
activación live, Release, distribución, commits, Linear ni apertura de 20.8.

[20](../specs/20_stock_first_roadmap.md), [18](../specs/18_qa_release.md), ADR 0001–0003, 0005, 0011,
0018, 0022, 0026, 0029, 0030 y 0035, [20.6](20-6-recuperacion-propuesta.md), [20.7](20-7-calidad-propuesta.md).
Apple vía Cupertino y DocumentationSearch de Xcode, [Stepper](https://developer.apple.com/documentation/swiftui/stepper),
[controlSize](https://developer.apple.com/documentation/swiftui/view/controlsize(_:)),
[acción ajustable](https://developer.apple.com/documentation/swiftui/view/accessibilityadjustableaction(_:)),
[ModelContainer](https://developer.apple.com/documentation/swiftdata/modelcontainer)
y [Task.yield](https://developer.apple.com/documentation/swift/task/yield()).

## Extensión al segundo control de cantidad de Sales

El tamaño .large del control nativo también deja botones de 47 × 32 y falla en ambos extremos
en la demo. Aplicar la alternativa de botones de la propuesta. Hay exactamente dos Stepper en la app.
El segundo comparte el problema de diseño de altura y etiqueta, en SaleConceptReviewContent de 20.4a.
Esa pantalla no se ha medido en el iPad. Reutilizar allí el mismo componente de cantidad con etiquetas
por posición del concepto y valor, botón desactivado según extremo y ajuste accesible. Mantener el
límite 1…99 de la propuesta dictada, distinto del borrador, y la selección explícita. Conservar las
guardas actuales en SaleServicePickerViewModel. La intención por paso usará la cantidad vigente y el
índice válido, sin usar el valor que imprimió una fila anterior. No acceder al modelo de voz ni guardar.
Es preferible a replicar los botones o dejar dos controles distintos para la misma tarea. Riesgo de aplicar
el límite a la ruta equivocada. TDD en CheckoutDictationTests para límites, varios pasos, independencia
por posición y rechazo tras descarte, sin líneas nuevas antes de confirmar. Repetir previews en el
selector de coincidencias y el componente además del borrador. ADR 0036 y [20.4a](../accessibility/evidence/20-4a-checkout-dictation.md).
Sin cambios a captura, inferencia, servicios reales ni persistencia. El inventario ES/EN ya registra en
rojo la falta de las etiquetas nuevas del borrador en el catálogo, aún sin el cambio de la revisión.

## Corrección de títulos observada en las previews

En iPhone 17e 27.2 AX 5 se ven «Añadir serv…» en el selector y «Revisar con…» en la revisión
de conceptos y catálogo vacío. El botón para dictar y la búsqueda permanecen visibles. Usar barra
nativa compacta para texto grande en SaleServicePickerScreen y SaleConceptReviewContent. Conservar
el título completo si cabe, con el rótulo existente «Añadir a la venta» si el mostrador necesita
menos espacio. Evitar ocultar el título o reducir la fuente. Compartir la configuración entre
previews y pantalla real y comprobarla también con Cerrar. No modificar navegación, sesión,
contenido ni reglas de venta. Repetir variantes por impacto. Misma cobertura y límites que arriba.
Fuente complementaria de [20.7](20-7-calidad-propuesta.md), SwiftUI NavigationBarItem.

Además, en documentación, corregir las trece referencias locales caducadas de la comprobación de
gobernanza. Mantener identificadores y alcance histórico de las observaciones de 08.3, 13.8 y 16.
Identificar las fuentes actuales con las que repetir el muestreo. Sin recuperar originales ajenos
al repositorio ni sustituir resultados históricos. No cambiar el validador ni el estado de esas fases.

## Cancelación durante la espera

El primer POST técnico identificó que el caso de cancelación se ejecutaba antes de entrar en la espera.
Conservarlo y añadir en DiskStoreLifetimeTests un caso que cancele mientras se espera la liberación.
La sonda recibe la referencia débil dentro de la tarea. Comprobarla antes de cancelar en el mismo
MainActor, esperar CancellationError y verificar que el propietario sigue retenido. Probar primero
con la tarea ordinaria y después con [Task.immediate](https://developer.apple.com/documentation/swift/task/immediate(name:priority:executorpreference:operation:)-9bghc),
que comienza de forma síncrona hasta la primera suspensión. Esto permite observar la entrada sin
temporizadores, sin suponer el orden de tareas pendientes y sin inyectar una cesión en la sonda.
Fuente consultada con Cupertino y Xcode MCP. Disponible desde iOS 26.0. El PRE incremental se
realizó sobre esta propuesta comunicada al revisor después del primer POST. Solo se modifica el test.
