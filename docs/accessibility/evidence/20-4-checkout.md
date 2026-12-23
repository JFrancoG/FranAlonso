# 20.4 · Cobrar y preparar documentos sin ficha

**E.** Desarrollo local del 17 de diciembre de 2026. Xcode MCP 27.3 con esquema Develop, simulador de
iPad Air M4 de 11 pulgadas en iPadOS 27.2 y datos sintéticos. Se mantienen los recorridos de
[Jornada](11-5-workday-screens.md), [selector](11-6-sale-service-selector.md),
[aviso de stock](12-4-sale-stock-confirmation.md) y [factura](13-5-billing-selection-form.md).

**P.** Variantes de Xcode Large vertical clara ES (0), XXX Large horizontal clara EN (1) y AX 5 vertical
oscura ES (2). Las muestras conservan nombres de catálogo y destinatario ficticios al cambiar el idioma.
El estado vacío se capturó en modo interactivo para esperar la lectura inicial. La lista muestra Nueva venta y los importes separados por estado. En la venta se ve arriba el total y la
acción que corresponde, incluso en AX 5. La revisión de tarjeta muestra el efecto sobre stock, el aviso
del terminal y las dos acciones. En AX 5 el segundo grupo y los detalles de venta o destinatario requieren
desplazamiento. La solicitud guardada explica la emisión pendiente sin ofrecer generación. Las capturas
no demuestran el final de cada desplazamiento, la lectura del total por VoiceOver ni el manejo con teclado.

