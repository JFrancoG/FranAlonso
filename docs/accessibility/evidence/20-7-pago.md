# 20.7 · Método de pago y títulos de venta

## 26 de diciembre de 2026 · Práctica de venta, retirada y solicitud

Evidencia funcional parcial del [recorrido de caja](../../progress/20-7-calidad-candidato.md) en Develop.
La primera sesión detectó «Retirar servicio» para un producto y «Seleccionar documento» después de guardar.
En la segunda ya se leyó «Retirar línea de Champú Brisa 250 ml» en la jerarquía (02_51_00_011, 90 × 44 pt).
Tras cancelar, se pudo pagar la misma línea y reabrir el ticket desde «Preparar o consultar documento»
sin repetir la solicitud. El selector aún decía «Servicios». La cabecera mixta y los ajustes posteriores
de contraste y texto se revisaron en código y previews, sin repetir la interacción.

RenderPreview de Xcode MCP del 26 de diciembre, iPad mini A20 Pro simulado con iPadOS 27.2.
Hora local de cada PNG. Large vertical ES claro estándar, XXX Large horizontal EN oscuro y AX 5
vertical ES claro, ambos con contraste aumentado. Nombres de muestra y región independientes del idioma.

| Vista y estado | Large | XXX Large | AX 5 |
|---|---|---|---|
| Selector mixto | 030014 | 030019 | 030025 |
| Línea editable | 030039 | 030044 | 030049 |
| Pago registrado en mostrador | 030128 | 030133 | 030139 |
| Importes | 030153 | 030158 | 030203 |
| Descuento global | 030215 | 030221 | 030226 |
| En curso, vista integrada | 030240 | 030246 | 030252 |
| Historial, venta cerrada | 030718 | 030722 | 030727 |
| Historial, venta anulada | 030728 | 030733 | 030738 |
| Catálogo vacío | 030332 | 030338 | 030343 |
| Error de catálogo | 030344 | 030349 | 030355 |
| Error al añadir | 030359 | 030404 | 030410 |
| Porcentaje global inválido | 025836 | 025842 | 025848 |

| Criterios | Estado | Evidencia y límite |
|---|---|---|
| 1.3.1, 1.3.2, 2.4.6, 2.5.3, 4.1.2 | Limitado | El catálogo admite servicios y productos. El nombre accesible de retirada incluye el texto visible y el concepto. Se conserva el rol destructivo. Verificar orden, lectura de importes y activación por voz. |
| 1.4.3 | Limitado | Se corrigieron cinco muestras claras bajo 4,5 a 1. Medidas puntuales abajo. Falta comprobar el resto de estados, fondos y preferencias en dispositivo. |
| 1.4.4, 1.4.10, 2.4.11, 2.5.8 | Limitado | En AX 5 el acceso al documento ocupa dos líneas. En la hoja hay que desplazarse entre acciones de línea y pago. Verificar scroll efectivo, foco visible, tamaños táctiles y ventana estrecha con ayudas. |
| 3.3.1, 3.3.4 | Limitado | 101 % muestra el intervalo válido. La revisión de pago distingue efectivo y tarjeta. Cancelar mantiene el saldo. El guardado de solicitud es independiente. Comprobar comprensión y recuperación sin ayuda. |
| 4.1.3 | Pendiente | Verificar anuncios de alta, reintento, retirada, confirmación y retorno al mismo control con lector. Las jerarquías del simulador no demuestran locuciones. |

Contraste aproximado de píxeles de texto sobre fondo local, sin escalar los PNG, con conversión BMP
mediante sips y luminancia relativa sRGB. Orden de las muestras como en la tabla. No se promedian
los bordes suavizados. Se compara el píxel de mayor contraste dentro del rótulo y el fondo dominante.

- Selector 025311, 3,87 a 1. Tras pasar a textPrimary, 18,25 / 21,00 / 17,67 a 1.
- Retirar línea 025340, 3,76 a 1. Tras aplicar errorInk al texto, 7,29 / 8,11 / 10,71 a 1.
  Píxeles #AE1106 sobre blanco, #FFA39F sobre #242426 y #800909 sobre blanco.
