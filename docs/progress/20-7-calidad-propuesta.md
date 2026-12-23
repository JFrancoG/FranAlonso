# 20.7 · Propuesta de QA local del mostrador

Jesús pide avanzar mientras Fran responde. Base main 4552837, cambios locales acumulados preservados.
Linear consultado en lectura, 108 issues de FranAlonso, PLU-112 en curso y sin tarea 20.7 localizada.
Xcode MCP 27.3, SDK de simulador 27.3, app y pruebas con destino mínimo 27.0, Swift 6 estricto.
La 20.6 dejó dos suites Develop de 3272 resultados sin fallos, ambos esquemas compilados para pruebas,
dos avisos por esquema del extractor de AppIntents y 13 enlaces históricos ausentes.

## Alcance

1. Reproducidos los fallos 1.4.4 y 2.4.2 de [PLU-91](../accessibility/evidence/12-4-sale-stock-confirmation.md)
   en previews AX 5 del iPhone 17e 27.2. El selector sin elegir trunca «Selecciona un método» y el título
   compartido «Detalle operativo» pierde el final. El título corto «Venta» del mostrador sí cabe. En iPad
   Air M4 de 11 pulgadas 27.2 a pantalla completa se leen. Ajustar solo SaleWorkflowSection y
   SaleDraftScreen en Sales/Presentation y, si hace falta, el contexto determinista CheckoutPreviewModifier
   y las etiquetas ES/EN. A tamaño accesible, usar selección nativa con opciones apiladas y título nativo
   compacto cuando el largo no quepa. Mantener tipo de pago opcional, ninguna selección inicial, cambio
   o retirada de elección y acción explícita de revisión según el flujo. Sin modificar el motor o el importe.
   Evitar reducir la fuente, ocultar el título, inferir el cobro o reemplazar semántica nativa por gestos.
2. En FranAlonsoTests, caracterizar el selector y su bloqueo antes de la revisión. Probar textos de permisos
   ES/EN en el bundle compilado, recogida automática deshabilitada y límites de lanzamiento de las demos
   también sin condición de fixture. Conservar los argumentos del propietario. El esquema Develop local tiene
   activa Jornada, que usa navegación integrada. No cambiar el esquema ni convertir esa demo en el mostrador.
3. Ejecutar regresión específica y suite Develop completa incluyendo esquemas publicados, reinicios, permisos
   y dictado. Compilar app y tests en ambos esquemas, comprobar diagnósticos y logs completos, ajustes y
   artefactos generados. No ocultar los avisos generales ni añadir un framework sin uso para silenciar el
   extractor. No confundir Debug-Production con un archivo Release. Comprobar la demo aislada, si es viable,
   mediante interacción MCP en simulador con argumento explícito y solo datos sintéticos, sin iniciar sesión
   real, aceptar permisos, enviar correo ni habilitar servicios.
4. Actualizar Progress, fase 20, plan, spec, inventario de rutas, deudas, matriz de la corrección, guía de
   uso y recuperación para Fran, versión observada y borrador de notas. Distinguir cobertura de V1 de la demo
   y los resultados de simulador de las mediciones de rendimiento y ayudas pendientes en dispositivo.

## Validación y límites

Swift Testing primero para los contratos, regresión visual antes y después para la presentación sin lógica
nueva. Xcode MCP Large, XXX Large y AX 5 en iPad y comprobaciones estrechas en iPhone vertical. ES/EN,
claro/oscuro, comprobar contraste y acciones. Revisiones POST técnica y de accesibilidad. Riesgos de
ocultar una opción, elegir por defecto o cambiar el estado al variar el tamaño. Revertir retirando solo estos
ajustes de presentación, pruebas y registros. No se toca la base de datos ni se elige copia de seguridad.
Sin cambios de comportamiento de emisión, credenciales, Firebase, firma, versión, dependencias, esquema de
compilación o navegación. Sin entregar, cerrar, activar, publicar ni abrir 20.8. No se declara candidato real.

