# 20.7 · Calidad del mostrador antes de entregarlo

**18 de diciembre de 2026 · Pendiente de aceptación.** La app puede guardar el cobro y la solicitud
local en el flujo de mostrador. No hay emisión real ni recuperación probada tras perder el iPad.
La [guía de práctica](20-7-guia-fran.md) usa exclusivamente datos ficticios. El primer ensayo con Fran
debe empezar en Inventario y terminar conciliando las dos ventas. El ejercicio de documentos requiere
un entorno autorizado aparte. [Resultados y artefactos](phase-20.md) · [Plan de entrega](20-plan-entrega-fran.md).

## Práctica independiente · 26 de diciembre de 2026

[Fran Práctica para iPad](20-7-demo-ipad.md) se inicia sin argumentos en un producto de desarrollo
separado. La prueba de arranque, la firma y la comprobación física se registran por separado.
Para repetir la prueba en la app ordinaria de Develop se mantiene el procedimiento siguiente.

## Ensayo manual de mostrador · 26 de diciembre de 2026

En un iPad mini A20 Pro simulado con iPadOS 27.2 en vertical, Xcode MCP y esquema Develop, abrir
con el **único** argumento de demo `--franalonso-demo-counter-practice`. No heredar los argumentos
del esquema. Para la práctica de copias se mantiene `--franalonso-demo-counter`, en otra ejecución.
Seguir la [guía](20-7-guia-fran.md) por teclado. Si se termina el proceso, el almacén en memoria se
descarta. Recuperar una ventana en la misma sesión y relanzar el proceso son pruebas distintas.

Primera sesión de DeviceInteractionSynthesize «Practica Mostrador Fran», datos sintéticos.
Capturas y jerarquías locales. Antes de ajustar los textos y la fila del producto.

| Paso | Resultado observado | Referencias |
|---|---|---|
| Acceso e inventario | Aviso de práctica y cuatro secciones. Brisa a 15,50 €, saldo inicial 2. | 02_42_28_618, 02_42_52_567 |
| Ajustes | Entrada de cuatro hasta 6 y salida de uno hasta 5. | 02_43_53_422, 02_44_26_776 |
| Venta mixta | Corte y champú por 39,70 €. Cancelar la revisión mantiene 5. | 02_46_04_726, 02_46_07_854 |
| Efectivo | Revisión y registro, solicitud de ticket y saldo 4. | 02_46_20_556, 02_46_22_131, 02_46_33_576, 02_46_40_510 |
| Segunda venta | Dos champús, revisión de 31,00 € y registro de tarjeta sin cargo. | 02_46_59_177, 02_47_24_684, 02_47_30_196 |
| Factura | Formulario con datos ficticios. Solicitud guardada. | 02_48_32_799 |
| Conciliación | Dos ventas pagadas pendientes de documento, 39,70 € + 31,00 € = 70,70 €. Dos envases. | 02_48_38_910, 02_48_40_586 |
| Reapertura | El ticket conserva la solicitud y no se vuelve a ofrecer el guardado. | 02_48_51_653, 02_48_53_320 |

La suma es una comprobación manual. Categorías y aplicación y retirada de descuentos se verificaron
por separado con Swift Testing. En la hoja hay que desplazarse
para completar líneas y volver arriba al pagar. Este recorrido no prueba emisión ni recuperación
tras perder el iPad. Quedan la práctica sin ayuda con Fran, accesibilidad física y validación de Release.

Segunda sesión «Practica Mostrador Retorno» con los cambios de fila y de texto.
En 02_50_47_607 y 02_50_48_494 se parte de dos unidades y ninguna venta. En 02_50_53_147
se muestra el filtro y se detecta la cabecera que aún decía «Servicios». Se corrigió después
en el selector compartido y se comprobó en previews. En 02_51_00_011, 02_51_10_218 y 02_51_14_641
se conserva la línea tras cancelar su retirada. En 02_51_36_679 y 02_51_38_016 se revisa y
registra un champú de 15,50 € en efectivo. 02_51_47_548 y 02_51_48_741 muestran la solicitud
guardada y el regreso al mismo acceso al documento. 02_51_51_184 y 02_51_52_411 muestran la
reapertura del ticket sin un segundo guardado. 02_52_00_094 y 02_52_03_339 muestran una venta
y un envase restante. Las dos sesiones se cerraron. Sin pagos ni datos reales.