**D.** Pendiente de verificar en el iPad y en multitarea con Jesús tras estabilizar el recorrido y antes
de 20.7. Probar Inspector, VoiceOver, Control por voz, Control por botón y teclado completo. Comprobar
retorno de foco en cancelación, stock insuficiente, cambio tras pagar, primera validación fiscal y recuperación.
Medir áreas efectivas, reflujo, contraste normal e incrementado en ambas apariencias, RTL y preferencias.
Reutilizar [PLU-77](https://linear.app/plusprojects/issue/PLU-77), [PLU-79](https://linear.app/plusprojects/issue/PLU-79),
[PLU-91](https://linear.app/plusprojects/issue/PLU-91) y [PLU-101](https://linear.app/plusprojects/issue/PLU-101)
para sus superficies anteriores. No se ha registrado un aplazamiento formal de la superficie nueva ni se
acredita el cierre de demo o la accesibilidad integral.

**Tras la primera revisión.** En claro, antes del ajuste, el pie de la lista llegaba a 3,47 a 1
y sus encabezados a 3,82 a 1. Las muestras list0, payment0 y paid0 regeneradas muestran tinta
`#1C1C1E` sobre fondo `#F2F2F7` en los textos corregidos, relación sRGB de 15,25 a 1 para ese par.
Quedan por medir los restantes controles y apariencias. Se revisó el error de guardado en failure0–2,
incluido el mensaje persistente de recuperación con datos conservados. Tras un pago confirmado de respuesta
incierta la acción identifica el reintento. Falta probar en dispositivo el cambio dinámico de etiqueta y
el anuncio. Las capturas AX 5 de lista y venta se repitieron en modo interactivo tras un fallo de la
instrumentación de la preview estática.

## Capturas locales de la sesión

Artefactos temporales de Xcode en `ActionArtifacts/default/RenderPreview`, fuera de Git.

| Muestra | Artefacto |
|---|---|
| empty0 | `empty-checkout-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-194616.png` |
| list0 | `counter-sales-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-194545.png` |
| review0 | `counter-card-review-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-193301.png` |
| payment0 | `counter-payment-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-194517.png` |
| paid0 | `counter-paid-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-194517.png` |
| invoice0 | `counter-invoice-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-194445.png` |
| saved0 | `counter-saved-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-194445.png` |
| failure0 | `counter-save-failure-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-194444.png` |
| empty1 | `empty-checkout-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-194623.png` |
| list1 | `counter-sales-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-194551.png` |
| review1 | `counter-card-review-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-193409.png` |
| payment1 | `counter-payment-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-194523.png` |
| paid1 | `counter-paid-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-194523.png` |
| invoice1 | `counter-invoice-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-194451.png` |
| saved1 | `counter-saved-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-194451.png` |
| failure1 | `counter-save-failure-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-194450.png` |
| empty2 | `empty-checkout-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-194630.png` |
| list2 | `counter-sales-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-194703.png` |
| review2 | `counter-card-review-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-193419.png` |
| payment2 | `counter-payment-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-194655.png` |
| paid2 | `counter-paid-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-194658.png` |
| invoice2 | `counter-invoice-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-194457.png` |
| saved2 | `counter-saved-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-194457.png` |
| failure2 | `counter-save-failure-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-194456.png` |

## Registro del flujo

| ID | Aplicabilidad | Justificación | Resultado | Método y artefacto | Dispositivo/iOS/configuración/fecha | Hallazgo y disposición | Revisor |
|---|---|---|---|---|---|---|---|
| 1.1.1 | Aplicable | El símbolo de suma tiene etiqueta de nueva venta. Verificar los iconos de alerta y edición. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.2.1 | N/A | No se reproduce audio ni vídeo. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.2.2 | N/A | Sin vídeo pregrabado. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.2.3 | N/A | Sin vídeo con información visual. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.2.4 | N/A | No se emite contenido audiovisual en directo. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.2.5 | N/A | Sin vídeo pregrabado. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.3.1 | Aplicable | Secciones, cabecera de estado y controles nativos. Verificar jerarquía. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.3.2 | Aplicable | Recorrer grupo, venta, líneas, revisión, total, método, confirmación y documento. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.3.3 | Aplicable | Pago, aviso y estado de documento se identifican con texto. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.3.4 | Aplicable | Revisar giro y multitarea con venta, confirmación y destinatario. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 1.3.5 | Condicional | Destinatario de la operación. Comprobar teclado y propósito de cada campo sin precargar la ficha. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.4.1 | Aplicable | Pendientes y pagadas se distinguen con títulos. Los avisos explican el efecto en stock. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.4.2 | N/A | Sin reproducción automática de audio. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.4.3 | Aplicable | Pie y títulos corregidos tras contraste insuficiente. Medición parcial en claro, faltan las cuatro apariencias completas. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 1.4.4 | Aplicable | Comprobar nombre de concepto, unidades, total y campos fiscales en tamaños ampliados. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 1.4.5 | N/A | Sin imágenes que sustituyan texto. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.4.10 | Aplicable | Comprobar desplazamiento de la hoja y acceso a los botones en ventanas estrechas. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 1.4.11 | Aplicable | Medir botones, selector de método, iconos y foco. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.4.12 | N/A | SwiftUI nativo sin marcado que permita ajustar el espaciado. Revisar 1.4.4 y 1.4.10. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.4.13 | Condicional | Comprobar ayudas nativas del puntero sobre herramientas. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.1.1 | Aplicable | Probar teclado al editar, revisar pago, cancelarlo, elegir documento y guardar la solicitud. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.1.2 | Aplicable | Probar salida de la hoja con teclado y retorno a la edición sin pérdida. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.1.4 | N/A | Sin atajos propios de una letra. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 2.2.1 | N/A | El flujo manual de venta no introduce límites de tiempo. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 2.2.2 | Condicional | Indicador de carga y refresco de ventas. Verificar Reducir movimiento y lectura estable. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.3.1 | Aplicable | Sin animaciones de destello añadidas. Verificar transiciones al abrir. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.1 | Condicional | Probar salto entre barra y contenido en iPad. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.2 | Aplicable | Comprobar títulos de hoja y correspondencia con el formulario origen. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.3 | Aplicable | Verificar retorno al revisar pago, cambio a seleccionar documento y vuelta a la venta o alta. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.4 | Aplicable | Comprobar el propósito de abrir una venta por su grupo, importe, conceptos y fecha. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.5 | Condicional | Cobrar es una pestaña. El formulario es un paso del recorrido. Verificar reentrada desde el listado. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.6 | Aplicable | Leer grupos de ventas, método de pago, aviso de terminal y datos de factura. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 2.4.7 | Aplicable | Comprobar indicador de foco en controles nativos. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.11 | Aplicable | Verificar foco visible al volver a Cobrar y al corregir la factura con teclado en multitarea. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.5.1 | Aplicable | Acciones simples de lista, selector, incremento y confirmación. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.5.2 | Aplicable | Comprobar cancelación antes de soltar en revisión de pago y guardado de solicitud. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.5.3 | Aplicable | Contrastar etiqueta y orden por Control por voz en ambos idiomas. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 2.5.4 | N/A | Sin activación por movimiento del dispositivo. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 2.5.7 | N/A | Sin acciones que exijan arrastrar. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 2.5.8 | Aplicable | Medir áreas efectivas de 44 × 44 pt en los nuevos controles. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 3.1.1 | Aplicable | Catálogo ES/EN validado. Revisar pronunciación en dispositivo. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 3.1.2 | Condicional | Probar marcas extranjeras y locuciones de precios y unidades. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.1 | Aplicable | El foco en la venta, el método o el tipo de documento no registra un pago. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.2 | Aplicable | Elegir método o tipo documental no confirma el pago ni guarda la solicitud. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.3 | Aplicable | La pestaña Cobrar reúne ventas en distintas etapas y permite volver desde cada detalle. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.4 | Aplicable | Confirmar acciones distintas para pagar y guardar un documento. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.6 | Condicional | Si hay ayuda del sistema, comprobar ubicación estable. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.3.1 | Aplicable | Comprobar advertencias, error de lectura y marcado del primer dato fiscal requerido. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 3.3.2 | Aplicable | Indicar método, disponibilidad de emisión, alcance del destinatario y límite de edición. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.3.3 | Aplicable | Comprobar reintento tras cancelación, cambio de método y corrección del código postal. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 3.3.4 | Aplicable | Revisar conceptos, cantidades, precios y método. Confirmación previa al pago y revisión antes de guardar la solicitud. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.3.7 | Condicional | Comprobar recuperación de solicitud sin reintroducir datos ni repetir el pago. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.3.8 | N/A | El recorrido comienza con sesión autorizada. Sin reto nuevo de autenticación en estas pantallas. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 4.1.2 | Aplicable | Comprobar nombres de botones, valor del método, cantidad, campos y estado habilitado. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 4.1.3 | Aplicable | Comprobar anuncios al pagar, guardar una solicitud, detectar un campo vacío y reabrir el documento. | Limitado | Código y previews P | E | Validar en D | Equipo |
