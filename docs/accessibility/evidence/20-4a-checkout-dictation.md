# 20.4a · Dictado de venta y factura

**E.** Desarrollo local del 17 de diciembre de 2026. Xcode MCP 27.3 en Develop, iPad Air de 11 pulgadas
M4 simulado con iPadOS 27.2. Se conserva la [captura y revisión común](20-3a-dictation.md) y el
[flujo manual de cobro](20-4-checkout.md). Sin datos personales, transcripción ni permisos reales.

**P.** Variantes de Xcode Large vertical clara ES (0), XXX Large horizontal clara EN (1) y AX 5 vertical
oscura ES (2). Los nombres y valores de prueba se conservan al cambiar el idioma de la interfaz.
El selector y el formulario de factura muestran el acceso en el borde inferior. Las hojas empiezan sin
selecciones. Se muestran cantidades y variante en venta y los seis campos del destinatario en factura, con
el cero inicial de 01001. En la búsqueda, la referencia elegida se distingue por texto de la que aún requiere
elección. Con tamaños altos hay que desplazar para alcanzar los últimos datos y las acciones. En AX 5 se ve
completa la cabecera de revisión fiscal. Ciudad, provincia y la acción final quedan fuera de la captura.
La vista de catálogo vacío permite recargar o descartar sin presentar controles de edición. Comprobar
el desplazamiento y la lectura al cambiar de estado. Los botones inactivos son tenues en oscuro. Las capturas no demuestran
interacción, precisión, retorno de foco ni legibilidad con todos los ajustes.

**D.** Pendiente de ensayo del equipo en iPad antes de 20.7. Probar Inspector, VoiceOver durante la escucha
y la lectura de cifras, Control por voz, Control por botón, teclado completo, multitarea, reflujo, áreas de
44 × 44 pt, foco, contraste normal e incrementado, RTL y preferencias del sistema. Verificar primer permiso,
interrupción, cierre, pérdida de catálogo y reintento. [Ensayo](../../progress/20-4a-ensayo-ipad.md).
Siguen pendientes las verificaciones de selección y factura del recorrido manual. Sin cierre de demo ni
aplazamiento formal de accesibilidad.

## Capturas locales de la sesión

| Vista y variante | Artefacto RenderPreview |
|---|---|
| lines0 | `sale-review-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-200628.png` |
| fiscal0 | `invoice-review-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-200630.png` |
| review0 | `match-concepts-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-201544.png` |
| picker0 | `counter-selector-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-201005.png` |
| billing0 | `counter-invoice-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-200733.png` |
| empty0 | `empty-catalogue-during-review-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-201547.png` |
| lines1 | `sale-review-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-200639.png` |
| fiscal1 | `invoice-review-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-200641.png` |
| review1 | `match-concepts-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-201553.png` |
| picker1 | `counter-selector-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-201013.png` |
| billing1 | `counter-invoice-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-200741.png` |
| empty1 | `empty-catalogue-during-review-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-201556.png` |
| lines2 | `sale-review-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-200648.png` |
| fiscal2 | `invoice-review-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-200650.png` |
| review2 | `match-concepts-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-201602.png` |
| picker2 | `counter-selector-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-201019.png` |
| billing2 | `counter-invoice-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-200747.png` |
| empty2 | `empty-catalogue-during-review-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-201605.png` |

## Registro del flujo