## Categorías propias

[Práctica de edición y traslado](20-7-guia-fran.md) y [matriz de categorías](../accessibility/evidence/20-3-categorias.md).
Comprobar el saldo antes y después del traslado, eliminar una categoría vacía y buscar el nuevo grupo.
En Servicios, trasladar una categoría con un profesional, un artículo vinculado y un inactivo a otra
que ya tenga miembros. Verificar los precios y vínculos, las búsquedas en Servicios y Cobrar y la
exclusión del inactivo al cobrar. Probar sin destino, con nombre largo, cancelando y recargando
tras un cambio de catálogo. Pendiente el recorrido físico con teclado y ayudas.

## Recuperación con la referencia acordada

25 de diciembre. [Ensayo de cuatro procesos](20-6-ensayo-recuperacion.md) y
[matriz de copias](../accessibility/evidence/20-7-copias.md). En la demo verificar
que una consulta no escribe, que solo se reanuda con confirmación y que al reabrir
por referencia se conserva el comprobante automático. Falta repetir con el
proveedor acordado, permisos del sistema, otra instalación física y un procedimiento
de identificación, custodia y verificación de la última versión. La referencia
no acredita ninguno de estos requisitos. PLU-112 y PLU-25 siguen abiertos.

### Preparar destinos nuevos antes de un ajuste

En el inventario separado abierto por referencia, comprobar antes del primer
movimiento que se puede guardar una versión independiente en otros destinos,
conservar los archivos anteriores y volver a abrir desde el segundo equipo sin
acceso al origen. Una interrupción entre copia y llave puede dejar un archivo
incompleto. Solo se acepta como versión operativa del ensayo la que se pueda
reabrir y cotejar. [Propuesta](20-7-nuevos-destinos-propuesta.md).

## Inventario de rutas y deuda

Fuente de alcance del mostrador en [AppDependencies.live](../../FranAlonso/App/Composition/Dependencies/AppDependencies.swift),
[AppShellScreen](../../FranAlonso/App/Presentation/Shell/AppShellScreen.swift) y
[CounterEntryTests](../../FranAlonsoTests/CounterEntryTests.swift). La navegación normal parte de Inventario.
Validación a cargo de desarrollo iOS, antes de la primera build para uso real. En **cada fila**, ensayar
éxito, cancelación, falta de datos, error, reintento, reapertura y pérdida de acceso cuando proceda.
Revisar ES y EN, teclado, ventanas y ayudas de [20.7](../accessibility/evidence/20-7-pago.md) y completar
las matrices enlazadas. La [revisión de formularios](../accessibility/evidence/20-7-formularios.md)
documenta las mejoras de inventario, catálogo y documento. Ninguna fila está aceptada en dispositivo. Identificadores de Linear consultados
en lectura. Las extensiones de fase 20 quedan registradas aquí hasta que tengan seguimiento propio.

