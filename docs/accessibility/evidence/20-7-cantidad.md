# 20.7 · Cantidad en venta y en la revisión de conceptos

17 de diciembre de 2026. Revisión de desarrollo local. La misma fila de cantidad sirve a dos recorridos.
En **B** se edita una línea de un borrador de venta. En **C** se ajusta un concepto propuesto antes de
elegirlo y añadirlo. El registro común cubre los dos usos y los encabezados del selector, con B y C
para las diferencias. Complementa [11.5](11-5-workday-screens.md), [11.6](11-6-sale-service-selector.md),
[12.3](12-3-sale-stock-warnings.md), [20.4](20-4-checkout.md) y [20.4a](20-4a-checkout-dictation.md).
El equipo iOS retomará PLU-77, PLU-79, PLU-81, PLU-89 y la parte de dictado de 20.4a al estabilizar
el flujo tras el feedback y antes del primer candidato de uso real. No se cierra ninguna de ellas.

## E · Entorno, alcance y método

- **P**. RenderPreview interactivo por Xcode MCP 27.3. Simuladores 27.2 de iPad Air M4 de 11 pulgadas
  a pantalla completa e iPhone 17e vertical. El sufijo 0 indica Large claro ES vertical, 1 XXX Large
  claro EN apaisado en iPad y vertical en iPhone, 2 AX 5 oscuro vertical. Contraste aumentado en las
  muestras phone, finalen y final de sufijo 1. Idioma español en 2 salvo en las muestras con prefijos en y finalen. La muestra dictada usa propuestas
  sintéticas. No activa el micrófono ni prueba disponibilidad del modelo.
- **T**. Swift Testing, SaleDraftScreenSemanticsTests y SaleDraftStockTests cubren límites, disponibilidad,
  persistencia de los cambios y su efecto en el cálculo del borrador. CheckoutDictationTests prueba 1…99,
  cambios sucesivos, índice inválido, dos propuestas aisladas y descarte sin escribir la venta.
- **R**. Interacción sintética en la demo Jornada de Develop, en el mismo modelo de iPad simulado,
  idioma español, tamaño del sistema. Solo B. El perfil de mostrador reutiliza la fila. No se ha operado
  el selector dictado en una sesión real. Artefactos temporales de DeviceInteractionSynthesize con los
  prefijos de la tabla y los sufijos -hierarchy.txt y -screenshot.png.
- **D**. Pendientes las dos rutas en equipo físico. Medir áreas y contraste con Inspector, escuchar
  con VoiceOver y probar el gesto ajustable y las alternativas por Control por voz, Control por botón
  y teclado. Probar movimiento y transparencia reducidos, negrita, diferenciación sin color, RTL,
  ventanas estrechas y cambio de tamaño en vivo. Verificar posición y anuncio al desactivar un extremo
  y al terminar o fallar una escritura. En C usar selección válida y sin coincidencia, descartar, cerrar
  y volver. En B comprobar también la acción de retirada con cancelación y el retorno del descuento.

## R · Resultado de los toques

| Prefijo | Observación | Horas en los nombres de archivo |
|---|---|---|
| Fran QA Quantity | Control nativo original. Botones de 47 × 32 pt. Ambos fallan a ±22 pt en vertical. En el centro sí cambian entre 1 y 2. Cantidad repetida en la etiqueta. | 22_16_47_585, 22_16_57_070, 22_17_07_375, 22_17_15_096, 22_17_32_061, 22_17_42_382, 22_17_45_621 |
| Fran QA Large | Prueba del tamaño grande del control nativo. Corrige el nombre duplicado. Se mantienen los marcos y el fallo de ambos extremos. | 22_21_44_968, 22_21_59_419, 22_22_07_149, 22_22_10_634, 22_22_18_953, 22_22_27_813, 22_22_32_418 |
| Fran QA Units | Botones de 68 × 58 pt separados 12 pt. Dos ciclos de 1 a 2 y de vuelta a 1. Para cada botón se probaron dos puntos opuestos con separación de 44 pt en cada eje. Giro y vuelta conservan 2. Al volver a 1, Disminuir se desactiva. | 22_27_16_755, 22_27_26_323, 22_27_30_437, 22_27_33_626, 22_27_37_731, 22_27_42_088, 22_27_48_202, 22_27_52_777 |
| Fran QA Close | Cerrar sobre el detalle de pago, marco de 74 × 36 pt. Cierra en el centro y a −22 y +21 pt verticales. A +22 falla dos veces. Las tres salidas conservaron la venta pendiente. | 22_31_00_693, 22_31_05_216, 22_31_09_531, 22_31_13_935, 22_31_20_835, 22_31_25_468, 22_31_31_393, 22_31_36_105 |

