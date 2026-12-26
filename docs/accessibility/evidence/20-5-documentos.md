# 20.5 · Historial, documento original y correo a petición

**E.** Desarrollo local del 17 de diciembre de 2026. Xcode MCP 27.3, Develop en iPad Air de 11 pulgadas
M4 simulado con iPadOS 27.2. Alcance desde Historial hasta la frontera de
[Mail](13-11-native-mail-boundary.md). Se mantiene la [selección de documento](20-4-checkout.md).

**P.** Large claro vertical ES (0), XXX Large claro horizontal EN (1) y AX 5 oscuro vertical ES (2).
Previews con datos ficticios y plantilla provisional. El PDF se conserva en su idioma y tamaño de página.
La fecha respeta el día gregoriano GMT impreso en el PDF y el idioma del visor.
La interfaz que lo rodea escala con Dynamic Type. En AX 5 y apaisado es preciso desplazarse para leer
el documento completo. El detalle conserva la acción de consulta en la franja inferior. En la edición de
correo el foco puede desplazar el encabezado fuera de la captura. Revisar dirección e importe antes del envío.
En el ticket con subida pendiente se ofrece volver a consultar. En ausencia del original se ve un mensaje
de recuperación. La muestra de factura indica que el correo está desactivado. La preview de correo usa
un doble que cancela y ningún controlador real de Mail. Las imágenes no demuestran la navegación por las
páginas, el orden de lectura, la conectividad ni la entrega del correo.