| Entrada y acciones a comprobar | Criterio observable | Evidencia y deuda accesible |
|---|---|---|
| Apertura, fallo de almacén y reintento, acceso, sesión recuperada, bloqueo local, denegación, salida y cambio de titular. Pestañas y barra lateral. | Nunca presentar datos de otra cuenta ni sustituir el almacén por uno vacío. Salir cancela tareas. Volver a Inventario con nueva sesión. | [Entrada](../accessibility/evidence/20-2-counter-entry.md), [navegación](../accessibility/evidence/07-6-app-shell.md), PLU-25. |
| Inventario. Buscar, consultar variante, PVP y saldo, alta, cambio, descarte, desactivación y ajuste de entrada o salida con motivo. | Distinguir saldo desconocido y negativo. Comprobar al reabrir que cada envase compartido se descuenta una sola vez al terminarlo. | [20.3](../accessibility/evidence/20-3-inventory.md), [PLU-54](../accessibility/evidence/09-4-product-screens.md) y [PLU-57](../accessibility/evidence/09-6-stock-adjustment.md). |
| Servicios. Buscar, crear, editar, descartar, desactivar. Tipo, PVP, impuesto y selección de producto vinculado. | Solo un producto vinculado descuenta existencias. [Crear categorías y agrupar por nombre](../accessibility/evidence/20-3-categorias.md) en Inventario y Servicios. Probar el campo persistente al cobrar, borrar y corregir una consulta sin coincidencias. Ningún grupo fijo. Pendiente pertenencia múltiple. | [PLU-65](../accessibility/evidence/10-5-service-screens.md) y [PLU-67](../accessibility/evidence/10-6-linked-product-selector.md). |
| Cobrar. Nueva venta sin ficha, reabrir y descartar borrador, buscar y elegir conceptos, cantidad, retirada, descuento por línea y global, iniciar y completar. | Comparar totales, estados y disponibilidad al cambiar el catálogo. Comprobar el [campo directo del selector](../accessibility/evidence/20-3-categorias.md) con teclado externo. Confirmar con Fran el uso de descuentos. | [20.4](../accessibility/evidence/20-4-checkout.md), [PLU-77](../accessibility/evidence/11-5-workday-screens.md) en lo compartido, [PLU-79](../accessibility/evidence/11-6-sale-service-selector.md) y [PLU-81](../accessibility/evidence/11-7-sale-line-discounts.md). |
| Cobrar. Avisos de stock, efectivo o tarjeta, retirar elección, revisar, cancelar, confirmar y reintentar un registro incierto. | Un pago y una única salida por cantidad vendida. Ningún cargo en terminal desde la app. Comprobar ventas sin stock y solo servicio. | [PLU-89](../accessibility/evidence/12-3-sale-stock-warnings.md), [PLU-91](../accessibility/evidence/12-4-sale-stock-confirmation.md), [corrección y límites](../accessibility/evidence/20-7-pago.md). |
| Pagadas pendientes. Elegir ticket o factura, corregir destinatario, revisar, guardar y consultar solicitud. | Sin ficha ni email obligatorio. Sin reserva ficticia en la composición normal. Pendiente comprobar número, PDF, conservación y cierre real. | [PLU-101](../accessibility/evidence/13-5-billing-selection-form.md), [PLU-110](../accessibility/evidence/13-12-sale-closure-workday.md). |
| Histórico. Filtro, detalle y original asociado. Si existe un cierre con subida confirmada, preparar correo a petición, cancelar y volver a abrir. | Mismos bytes y número, sin reemisión. Revisar PDF, accesibilidad del contenido, destinatario y adjunto en Mail configurado y su ausencia. | [PLU-84](../accessibility/evidence/11-9-sales-history.md), [PLU-108](../accessibility/evidence/13-11-native-mail-boundary.md) y [20.5](../accessibility/evidence/20-5-documentos.md). |
| Dictado opcional de producto, ajuste, servicio, selección en venta y factura. Inicio, permisos, interrupción, rechazo, corrección y aplicación. | Sin guardado por voz. Conservar lo corregido. Mismas operaciones por teclado si falta modelo o permiso. | [20.3a](../accessibility/evidence/20-3a-dictation.md) y [20.4a](../accessibility/evidence/20-4a-checkout-dictation.md). PLU-9 abarca el asistente posterior. |
| Incidencias. Apertura fallida, operación pendiente o pérdida del dispositivo. | Probados rechazo de archivo vacío, restos aislados, mensaje de reintento y consulta en otro simulador de dos versiones automáticas verificadas. Escritura directa al Mac y apertura en el mini por llave y carpeta. Comprobación inmediata de dos versiones y reintento tras simular una descarga antigua. En el segundo traslado, reintento sin duplicar la pareja en origen ni elegir de nuevo la carpeta en destino. Reconstrucción verificada antes de confirmar y aviso al consultar el ticket tras la factura en el mini. El Air simulado supera una descarga transitoria y el mini bloquea un conflicto inyectado antes de consultar por ambas vías. El mini distingue el mismo pago antes de pedir el documento y con un PDF sin acuse en las dos vías de consulta. Al retirar el primer archivo entre selecciones, el mini exige volver a elegirlo en ambas vías. Verificar con ayudas el aviso, el foco y el retorno a la selección correcta. Probados estados de subida independientes y consulta de una copia renombrada con la misma llave. Repetir el cambio entre carpeta y archivo con ayudas. El mini rechaza una llave antigua frente al comprobante del Air y acepta la versión esperada por carpeta o archivo. El mini consulta dos versiones con comprobantes automáticos del Air. El mini bloquea una carpeta de llaves sustituida incluso con la misma llave. Probados los cuatro avisos de subida del comprobante. En procesos separados el Air conserva la pareja al reanudar y el mini rechaza reanudar tanto una versión distinta como otra anterior. En otra ejecución el mini abre el inventario del Air en memoria, descuenta una unidad y recupera el ajuste en un proceso nuevo. Rescate entre Pro y mini simulados tras retirar la llave. La copia nueva conserva la salida de una unidad. Revisar los tres pasos, el reinicio y la distinción entre pausa de comprobantes y de copias con ayudas. Otra apertura permite sumar mercancía y otra descontar un envase. Revisar 9 → 12 → 11 y si Fran puede reconstruir el día. Pendientes pérdida total, procedimiento de custodia y restauración en iPad físico. | [20.6](20-6-ensayo-recuperacion.md). [Copia temporal y archivos externos de prueba](../accessibility/evidence/20-7-copias.md). Repetir con el mecanismo definitivo. |