La jerarquía final identifica por separado el nombre de la línea, el valor actual y la acción de cada botón.
El ajuste accesible está declarado en el texto. La jerarquía no acredita la locución ni el gesto.
El muestreo de Cerrar complementa [pago](20-7-pago.md). La respuesta es compatible con un intervalo
vertical de 44 pt con un borde excluido. No demuestra el área completa, ni una excepción a la política propia.

## P · Contraste de los símbolos en los botones habilitados

Muestra parcial en los PNG sRGB del componente aislado. Se comparan píxeles de la zona de color
del símbolo con el relleno interior predominante del botón. Se aplica luminancia relativa sRGB y el
cociente entre luminancias ajustadas en 0,05. Las medidas incluyen el efecto del rasterizado.
No se extrapolan al texto de otra fila, estados inactivos, avisos de stock, foco ni a otras pantallas.

| Muestra | Símbolo | Relleno | Relación aproximada |
|---|---|---|---|
| ipadquantity0 | #6F1C63 | #E9E9EB | 8,57 a 1 |
| ipadquantity2 | #ED9FD6 | #39393D | 5,77 a 1 |
| phonequantity1 | #671A59 | #DFDFE1 | 8,44 a 1 |
| phonequantity2 | #F8B4E2 | #46464A | 5,64 a 1 |

## Títulos y disposición

En iPhone AX 5 se truncaban Añadir servicio, Añadir servicio o producto y Revisar conceptos.
Con la barra compacta se leen los títulos y Cerrar completos en ES y EN. La revisión de conceptos
y la de catálogo vacío comparten título. Los signos se sitúan debajo de la cantidad en tamaños
accesibles. El texto y las acciones largas siguen requiriendo desplazamiento. En B con nombre largo
o aviso de stock y en C con las instrucciones por delante, el encuadre inicial del teléfono no muestra
todos los controles. Se revisó también el componente aislado. Confirmar acceso con teclado y búsqueda
activos y que el dictado inferior no tape el elemento enfocado.

## Artefactos locales de RenderPreview

Carpeta FranAlonso-20.7-deuda fuera de Git. Cada muestra se conserva con su nombre de la izquierda
y extensión PNG. Los originales de Xcode son temporales. before identifica el inicio. En las
muestras de dictated de las primeras series ya está el nuevo control, antes de compactar los títulos.
Para el resultado final del selector y de la revisión usar updated en iPad y final y finalen en iPhone.
Las demás vistas no cambiaron al ajustar los títulos.