- Cabeceras de descuento global e importes en la venta pagada 025609, 4,10 y 3,77 a 1.
  Con textPrimary en las secciones aisladas, 18,71 / 21,00 / 17,67 y 18,25 / 21,00 / 17,67 a 1.
  En AX 5 el total queda al borde inferior. Pendiente comprobar el desplazamiento hasta el final.

- En la venta cerrada, el rótulo «Servicios» de 030306 solo alcanzaba 3,67 a 1.
  Tras reutilizar «Servicios y productos» con textPrimary, 17,52 / 21,00 / 17,67 a 1.

La revisión POST identificó un marco de 74 × 36 pt para «Cerrar» en la hoja de Documento
(02_51_52_411). El marco de la jerarquía no determina por sí solo el área operable.
Para 2.5.8 queda medir en Inspector y por toque si alcanza los 44 × 44 pt del proyecto
y corregir si procede. Comprobar también el retorno del foco al acceso al documento.
En [la comprobación posterior de Documento](13-5-billing-selection-form.md) se añadió el mínimo
al contenido. El marco de la barra sigue midiendo 36 pt en la jerarquía. El centro responde.
La comprobación completa de 2.5.8 continúa pendiente.

Deuda de [jornada](11-5-workday-screens.md) PLU-77, [selector](11-6-sale-service-selector.md) PLU-79,
[descuentos](11-7-sale-line-discounts.md) PLU-81,
[historial](11-9-sales-history.md) PLU-84 y [pago](https://linear.app/plusprojects/issue/PLU-91).
Responsable, equipo iOS. Tras el feedback de Fran y la estabilización, antes del primer candidato real,
completar Inspector, VoiceOver, teclado completo, Control por voz y por botón, RTL, ventanas y preferencias
en el iPad físico. Se mantienen los pendientes de las matrices de origen. Sin cierre integral.

## 26 de diciembre de 2026 · 20.4 · Desglose antes de confirmar el pago

Actualización por impacto del [editor de descuentos](11-7-sale-line-discounts.md).
Xcode MCP Develop en iPad mini A20 Pro simulado 27.2. SaleStockConfirmationView, preview 3,
Discounted payment. RenderPreview 003624 Large claro ES vertical, 003631 XXX Large oscuro EN apaisado
y 003637 AX 5 claro ES vertical del 26 de diciembre. Contraste aumentado en las dos últimas.
Tras el POST técnico se repitieron los tres tamaños, 005507 / 005513 / 005519. El indicador
que habilita el desglose se obtiene una vez al preparar la revisión. Mismos importes visibles.

| Criterios afectados | Resultado parcial | Evidencia y siguiente comprobación |
|---|---|---|
| 1.3.1, 1.3.2, 4.1.2 | Limitado | Cantidad, nombre, PVP, descuentos, importe final y efecto en existencias agrupados por concepto. Verificar con VoiceOver orden, pausas, cifras y nombres repetidos. |
| 1.4.4, 1.4.10, 2.4.11 | Limitado | Nombre largo en varias líneas y resumen vertical en ScrollView. XXX Large y AX 5 muestran solo parte del contenido. Verificar desplazamiento y foco hasta método y acciones. |
| 3.3.4 | Limitado | Large muestra 24,20 € de partida, 2,42 € de línea y 4,36 € globales. Descuento total de 6,78 €, pago de 17,42 € con tarjeta, aviso del terminal, continuar y cancelar. Revisar varios productos y aviso de stock en equipo físico. |

[PLU-91](https://linear.app/plusprojects/issue/PLU-91) · Equipo iOS, tras estabilizar el flujo con Fran
y antes del primer candidato de uso real. Pendientes las pruebas D de la matriz inferior, incluidos
Inspector, teclado, Control por voz, Control por botón, medidas de contraste y objetivos en ambas apariencias.
Este suplemento conserva los resultados anteriores y no acredita cierre integral.

## Método y títulos

Revisión de desarrollo del 17 de diciembre de 2026. Afecta a SaleDraftScreen y SaleWorkflowSection.
[PLU-91](https://linear.app/plusprojects/issue/PLU-91) sigue pendiente de validación integral.
Complementa [12.4](12-4-sale-stock-confirmation.md) y [20.4](20-4-checkout.md). Se mantienen los
registros históricos, incluidos los que arrastran este defecto al entrar en facturación.
El propietario de la validación es el equipo iOS antes del primer candidato de uso real.
El resto del recorrido está en el [inventario de QA](../../progress/20-7-calidad-candidato.md).

- **E y P** · Xcode MCP 27.3, previews interactivas con datos de prueba. Simuladores 27.2.
  iPad Air M4 de 11 pulgadas a pantalla completa e iPhone 17e vertical. 0 indica Large claro ES vertical,
  1 XXX Large claro EN apaisado en iPad y vertical en iPhone, 2 AX 5 oscuro vertical. Contraste aumentado
  en phoneEN, estándar en las demás. EN cambia el idioma, sin establecer una región monetaria distinta.
- **T** · CounterCheckoutTests verifica retirada de la elección, rechazo de revisión sin método, bloqueo
  del cambio mientras se revisa, cancelación e invalidez de una confirmación obsoleta. La venta no cambia.
- **D** · Repetir con Inspector, VoiceOver, teclado externo, Control por voz y Control por botón en equipos
  acordados. Comprobar foco y anuncios al cambiar tamaño con tarjeta elegida, salir y volver, desplazarse
  hasta revisar, cancelar y volver a elegir. Medir contraste claro y oscuro, normal y aumentado, y áreas
  táctiles. Probar movimiento y transparencia reducidos, negrita, ventanas estrechas y dirección RTL.
  Repetir tras cambios de contenido y antes de aceptar la build. No hay conformidad integral.

## Observaciones

En phoneBeforeworkflow2 se recortaba la opción sin elegir y en phoneBeforelegacy2 el título del detalle.
En iPad ancho se leían. Tras el cambio, workflow muestra las tres filas completas en AX 5, incluso en
iPhone. A tamaño normal se usan las mismas filas.
La revisión independiente identificó que el marcador anterior no explicaba la retirada de la elección.
La fila sin valor indica ahora Sin método de pago o No payment method selected. En iPad, empty y payment distinguen la
marca de selección y el estado de Revisar pago. En iPhone AX 5 parte del formulario queda más abajo,
fuera de la captura inicial. Falta validar el desplazamiento y el cambio en vivo con ayudas.

En una iteración intermedia del borrador integrado la barra compacta recortaba el título entre Cerrar y
Descartar. Con el rótulo localizado Borrador o Draft se ven las tres etiquetas en las muestras finales.
En legacy cabe Detalle operativo. El mostrador conserva Venta. paid muestra un pago registrado y la
continuación documental, sin volver a elegir método.

## R · Muestra táctil en la demo

El menú inicial exponía 38 pt por opción. Con las filas, en el simulador iPad Air M4 de 11 pulgadas
27.2 en español, las tres opciones y Registrar pago exponen marcos de 548 × 74 pt tanto en vertical
como en horizontal. Cada opción respondió en dos puntos separados 44 pt en vertical a ambos lados
del centro. El botón estaba inactivo sin elección y activo con efectivo y tarjeta. Al girar y volver
se mantuvo la tarjeta. Retirar la elección deshabilitó la acción. Tras cerrar, la venta seguía pendiente.
Se probó el desplazamiento del detalle. No se pulsó Registrar pago. El marco nativo de Cerrar mide
74 × 36 pt. Pendiente comprobar su superficie efectiva y la de cada control con ayudas y en dispositivo.
Las medidas parciales no acreditan toda la matriz de 44 × 44 pt ni las excepciones de 2.5.8.

En DeviceInteractionSynthesize, archivos Fran QA Selector- con sufijos -hierarchy.txt y -screenshot.png.
Detalle 21_45_50_465, inicial 21_45_54_572, efectivo 21_46_00_424 y 21_46_12_240, tarjeta 21_46_04_474
y 21_46_16_495, retirada 21_46_08_468 y 21_46_31_588, giro 21_46_20_878 y 21_46_26_041, cierre
21_46_35_485. Muestra de Jornada con datos sintéticos. En el mostrador se revisa el pago en un paso
específico. Esa interacción sigue pendiente en dispositivo.

La muestra Fran QA Selector corresponde al diseño por filas anterior al cambio de texto. En la nueva
comprobación Fran QA Method, detalle 21_56_06_376, inicial 21_56_10_137, tarjeta 21_56_14_657,
retirada 21_56_18_646 y cierre 21_56_24_031, se lee Sin método de pago completo y seleccionado al inicio.
Tarjeta activa el botón. Volver a Sin método de pago lo desactiva y la venta sigue pendiente al cerrar.
Se mantienen las filas de 548 × 74 pt. El giro se probó antes del cambio de texto.

## Artefactos de preview

Copias de trabajo en la carpeta local FranAlonso-20.7, fuera de Git. La primera columna identifica
también el archivo de la copia sin extensión. Los originales son temporales de RenderPreview.

| Muestra | Original |
|---|---|
| beforelegacy2 | `awaiting-payment-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-212556.png` |
| beforepayment2 | `counter-payment-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-212528.png` |
| beforeworkflow2 | `workflow-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-212545.png` |
| ipaddraft0 | `draft-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-213530.png` |
| ipaddraft1 | `draft-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-213550.png` |
| ipaddraft2 | `draft-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-213610.png` |
| ipadempty0 | `choose-a-method-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-215730.png` |
| ipadempty1 | `choose-a-method-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-215742.png` |
| ipadempty2 | `choose-a-method-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-215758.png` |
| ipadlegacy0 | `awaiting-payment-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-213528.png` |
| ipadlegacy1 | `awaiting-payment-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-213548.png` |
| ipadlegacy2 | `awaiting-payment-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-213608.png` |
| ipadpaid0 | `counter-paid-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-213533.png` |
| ipadpaid1 | `counter-paid-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-213553.png` |
| ipadpaid2 | `counter-paid-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-213613.png` |
| ipadpayment0 | `counter-payment-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-215733.png` |
| ipadpayment1 | `counter-payment-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-215744.png` |
| ipadpayment2 | `counter-payment-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-215800.png` |
| ipadworkflow0 | `workflow-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-215721.png` |
| ipadworkflow1 | `workflow-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-215739.png` |
| ipadworkflow2 | `workflow-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-215755.png` |
| phoneBeforelegacy2 | `awaiting-payment-dark-portrait-ax-5-es-iphone-17e-2026-12-17-212651.png` |
| phoneBeforepaid2 | `counter-paid-dark-portrait-ax-5-es-iphone-17e-2026-12-17-212654.png` |
| phoneBeforepayment2 | `counter-payment-dark-portrait-ax-5-es-iphone-17e-2026-12-17-212642.png` |
| phoneBeforeworkflow2 | `workflow-dark-portrait-ax-5-es-iphone-17e-2026-12-17-212649.png` |
| phoneENdraft1 | `draft-light-increased-contrast-portrait-xxx-large-en-iphone-17e-2026-12-17-213450.png` |
| phoneENdraft2 | `draft-dark-increased-contrast-portrait-ax-5-en-iphone-17e-2026-12-17-213414.png` |
| phoneENempty1 | `choose-a-method-light-increased-contrast-portrait-xxx-large-en-iphone-17e-2026-12-17-215656.png` |
| phoneENempty2 | `choose-a-method-dark-increased-contrast-portrait-ax-5-en-iphone-17e-2026-12-17-215628.png` |
| phoneENlegacy1 | `awaiting-payment-light-increased-contrast-portrait-xxx-large-en-iphone-17e-2026-12-17-213447.png` |
| phoneENlegacy2 | `awaiting-payment-dark-increased-contrast-portrait-ax-5-en-iphone-17e-2026-12-17-213412.png` |
| phoneENworkflow1 | `workflow-light-increased-contrast-portrait-xxx-large-en-iphone-17e-2026-12-17-215658.png` |
| phoneENworkflow2 | `workflow-dark-increased-contrast-portrait-ax-5-en-iphone-17e-2026-12-17-215653.png` |
| phonedraft2 | `draft-dark-portrait-ax-5-es-iphone-17e-2026-12-17-213352.png` |
| phoneempty2 | `choose-a-method-dark-portrait-ax-5-es-iphone-17e-2026-12-17-215619.png` |
| phonelegacy2 | `awaiting-payment-dark-portrait-ax-5-es-iphone-17e-2026-12-17-213354.png` |
| phonepaid2 | `counter-paid-dark-portrait-ax-5-es-iphone-17e-2026-12-17-213402.png` |
| phonepayment2 | `counter-payment-dark-portrait-ax-5-es-iphone-17e-2026-12-17-215621.png` |
| phoneworkflow2 | `workflow-dark-portrait-ax-5-es-iphone-17e-2026-12-17-215555.png` |

## Registro del flujo

| ID | Aplicabilidad | Justificación | Resultado | Método y artefacto | Dispositivo/iOS/configuración/fecha | Hallazgo y disposición | Revisor |
|---|---|---|---|---|---|---|---|
| 1.1.1 | Aplicable | Selección marcada con símbolo nativo. Comprobar alternativa verbal y ausencia de doble lectura. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.2.1 | N/A | No se reproduce audio ni vídeo. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.2.2 | N/A | Sin vídeo pregrabado. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.2.3 | N/A | Sin vídeo con información visual. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.2.4 | N/A | No se emite contenido audiovisual en directo. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.2.5 | N/A | Sin vídeo pregrabado. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.3.1 | Aplicable | Sección y selector nativo agrupado con su etiqueta. Probar rotor y anuncio de la opción sin elegir. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 1.3.2 | Aplicable | Recorrer estado, importe, método, revisión y líneas en ambos perfiles. Comprobar el orden del foco. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.3.3 | Aplicable | Método y acciones tienen texto. Comprobar sin referencias espaciales. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 1.3.4 | Aplicable | iPhone solo vertical según ADR 0026. iPad en dos orientaciones en P. Giro del detalle integrado en R. Repetir en mostrador y multitarea en D. | A/No pasa — excepción de producto aceptada | ADR 0026, P y R | E | iPhone exceptuado. iPad pendiente en D | Equipo |
| 1.3.5 | N/A | El selector de método no recoge información personal. El formulario fiscal se evalúa en 20.4. | — | Inspección del alcance | E | Sin campo personal | Equipo |
| 1.4.1 | Aplicable | Opción marcada y estado del cobro en texto. Verificar sin color. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 1.4.2 | N/A | Sin reproducción automática de audio. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.4.3 | Aplicable | Variantes visuales estándar y de contraste aumentado. Faltan medidas por par habilitado y apariencia. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 1.4.4 | Aplicable | Método completo en AX 5 con opciones apiladas. Comprobar el cambio en vivo con selección activa. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 1.4.5 | N/A | Sin imágenes que sustituyan texto. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.4.10 | Aplicable | Revisar el final de la sección con desplazamiento y ventana de iPad estrecha. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 1.4.11 | Aplicable | Medir marca de selección, foco e indicadores de cada método. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.4.12 | N/A | SwiftUI nativo sin marcado que permita ajustar el espaciado. Revisar 1.4.4 y 1.4.10. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.4.13 | Condicional | Comprobar ayudas nativas del puntero sobre herramientas. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.1.1 | Aplicable | Con teclado, seleccionar, retirar elección, revisar y cancelar. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.1.2 | Aplicable | Volver a la lista y salir del selector sin trampa de teclado. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.1.4 | N/A | Sin atajos propios de una letra. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 2.2.1 | N/A | El flujo manual de venta no introduce límites de tiempo. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 2.2.2 | Condicional | Probar estabilidad de la selección durante carga y Reducir movimiento. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.3.1 | Aplicable | Sin animaciones de destello añadidas. Verificar transiciones al abrir. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.1 | Condicional | Probar salto entre barra y contenido en iPad. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.2 | Aplicable | Detalle operativo y Borrador completos en AX 5. Venta conserva su título. Comprobar títulos anunciados. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 2.4.3 | Aplicable | Verificar retorno tras cancelar revisión, cambiar tamaño y elegir otro método. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.4 | Aplicable | Comprobar el propósito de abrir la revisión desde cada estado. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.5 | Condicional | Detalle de una operación dentro de un proceso. Verificar acceso desde la lista. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.6 | Aplicable | Método, alternativas, título y acción distinguen elección y registro. Verificar semántica hablada. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 2.4.7 | Aplicable | Comprobar indicador de foco en controles nativos. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.11 | Aplicable | Foco visible en opciones al desplazarse, redimensionar y volver de la revisión. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.5.1 | Aplicable | Seleccionar, revisar y cerrar con toque simple. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.5.2 | Aplicable | Comprobar cancelación antes de soltar en acción de pago y descarte. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.5.3 | Aplicable | Contrastar etiqueta y orden por Control por voz en ambos idiomas. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.5.4 | N/A | Sin activación por movimiento del dispositivo. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 2.5.7 | N/A | Sin acciones que exijan arrastrar. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 2.5.8 | Aplicable | Medir áreas de cada opción, barra y revisión contra el objetivo de 44 × 44 pt. | Limitado | Simulador R y código | E | Validar en D | Equipo |
| 3.1.1 | Aplicable | Catálogo ES/EN validado. Revisar pronunciación en dispositivo. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 3.1.2 | Condicional | Comprobar locución de importes, marcas y métodos. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.1 | Aplicable | Recibir foco en un método no debe confirmar ni iniciar el registro. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.2 | Aplicable | Cambiar el método no cobra. El modelo bloquea el cambio durante la revisión. Probar con ayudas. | Limitado | Simulador R y código | E | Validar en D | Equipo |
| 3.2.3 | Aplicable | Comprobar regreso a la lista y posición del selector al reabrir. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.4 | Aplicable | Verificar distinción entre revisar pago, registrar y seleccionar documento por perfil. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.6 | Condicional | Si hay ayuda del sistema, comprobar ubicación estable. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.3.1 | Aplicable | Comprobar error al registrar e identificación de la misma venta pendiente. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.3.2 | Aplicable | Método sin elegir y acción desactivada. Validar instrucciones y aviso de terminal. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 3.3.3 | Aplicable | Comprobar retirada, cancelación y corrección de la elección antes de confirmar. | Limitado | Modelo T y revisión parcial | E | Validar en D | Equipo |
| 3.3.4 | Aplicable | En mostrador, comprobar importe y método en la revisión y posibilidad de cancelar sin cobro. | Limitado | Modelo T y revisión parcial | E | Validar en D | Equipo |
| 3.3.7 | Condicional | Comprobar que el reintento de un registro incierto conserva el método. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.3.8 | N/A | El recorrido comienza con sesión autorizada. Sin reto nuevo de autenticación en estas pantallas. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 4.1.2 | Aplicable | Comprobar nombre, valor, estado de selección y disponibilidad en el selector de ambos perfiles. | Limitado | Simulador R y código | E | Validar en D | Equipo |
| 4.1.3 | Aplicable | Comprobar anuncios al seleccionar, cancelar, fallar o pasar al estado pagado. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