Fuera del perfil normal, la demo Jornada mantiene cinco secciones. El selector de pestaña del mostrador
rechaza Jornada, Clientes, Catálogo e Informes. No hay acceso desde él a firmas, fotos, recetas o agenda.
El asistente de borrador de la demo no se inyecta en la composición normal. Se conservan PLU-44, 45, 48
y 70 para sus flujos. Verificar de nuevo la exclusión en Release y ampliar el inventario si cambia el acceso.
No inferir de la navegación que hayan desaparecido las tablas o los datos anteriores.

## Qué se ha probado y qué falta

| Punto | Comprobación local | Para aceptar |
|---|---|---|
| 18.1 | Sonda compartida en otras 28 comprobaciones de liberación. Dos suites de 3289/3289 tras el refuerzo de cancelación. Con los formularios, selección de 381/381 y suite Develop de 3291/3291 sin omisiones. Tras ampliar recuperación y búsqueda, 116/116 específicas y regresión Develop de 3306/3306. Con la protección de la copia, 60/60 específicas y 3313/3313 completas. Con la integración de prueba, 150/150 específicas y 3326/3326 completas. Con archivos externos, 130/130 específicas y 3333/3333 completas. Con copias automáticas, 92/92 específicas y 3340/3340 completas. Tras diferir el anuncio, 8/8 de copias automáticas y 3341/3341 completas. Con búsqueda por llave y estado de subida, 92/92 específicas y 3345/3345 completas. Tras el ajuste del anuncio de subida, 13/13 y 3346/3346. Con comprobación inmediata y estado de descarga, 99/99 y 3352/3352. Con reintento de verificación y de carpeta, 103/103 y 3356/3356. Tras revisar conflictos y foco, 104/104 y 3357/3357. Con reconstrucción automática y aviso de fecha anterior, 109/109 y 3362/3362. Con espera y conflicto de versiones, 118/118 y 3371/3371. Con desglose de pagos y solicitudes, 120/120 y 3373/3373. Con relectura, 129/129 y 3382/3382. Con estado separado de la llave y consulta por archivo, 134/134 y 3387/3387. Con comprobante independiente, 145/145 y 3398/3398. Con comprobantes automáticos y elección de carpeta durante la escritura, 155/155 y 3408/3408. Con subida del comprobante y búsqueda de llave por carpeta, 162/162 y 3415/3415. Tras reanudar, 172/172 y 3425/3425. Tras invalidar el intento pendiente por una consulta más reciente, 175/175 y 3428/3428. Con inventario recuperado, 181/181 y 3434/3434. Con rescate en tres carpetas, 190/190 y 3443/3443. Con las carpetas superiores renombradas, 191/191 y 3444/3444. Con entradas recuperadas, 272/272 y 3450/3450. Tras conservar el borrador rechazado, 273/273 y 3451/3451. | Repetir sobre el contenido congelado y revisar cualquier intermitencia. |
| 18.2 | App y tests compilan para simulador con ambos esquemas. El diagnóstico estructurado queda vacío. Hay dos avisos de extracción de AppIntents por esquema en el registro completo. | Resolver o aclarar con evidencia del proveedor los avisos antes de acreditar cero. Comprobar también Release sin suprimir diagnósticos. |
| 18.3 | Esquema 6. Orígenes 1–5 y rechazo de origen desconocido. [Ensayo de recuperación](20-6-ensayo-recuperacion.md) con dos grupos, dos pagos, dos PDF y traspaso cifrado de iPad Air a iPad mini simulados, incluido un intento con otro titular que no pudo importar. | Migrar una instalación anterior, interrumpir la app y recuperar una copia protegida en otro dispositivo con el titular correcto. |
| 18.4–5 | [Pago](../accessibility/evidence/20-7-pago.md) y [cantidad](../accessibility/evidence/20-7-cantidad.md). Botones de 68 × 58 pt y giro en el borrador de Jornada. Selector y revisión de conceptos sin recortes de título en las muestras AX 5. Formularios con filas de 548 × 74 pt en Jornada y posición estable al repetir la selección de tipo y documento. | Recorrido completo del perfil normal, ayudas, giro, teclado, multitarea y documentos en el hardware acordado. Cerrar los hallazgos aplicables. |
| 18.6 | Tres descripciones de permisos en ES/EN y recogida automática de Crashlytics desactivada en ambos paquetes. Pruebas de límites de demo y privacidad. | Observar permisos concedidos, restringidos y denegados, tráfico y registros con voz, datos fiscales ficticios y cierres. Auditar permisos de servicios y retención. |
| 18.7 | [Guía de práctica y recuperación](20-7-guia-fran.md). | Fran debe completarla en la versión candidata sin ayuda y distinguir pago, solicitud, emisión y copia. |
| 18.8 | Ambos productos de simulador conservan 1.0.0 (1). Borrador de novedades abajo. | Asignar identificador único a la entrega autorizada y registrar revisión Git, firma, entorno, migración y repetición de pruebas. |