| ID | Aplicabilidad | Justificación | Resultado | Método y artefacto | Dispositivo/iOS/configuración/fecha | Hallazgo y disposición | Revisor |
|---|---|---|---|---|---|---|---|
| 1.1.1 | Aplicable | El micrófono y los símbolos de estado acompañan texto. Cierre con etiqueta propia. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.2.1 | N/A | Entrada de voz transitoria, sin audio pregrabado ni reproducción. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.2.2 | N/A | Sin vídeo pregrabado. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.2.3 | N/A | Sin vídeo con información visual. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.2.4 | N/A | No se emite contenido audiovisual en directo. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.2.5 | N/A | Sin vídeo pregrabado. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.3.1 | Aplicable | Secciones, cabecera de estado y controles nativos. Verificar jerarquía. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.3.2 | Aplicable | Recorrer revisión, cantidad, búsqueda, coincidencias y acción final en orden lógico. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.3.3 | Aplicable | Parada, confirmación y error se identifican con texto. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.3.4 | Aplicable | Revisar giro y multitarea con dictado, pérdida de actividad y vuelta al teclado. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 1.3.5 | Aplicable | Revisar etiquetas y propósito de datos de destinatario y teclado. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.4.1 | Aplicable | Texto e interruptores indican escucha, selección y fallo sin depender del color. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.4.2 | N/A | Sin reproducción automática de audio. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.4.3 | Aplicable | Medir texto principal y secundario en Light y Dark con contraste normal e incrementado. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.4.4 | Aplicable | Comprobar el nombre largo, importe, campos fiscales y acción en tamaños ampliados. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 1.4.5 | N/A | Sin imágenes que sustituyan texto. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.4.10 | Aplicable | Comprobar desplazamiento de la hoja y acceso a los botones en ventanas estrechas. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 1.4.11 | Aplicable | Medir interruptores, controles de cantidad, foco y estados de elección. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.4.12 | N/A | SwiftUI nativo sin marcado que permita ajustar el espaciado. Revisar 1.4.4 y 1.4.10. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.4.13 | Condicional | Comprobar ayudas nativas del puntero sobre herramientas. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.1.1 | Aplicable | Probar con teclado la selección parcial, cambio de referencia, búsqueda, ajuste y descarte. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.1.2 | Aplicable | Probar salida de la hoja con teclado y retorno a la edición sin pérdida. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.1.4 | N/A | Sin atajos propios de una letra. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 2.2.1 | Condicional | La captura acotada dura 20 segundos por privacidad. Repetir y verificar alternativa sin tiempo por teclado. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.2.2 | Condicional | Duración de escucha visible, con parada o cierre. Verificar con Reducir movimiento. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.3.1 | Aplicable | Sin animaciones de destello añadidas. Verificar transiciones al abrir. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.1 | Condicional | Probar salto entre barra y contenido en iPad. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.2 | Aplicable | Comprobar títulos de hoja y correspondencia con el formulario origen. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.3 | Aplicable | Verificar retorno al cancelar, al pasar de la hoja a las referencias y al copiar campos de factura. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.4 | Aplicable | Distinguir selección de campos, referencia, incorporación a venta y guardado de solicitud. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.5 | Condicional | El dictado es un paso dentro de cada formulario. Probar acceso desde sus entradas. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.6 | Aplicable | Leer propósito de permisos, controles de escucha y campos propuestos. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 2.4.7 | Aplicable | Comprobar indicador de foco en controles nativos. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.11 | Aplicable | Verificar foco visible en la hoja y al volver a la franja inferior Dictar campos, con teclado y multitarea. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.5.1 | Aplicable | Botones, interruptores y control de cantidad con pulsación simple. El teclado sigue disponible. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.5.2 | Aplicable | Probar cancelación antes de soltar en escucha, parada y copia. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.5.3 | Aplicable | Contrastar etiqueta y orden por Control por voz en ambos idiomas. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 2.5.4 | N/A | Sin activación por movimiento del dispositivo. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 2.5.7 | N/A | Sin acciones que exijan arrastrar. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 2.5.8 | Aplicable | Medir áreas efectivas de 44 × 44 pt en los nuevos controles. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 3.1.1 | Aplicable | Catálogo ES/EN validado. Revisar pronunciación en dispositivo. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 3.1.2 | Condicional | Probar marcas, precios, lectura de NIF y CP carácter a carácter y pronunciación de las unidades. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.1 | Aplicable | El foco y la apertura de la hoja no activan el micrófono. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.2 | Aplicable | Elegir campos no copia ni guarda. Pulsar para aplicar y después guardar en el formulario. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.3 | Aplicable | Mismo botón y hoja en los formularios editables. No se piden datos de destinatario en ticket. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.4 | Aplicable | Revisión de campos y elección explícita de catálogo antes de añadir a la venta. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.6 | Condicional | Si hay ayuda del sistema, comprobar ubicación estable. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.3.1 | Aplicable | Distinguir falta de permiso, interpretación dudosa, variantes idénticas y oferta caducada. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 3.3.2 | Aplicable | Indicaciones de privacidad, tiempo y ejemplos específicos por formulario. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.3.3 | Aplicable | Verificar reintento, corrección por teclado y retorno a factura o venta. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 3.3.4 | Aplicable | Revisar referencias, cantidades y PVP antes de añadir. Comprobar datos antes del guardado explícito. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.3.7 | Condicional | Conservar campos omitidos al dictar por partes y líneas previas al descartar una selección. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.3.8 | N/A | Sin autenticación en el dictado. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 4.1.2 | Aplicable | Comprobar valor de cantidad, interruptores de datos, coincidencias y estado de cada botón. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 4.1.3 | Aplicable | Oír revisión, selección, referencia caducada y fallo de guardado. Comprobar que VoiceOver no interfiere con la captura. | Limitado | Código y previews P | E | Validar en D | Equipo |