**D.** Pendiente de prueba del equipo con Inspector y dispositivo antes de 20.7. Comprobar VoiceOver, Control
por voz, Control por botón, teclado completo, zoom y lectura de tablas del PDF, contraste normal e incrementado,
áreas de 44 × 44 pt, foco, anuncios, movimiento, orientación, RTL, ventanas y teclado en pantalla. El zoom
por sí solo no acredita accesibilidad del PDF. Con Mail configurado verificar edición, adjunto y retorno
en cada salida según [PLU-108](https://linear.app/plusprojects/issue/PLU-108). Incluir bloqueo, revocación y
cambio de aplicación en el [ensayo](../../progress/20-5-ensayo-documentos.md). Sin aplazamiento formal,
cierre integral ni entrega para uso real.

## Capturas locales de la sesión

| Vista y variante | Artefacto RenderPreview |
|---|---|
| invoice0 | `stored-invoice-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-205849.png` |
| mail0 | `manual-email-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-205852.png` |
| pending0 | `upload-pending-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-205854.png` |
| missing0 | `missing-document-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-204745.png` |
| history0 | `document-in-history-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-205054.png` |
| pdf0 | `original-pdf-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-204902.png` |
| invoice1 | `stored-invoice-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-205901.png` |
| mail1 | `manual-email-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-205904.png` |
| pending1 | `upload-pending-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-205907.png` |
| missing1 | `missing-document-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-204801.png` |
| history1 | `document-in-history-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-205101.png` |
| pdf1 | `original-pdf-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-204908.png` |
| invoice2 | `stored-invoice-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-205913.png` |
| mail2 | `manual-email-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-205916.png` |
| pending2 | `upload-pending-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-205919.png` |
| missing2 | `missing-document-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-204816.png` |
| history2 | `document-in-history-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-205110.png` |
| pdf2 | `original-pdf-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-204915.png` |

## Registro del flujo

| ID | Aplicabilidad | Justificación | Resultado | Método y artefacto | Dispositivo/iOS/configuración/fecha | Hallazgo y disposición | Revisor |
|---|---|---|---|---|---|---|---|
| 1.1.1 | Aplicable | El sobre acompaña texto. Comprobar alternativas del contenido gráfico y logotipo en PDF. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.2.1 | N/A | No se reproduce audio ni vídeo. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.2.2 | N/A | Sin vídeo pregrabado. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.2.3 | N/A | Sin vídeo con información visual. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.2.4 | N/A | No se emite contenido audiovisual en directo. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.2.5 | N/A | Sin vídeo pregrabado. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.3.1 | Aplicable | Jerarquía de encabezados del detalle y visor. Comprobar estructura y lectura de la tabla del PDF. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.3.2 | Aplicable | Recorrer detalle, documento, disponibilidad, destinatario y páginas del adjunto. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.3.3 | Aplicable | La copia pendiente, el documento de muestra y los errores se explican con texto. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.3.4 | Aplicable | Giro y multitarea con PDF, teclado y presentación de Mail. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 1.3.5 | Condicional | Dirección de un tercero bajo petición. Probar teclado y evitar sugerir correo propio. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.4.1 | Aplicable | Texto de estado para consulta, anulación, subida y resultado de Mail. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 1.4.2 | N/A | Sin reproducción automática de audio. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.4.3 | Aplicable | Medir texto y botones en cuatro apariencias, también en el contenido fijo del PDF. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.4.4 | Aplicable | Verificar reflujo de cabecera e instrucciones en AX 5. El PDF conserva formato de página y necesita zoom. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 1.4.5 | Condicional | Revisar el contenido de la plantilla y las alternativas de texto del archivo generado. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.4.10 | Aplicable | Comprobar desplazamiento de la hoja, zoom y acceso a acciones con teclado en ventana estrecha. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 1.4.11 | Aplicable | Medir controles de edición, foco y botones en ambas apariencias. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.4.12 | N/A | SwiftUI nativo sin marcado que permita ajustar el espaciado. Revisar 1.4.4 y 1.4.10. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.4.13 | Condicional | Comprobar ayudas nativas del puntero sobre herramientas. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.1.1 | Aplicable | Probar con teclado consulta, edición, zoom, lectura, Mail y vuelta al documento. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.1.2 | Aplicable | Probar salida del visor, campo de correo y compositor nativo sin atrapar el foco. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.1.4 | N/A | Sin atajos propios de una letra. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 2.2.1 | N/A | La lectura y composición no imponen temporizadores propios. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 2.2.2 | Condicional | Comprobar el indicador de carga y las transiciones con Reducir movimiento. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.3.1 | Aplicable | Sin animaciones de destello añadidas. Verificar transiciones al abrir. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.1 | Condicional | Probar salto entre barra y contenido en iPad. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.2 | Aplicable | Distinguir detalle, documento original, familia y asunto en Mail. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 2.4.3 | Aplicable | Comprobar retorno desde Mail y visor, entrada al campo de dirección y errores. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.4 | Aplicable | Diferenciar consultar documento, volver a consultar, preparar correo y abrir Mail. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 2.4.5 | Condicional | Comprobar entrada y reentrada desde Historial. No hay un índice de documentos separado. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.6 | Aplicable | Leer familia, número, disponibilidad, dirección, adjunto y avisos. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 2.4.7 | Aplicable | Comprobar indicador de foco en controles nativos. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.11 | Aplicable | Verificar foco y desplazamiento hasta el destinatario con teclado y multitarea. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.5.1 | Aplicable | Acciones simples en SwiftUI. Comprobar alternativa accesible al zoom con gesto en PDFKit. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.5.2 | Aplicable | Cancelar antes de soltar en consultar, abrir Mail y descartar dirección. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.5.3 | Aplicable | Contrastar etiqueta y orden por Control por voz en ambos idiomas. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.5.4 | N/A | Sin activación por movimiento del dispositivo. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 2.5.7 | Condicional | Comprobar páginas, desplazamiento y zoom sin arrastre en PDFKit y Mail. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.5.8 | Aplicable | Medir áreas efectivas de 44 × 44 pt en los nuevos controles. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 3.1.1 | Aplicable | Catálogo ES/EN validado. Revisar pronunciación en dispositivo. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 3.1.2 | Condicional | Verificar lectura de numeración, fechas, correo, conceptos de marcas y PDF en idioma de origen. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.1 | Aplicable | Recibir foco no abre Mail ni descarta el original. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.2 | Aplicable | Escribir la dirección no presenta Mail ni envía. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.3 | Aplicable | Historial mantiene su detalle de venta y regreso desde la hoja de consulta. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.4 | Aplicable | Separar consulta, conservación, composición y envío manual. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.6 | Condicional | Si hay ayuda del sistema, comprobar ubicación estable. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.3.1 | Aplicable | Distinguir documento ausente, denegación, dirección inválida y error del compositor. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.3.2 | Aplicable | Explicar a quién escribir, qué campo se conserva y qué revisar antes de enviar. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 3.3.3 | Aplicable | Probar corrección de dirección y reintento tras cancelación o Mail no disponible. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 3.3.4 | Aplicable | Comprobar documento y dirección antes de decidir en Mail. Sin envío al consultar. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.3.7 | Condicional | Recuperar el mismo PDF y mantener la dirección solo durante una corrección o reintento. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.3.8 | N/A | El recorrido comienza con sesión autorizada. Sin reto nuevo de autenticación en estas pantallas. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 4.1.2 | Aplicable | Verificar botones, campo de dirección, visor, estados del sistema y controles de Mail. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 4.1.3 | Aplicable | Comprobar anuncios y foco tras lectura, errores, cancelación, guardado y cola de Mail. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