Los prefijos de lanzamiento de demo, autenticación y clientes de prueba, y los nombres de las dos
composiciones de prueba buscadas, aparecen en la biblioteca de depuración de Develop y no aparecen en
el ejecutable ni en esa biblioteca de Production. Inspección parcial de cadenas en los productos de la app.
Los tests de configuración y resolución complementan este control. No se arrancó Production ni se obtuvo
un archivo Release. Sigue pendiente probar el artefacto de distribución sin perfiles de prueba.

## Integración que condiciona la entrega

1. **17.1–17.8.** Identificar qué se sincronizará del catálogo, saldos y movimientos, ventas y pagos,
   solicitudes, series y PDF. Los motores reales siguen inactivos. En entorno autorizado probar titular,
   rechazo de acceso ajeno, esquema inválido, cancelación al salir, concurrencia de inicio y reconexión,
   historial de errores y conflictos sin sobrescritura silenciosa. Medir apertura, búsqueda, ajuste, pago
   y apertura de PDF en frío y en caliente con volumen acordado. Registrar tiempos, bloqueos y memoria
   en iPad. Los tiempos de las pruebas automáticas no miden el rendimiento en el salón.
2. **17.9–17.11.** Repetir la preparación sintética sin duplicados. Seguir el [ensayo](20-4-ensayo-mostrador.md)
   con cortes antes y después de movimiento, pago, número y PDF. Conciliar cinco envases antes de vender,
   dos al terminar, dos pagos por 70,70 €, ticket y factura en sus series y pendientes de subida.
   [Reabrir y entregar el original](20-5-ensayo-documentos.md) y comprobar el último cambio recuperable.
3. Repetir por teclado y con los cuadernos de [catálogo](20-3a-ensayo-ipad.md) y [venta y factura](20-4a-ensayo-ipad.md).
   Medir acierto por campo, correcciones y tiempo. La captura del 27 de noviembre acredita iPadOS 27.2.1
   según Jesús. Confirmado iPad de 9.ª generación sin Apple Intelligence. Comprobar allí la vía manual,
   la recuperación del borrador y Mail. Medir el dictado asistido solo en otro equipo compatible.

## Novedades provisionales para una prueba interna

Inventario con saldo y PVP, ajuste de existencias y cobro sin ficha. Puedes revisar el pago antes de
registrarlo y guardar una solicitud de ticket o factura. El selector de pago muestra las opciones en filas
en todos los tamaños de texto. Puedes cambiar la cantidad con los botones de suma y resta. La prueba usa datos ficticios. No sirve todavía para emitir documentos reales,
recuperar una instalación perdida ni sustituir el procedimiento actual del salón.