Fuentes del proyecto en [20](../specs/20_stock_first_roadmap.md), [18](../specs/18_qa_release.md),
[17](../specs/17_sync_integration_hardening.md) y ADR 0003, 0005, 0011, 0020–0023, 0026, 0029, 0030,
0035 y 0036. SaleDraftViewModel, ApplicationLaunchPlan, AppDependencies, BuildEnvironmentConfigurationTests
y las comprobaciones de 20.4–20.6. Apple [InlinePickerStyle](https://developer.apple.com/documentation/swiftui/inlinepickerstyle),
[NavigationBarItem](https://developer.apple.com/documentation/swiftui/navigationbaritem) y
[ajustes](https://developer.apple.com/documentation/xcode/configuring-the-build-settings-of-a-target).
Comprobaciones con Cupertino, documentación instalada y GetTargetBuildSettings.

## Ajuste de la propuesta tras el ensayo en simulador

El 17 de diciembre en iPad Air M4 de 11 pulgadas 27.2, la primera iteración mostró el menú nativo
de siempre en tamaño normal. En DeviceInteractionSynthesize, Fran QA Demo-21_42_33_964-hierarchy.txt
muestra 34,5 pt de altura para el selector en una celda de 74 y Fran QA Demo-21_42_39_692-hierarchy.txt
muestra opciones contiguas de 38 pt. No acredita su área efectiva. Una altura mínima en el contenedor
no controla el menú del sistema. Para reducir activaciones erróneas y simplificar la presentación,
usar el mismo Picker inline también en tamaño normal y dar 44 pt mínimos a cada etiqueta. Se elimina
la bifurcación por tamaño del selector. Mantener el tratamiento del título y el mismo binding.
Coste de dos filas extra y posible desplazamiento. Descartados botones a medida, reducción de fuente
y excepción al objetivo propio de ADR 0022. Alcance limitado a SaleWorkflowSection y las mismas pruebas.
Repetir previews afectadas, medición en la demo, prueba de selección y regresión en ambos esquemas.
Si no mejora, conservar la presentación adaptativa y registrar la medición pendiente. No cambia el flujo.

## Corrección de una prueba intermitente de 18.1

La segunda suite completa de 20.7 falla en dos casos de BillingDocumentsSchemaMigrationTests al exigir
liberación inmediata del contenedor después de guardar y leer la entrega (línea 97, versiones 1 y 2,
RunAllTests/95134E87-D819-4B2B-A546-35BD7B3422DB.txt). Pasaron la primera suite y ambas selecciones.
Reutilizar exclusivamente en la prueba parametrizada afectada el directorio aislado asíncrono
withRecoveryStore y DiskStoreLifetime de [20.6](20-6-recuperacion-propuesta.md) antes de cada reapertura
y antes de salir. Sigue siendo necesario observar la referencia débil nula, con cancelación y fallo
tras dos segundos. Misma cobertura de orígenes, dos reaperturas, bytes y registros. No se toca el otro
escenario, el esquema, código de app ni el resto de pruebas. Descartados reintentar hasta verde, serializar,
esperar un tiempo fijo y retirar la comprobación. Validar con los dos controles de retención de 20.6,
migraciones, dos suites completas y ambos esquemas. Reversible restaurando solo el test afectado.
Fuentes y límites de ModelContainer y Task.yield como en 20.6. Sin atribuir una causa interna a SwiftData.

## Segundo caso reproducido de 18.1

Al repetir la selección tras la revisión de textos, 218/219. En CounterEntryTests:59, previousStore
seguía presente justo después de salir del bloque (07584892-05B6-4B18-BDF3-CB4777E7B49D.txt).
En esa prueba exclusivamente, sustituir la referencia débil y expectativa inmediata por DiskStoreLifetime
como arriba. Exigir su liberación antes de la reapertura, con las mismas fuentes, límites y alternativas.
Se mantiene el directorio, venta, denegación del titular sin vínculo y comparación de registros originales.
Sin relajar ninguna comprobación ni modificar código de sesión. Repetir selección, suite completa y builds.