| Muestra | Original |
|---|---|
| beforeline2 | `editable-line-dark-portrait-ax-5-es-iphone-17e-2026-12-17-221756.png` |
| beforewarning2 | `stock-warning-line-dark-portrait-ax-5-es-iphone-17e-2026-12-17-221759.png` |
| beforestock2 | `stock-warnings-dark-portrait-ax-5-es-iphone-17e-2026-12-17-221820.png` |
| beforepicker2 | `service-selector-dark-portrait-ax-5-es-iphone-17e-2026-12-17-223117.png` |
| beforecounter2 | `counter-selector-dark-portrait-ax-5-es-iphone-17e-2026-12-17-223120.png` |
| beforeempty2 | `empty-catalogue-during-review-dark-portrait-ax-5-es-iphone-17e-2026-12-17-223136.png` |
| ipadquantity0 | `quantity-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-222722.png` |
| ipadline0 | `editable-line-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-222736.png` |
| ipadwarning0 | `stock-warning-line-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-222739.png` |
| ipaddictated0 | `match-concepts-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-222757.png` |
| ipaddraft0 | `draft-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-222814.png` |
| ipadstock0 | `stock-warnings-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-222817.png` |
| ipadquantity1 | `quantity-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-222828.png` |
| ipadline1 | `editable-line-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-222834.png` |
| ipadwarning1 | `stock-warning-line-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-222837.png` |
| ipaddictated1 | `match-concepts-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-222842.png` |
| ipaddraft1 | `draft-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-222845.png` |
| ipadstock1 | `stock-warnings-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-222848.png` |
| ipadquantity2 | `quantity-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-222855.png` |
| ipadline2 | `editable-line-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-222858.png` |
| ipadwarning2 | `stock-warning-line-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-222900.png` |
| ipaddictated2 | `match-concepts-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-222903.png` |
| ipaddraft2 | `draft-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-222906.png` |
| ipadstock2 | `stock-warnings-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-222908.png` |
| phonequantity1 | `quantity-light-increased-contrast-portrait-xxx-large-en-iphone-17e-2026-12-17-222919.png` |
| phoneline1 | `editable-line-light-increased-contrast-portrait-xxx-large-en-iphone-17e-2026-12-17-222925.png` |
| phonedictated1 | `match-concepts-light-increased-contrast-portrait-xxx-large-en-iphone-17e-2026-12-17-222931.png` |
| phonewarning1 | `stock-warning-line-light-increased-contrast-portrait-xxx-large-en-iphone-17e-2026-12-17-222933.png` |
| phonequantity2 | `quantity-dark-increased-contrast-portrait-ax-5-es-iphone-17e-2026-12-17-222940.png` |
| phoneline2 | `editable-line-dark-increased-contrast-portrait-ax-5-es-iphone-17e-2026-12-17-222942.png` |
| phonedictated2 | `match-concepts-dark-increased-contrast-portrait-ax-5-es-iphone-17e-2026-12-17-222945.png` |
| phonewarning2 | `stock-warning-line-dark-increased-contrast-portrait-ax-5-es-iphone-17e-2026-12-17-222948.png` |
| enquantity2 | `quantity-dark-portrait-ax-5-en-iphone-17e-2026-12-17-222955.png` |
| endictated2 | `match-concepts-dark-portrait-ax-5-en-iphone-17e-2026-12-17-222958.png` |
| finalcounter2 | `counter-selector-dark-portrait-ax-5-es-iphone-17e-2026-12-17-223335.png` |
| finaldictated2 | `match-concepts-dark-portrait-ax-5-es-iphone-17e-2026-12-17-223351.png` |
| finalpicker2 | `service-selector-dark-portrait-ax-5-es-iphone-17e-2026-12-17-223400.png` |
| finalempty2 | `empty-catalogue-during-review-dark-portrait-ax-5-es-iphone-17e-2026-12-17-223403.png` |
| finalencounter2 | `counter-selector-dark-increased-contrast-portrait-ax-5-en-iphone-17e-2026-12-17-223409.png` |
| finalendictated2 | `match-concepts-dark-increased-contrast-portrait-ax-5-en-iphone-17e-2026-12-17-223412.png` |
| finalenpicker2 | `service-selector-dark-increased-contrast-portrait-ax-5-en-iphone-17e-2026-12-17-223415.png` |
| updatedpicker0 | `service-selector-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-223434.png` |
| updatedcounter0 | `counter-selector-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-223436.png` |
| updateddictated0 | `match-concepts-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-223442.png` |
| updatedempty0 | `empty-catalogue-during-review-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-223444.png` |
| updatedpicker1 | `service-selector-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-223451.png` |
| updatedcounter1 | `counter-selector-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-223454.png` |
| updateddictated1 | `match-concepts-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-223457.png` |
| updatedempty1 | `empty-catalogue-during-review-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-223459.png` |
| updatedpicker2 | `service-selector-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-223507.png` |
| updatedcounter2 | `counter-selector-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-223510.png` |
| updateddictated2 | `match-concepts-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-223512.png` |
| updatedempty2 | `empty-catalogue-during-review-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-223515.png` |
| finalcounter1 | `counter-selector-light-increased-contrast-portrait-xxx-large-en-iphone-17e-2026-12-17-223518.png` |
| finalpicker1 | `service-selector-light-increased-contrast-portrait-xxx-large-en-iphone-17e-2026-12-17-223520.png` |
| finaldictated1 | `match-concepts-light-increased-contrast-portrait-xxx-large-en-iphone-17e-2026-12-17-223523.png` |

## Registro del flujo

| ID | Aplicabilidad | Justificación | Resultado | Método y artefacto | Dispositivo/iOS/configuración/fecha | Hallazgo y disposición | Revisor |
|---|---|---|---|---|---|---|---|
| 1.1.1 | Aplicable | Más y menos con nombres de acción y concepto. Escuchar símbolos y aviso de stock. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.2.1 | N/A | No se reproduce audio ni vídeo. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.2.2 | N/A | Sin vídeo pregrabado. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.2.3 | N/A | Sin vídeo con información visual. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.2.4 | N/A | No se emite contenido audiovisual en directo. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.2.5 | N/A | Sin vídeo pregrabado. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.3.1 | Aplicable | Nombre, valor y ajuste en el texto. Botones separados y encabezado de cada propuesta. Comprobar rotor. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 1.3.2 | Aplicable | Recorrer línea, aviso si procede, cantidad, botones y acciones. En propuestas, recorrer cantidad y selección. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.3.3 | Aplicable | Signos y nombres de acción. No se depende de instrucciones espaciales. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 1.3.4 | Aplicable | iPhone solo vertical según ADR 0026. iPad en ambas orientaciones en P y giro de B en R. Falta giro con revisión abierta y multitarea en D. | A/No pasa — excepción de producto aceptada | ADR 0026, P y R | E | iPhone exceptuado. iPad pendiente en D | Equipo |
| 1.3.5 | N/A | Son unidades del concepto, sin datos personales del usuario. | — | Inspección del alcance | E | Sin mecanismo asociado | Equipo |
| 1.4.1 | Aplicable | Distinguir por signo y comprobar estado desactivado sin color. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 1.4.2 | N/A | Sin reproducción automática de audio. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.4.3 | Aplicable | Comprobar texto y cifras sobre fondo de formulario en ambas apariencias y contrastes. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 1.4.4 | Aplicable | Comprobar salto de botones bajo la cantidad y lectura completa en AX 5. Probar también cifras largas. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 1.4.5 | N/A | Sin imágenes que sustituyan texto. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.4.10 | Aplicable | Validar acceso a ambas acciones en columna estrecha y desplazamiento hasta el final de la fila. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 1.4.11 | Aplicable | Símbolos y fondo muestreados en P. Falta medir foco y demás controles en D. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 1.4.12 | N/A | SwiftUI nativo sin marcado que permita ajustar el espaciado. Revisar 1.4.4 y 1.4.10. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.4.13 | Condicional | Comprobar ayudas nativas del puntero sobre herramientas. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.1.1 | Aplicable | Recorrer y activar ambos botones con teclado. Probar avance y retroceso entre conceptos. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.1.2 | Aplicable | Comprobar que se sale de la fila y de la revisión por teclado. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.1.4 | N/A | Sin atajos propios de una letra. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 2.2.1 | N/A | El flujo manual de venta no introduce límites de tiempo. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 2.2.2 | Condicional | Verificar estabilidad de la posición durante escrituras y cambios de disponibilidad con movimiento reducido. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.3.1 | Aplicable | Sin animaciones de destello añadidas. Verificar transiciones al abrir. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.1 | Condicional | Probar salto entre barra y contenido en iPad. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.2 | Aplicable | Títulos de borrador, venta y coincidencias en su contexto. Verificar anuncio y presentación modal. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 2.4.3 | Aplicable | Validar permanencia del foco tras pulsar, alcanzar un extremo, cambiar tamaño y volver desde el selector. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.4 | N/A | La cantidad no abre enlaces. Los botones no navegan. Se revisan sus nombres en 2.4.6. | — | Inspección del alcance | E | Sin mecanismo asociado | Equipo |
| 2.4.5 | Condicional | La fila es parte de un proceso de edición. Revisar acceso desde lista y propuesta. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.6 | Aplicable | Acciones por nombre en el borrador y por posición en dictado. Probar dos variantes con nombres similares. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 2.4.7 | Aplicable | Comprobar indicador de foco en controles nativos. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.11 | Aplicable | Comprobar foco al desplazar y con teclado abierto durante la revisión de varias líneas. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.5.1 | Aplicable | Toque simple en botones separados, además de ajuste por tecnología de asistencia. | Limitado | R en borrador y código en ambas rutas | E | Validar en D | Equipo |
| 2.5.2 | Aplicable | Comprobar que soltar fuera de cada botón cancela sin modificar cantidad. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.5.3 | Aplicable | Comprobar equivalencia de signo y acción por Control por voz ES y EN. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.5.4 | N/A | Sin activación por movimiento del dispositivo. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 2.5.7 | N/A | Sin acciones que exijan arrastrar. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 2.5.8 | Aplicable | Medición parcial de botones en borrador. Falta revisión dictada y medición horizontal y en equipo físico. | Limitado | R en borrador y código en ambas rutas | E | Validar en D | Equipo |
| 3.1.1 | Aplicable | Catálogo ES/EN validado. Revisar pronunciación en dispositivo. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 3.1.2 | Condicional | Comprobar locución de números, unidades y nombres comerciales. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.1 | Aplicable | Recibir foco en un botón no debe cambiar la cantidad. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.2 | Aplicable | Un paso actualiza el borrador o la propuesta. Solo la confirmación añade las líneas elegidas. | Limitado | Modelo T y revisión parcial | E | Validar en D | Equipo |
| 3.2.3 | Aplicable | La disposición y el orden deben mantenerse en líneas consecutivas y al volver desde el selector. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.4 | Aplicable | Los botones tienen las mismas funciones. Se distingue cada línea en el nombre. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.6 | Condicional | Si hay ayuda del sistema, comprobar ubicación estable. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.3.1 | Aplicable | Verificar mensajes de fallo de escritura y catálogo modificado. Distinguirlos del límite alcanzado. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.3.2 | Aplicable | Cantidad, unidad de ajuste y nombres de cada botón. Escuchar disponibilidad y límites. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 3.3.3 | Aplicable | Revertir una pulsación con la acción opuesta. Comprobar reintento tras error de escritura. | Limitado | Modelo T y revisión parcial | E | Validar en D | Equipo |
| 3.3.4 | Aplicable | Se puede corregir antes de iniciar la venta. No hay pago ni alta automática al ajustar una propuesta. | Limitado | Modelo T y revisión parcial | E | Validar en D | Equipo |
| 3.3.7 | Condicional | Comprobar que ajustar conserva los otros valores y la selección hasta descarte o confirmación. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.3.8 | N/A | El recorrido comienza con sesión autorizada. Sin reto nuevo de autenticación en estas pantallas. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 4.1.2 | Aplicable | Nombre por concepto, valor numérico, ajuste y botones con extremos inhabilitados. Validar con lector. | Limitado | R en borrador y código en ambas rutas | E | Validar en D | Equipo |
| 4.1.3 | Aplicable | Verificar anuncios de cantidad, totales y cambios de stock sin duplicar locuciones ni perder el foco. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
