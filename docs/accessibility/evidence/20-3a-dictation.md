# 20.3a · Dictado de catálogo y ajustes

**E.** 17 de diciembre de 2026. Xcode MCP 27.3, Develop en iPad Air M4 de 11 pulgadas simulado con iPadOS 27.2.
Desde las fichas de catálogo y el ajuste, la hoja añade inicio explícito, escucha breve, selección y copia
al borrador. El ajuste conserva la referencia elegida y exige confirmarla. La edición y el guardado posterior
mantienen las obligaciones del [inventario](20-3-inventory.md) y [Servicios](10-5-service-screens.md).

**P.** Muestras deterministas sin acceso al micrófono ni a un modelo real. Variantes 0 Large vertical claro ES,
1 XXX Large horizontal claro EN y 2 AX 5 vertical oscuro ES. Los datos de catálogo se mantienen en el idioma de
la muestra. Las capturas no demuestran transcripción, interacción ni permisos reales.
Las capturas de las tres fichas muestran el acceso en el borde inferior con espacio reservado para desplazarse.
En vertical AX 5 hace falta desplazar para ver los últimos campos y el final del botón de inicio. Verificar
el foco con teclado y la zona inferior en multitarea. La hoja muestra explicación, escucha, revisión de servicio,
confirmación de referencia y permiso denegado. Se repitieron sus 15 muestras tras aplicar el estilo primario
compartido para el texto de los botones activos en oscuro. En AX 5 se conserva el nombre largo. El botón de copia
desactivado se ve tenue en oscuro. Medir aparte contraste y disponibilidad cuando se marca cada campo.
Se repitieron stock0, stock1 y stock2 tras explicar la confirmación de producto y la selección del movimiento.
Copiar el motivo sigue siendo opcional.

**D.** El equipo debe probar en dispositivo Inspector, VoiceOver y Control por voz mientras se usa el micrófono,
Control por botón, teclado completo, foco tras cancelar o copiar, cambio de ruta de audio, reflujo, contraste,
preferencias, multitarea y RTL. Incluir la primera solicitud de permiso, su rechazo y el bloqueo de la pantalla.
Repetir tras estabilizar el flujo y antes de 20.7. PLU-70 trata el asistente escrito de demostración. La prueba
integral de este nuevo flujo queda abierta. Sin aplazamiento formal ni cierre de demo.

## Capturas locales de la sesión

Artefactos temporales en `ActionArtifacts/default/RenderPreview`. Se conservan fuera de Git.

| Muestra | Artefacto |
|---|---|
| aPentry0 | `before-listening-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-180539.png` |
| aPservice0 | `service-review-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-180541.png` |
| aPstock0 | `stock-review-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-181248.png` |
| aPlistening0 | `listening-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-180549.png` |
| aPdenied0 | `denied-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-180547.png` |
| aPproductForm0 | `create-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-180211.png` |
| aPstockForm0 | `adjustment-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-180216.png` |
| aPserviceForm0 | `create-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-180218.png` |
| aPentry1 | `before-listening-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-180557.png` |
| aPservice1 | `service-review-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-180559.png` |
| aPstock1 | `stock-review-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-181255.png` |
| aPlistening1 | `listening-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-180606.png` |
| aPdenied1 | `denied-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-180603.png` |
| aPproductForm1 | `create-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-180237.png` |
| aPstockForm1 | `adjustment-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-180240.png` |
| aPserviceForm1 | `create-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-180243.png` |
| aPentry2 | `before-listening-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-180503.png` |
| aPservice2 | `service-review-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-180519.png` |
| aPstock2 | `stock-review-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-181246.png` |
| aPlistening2 | `listening-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-180526.png` |
| aPdenied2 | `denied-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-180524.png` |
| aPproductForm2 | `create-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-180111.png` |
| aPstockForm2 | `adjustment-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-180126.png` |
| aPserviceForm2 | `create-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-180141.png` |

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
| 1.3.2 | Aplicable | Recorrer explicación, escucha, revisión de campos y copia al formulario en orden lógico. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.3.3 | Aplicable | Parada, confirmación y error se identifican con texto. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.3.4 | Aplicable | Revisar giro y multitarea con dictado, pérdida de actividad y vuelta al teclado. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 1.3.5 | N/A | Campos de catálogo sin identificación personal. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.4.1 | Aplicable | Texto e interruptores indican escucha, selección y fallo sin depender del color. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.4.2 | N/A | Sin reproducción automática de audio. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.4.3 | Aplicable | Medir texto principal y secundario en Light y Dark con contraste normal e incrementado. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.4.4 | Aplicable | Comprobar el nombre largo, importe, acción y tiempo en los tamaños ampliados. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 1.4.5 | N/A | Sin imágenes que sustituyan texto. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.4.10 | Aplicable | Comprobar desplazamiento de la hoja y acceso a los botones en ventanas estrechas. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 1.4.11 | Aplicable | Medir interruptores, botón desactivado, iconos y foco. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.4.12 | N/A | SwiftUI nativo sin marcado que permita ajustar el espaciado. Revisar 1.4.4 y 1.4.10. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.4.13 | Condicional | Comprobar ayudas nativas del puntero sobre herramientas. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.1.1 | Aplicable | Probar teclado en Dictar, empezar, detener, elegir, copiar y cerrar. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.1.2 | Aplicable | Probar salida de la hoja con teclado y retorno a la edición sin pérdida. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.1.4 | N/A | Sin atajos propios de una letra. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 2.2.1 | Condicional | La captura acotada dura 20 segundos por privacidad. Repetir y verificar alternativa sin tiempo por teclado. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.2.2 | Condicional | Duración de escucha visible, con parada o cierre. Verificar con Reducir movimiento. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.3.1 | Aplicable | Sin animaciones de destello añadidas. Verificar transiciones al abrir. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.1 | Condicional | Probar salto entre barra y contenido en iPad. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.2 | Aplicable | Comprobar títulos de hoja y correspondencia con el formulario origen. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.3 | Aplicable | Foco al actualizar estado, cancelar o copiar. Comprobar retorno al botón Dictar campos. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.4 | Aplicable | Verificar que empezar, detener, seleccionar y copiar se entienden por el texto y su contexto. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.5 | Condicional | El dictado es un paso dentro de cada formulario. Probar acceso desde sus entradas. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.6 | Aplicable | Leer propósito de permisos, controles de escucha y campos propuestos. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 2.4.7 | Aplicable | Comprobar indicador de foco en controles nativos. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.11 | Aplicable | Verificar foco visible en la hoja y al volver a la franja inferior Dictar campos, con teclado y multitarea. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.5.1 | Aplicable | Botones e interruptores con pulsación simple. El teclado sigue disponible. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.5.2 | Aplicable | Probar cancelación antes de soltar en escucha, parada y copia. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.5.3 | Aplicable | Contrastar etiqueta y orden por Control por voz en ambos idiomas. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 2.5.4 | N/A | Sin activación por movimiento del dispositivo. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 2.5.7 | N/A | Sin acciones que exijan arrastrar. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 2.5.8 | Aplicable | Medir áreas efectivas de 44 × 44 pt en los nuevos controles. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 3.1.1 | Aplicable | Catálogo ES/EN validado. Revisar pronunciación en dispositivo. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 3.1.2 | Condicional | Probar marcas extranjeras y locuciones de precios y unidades. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.1 | Aplicable | El foco y la apertura de la hoja no activan el micrófono. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.2 | Aplicable | Elegir campos no copia ni guarda. Pulsar para aplicar y después guardar en el formulario. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.3 | Aplicable | Mismo botón y hoja en los tres formularios editables. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.4 | Aplicable | Parada y revisión coherentes, confirmación adicional para el ajuste. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.6 | Condicional | Si hay ayuda del sistema, comprobar ubicación estable. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.3.1 | Aplicable | Distinguir falta de permiso, transcripción ambigua y revisión obsoleta. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 3.3.2 | Aplicable | Indicaciones de privacidad, tiempo y ejemplos específicos por formulario. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.3.3 | Aplicable | Verificar reintento, corrección por teclado y retorno a la ficha. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 3.3.4 | Aplicable | Revisión de campos y confirmación de producto. Las operaciones de negocio conservan su propio guardado. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.3.7 | Condicional | Reutilizar la selección de producto y el borrador manual. Verificar corrección tras interrupción. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.3.8 | N/A | Sin autenticación en el dictado. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 4.1.2 | Aplicable | Comprobar etiquetas, valor y estado de interruptores y botones, incluido el control de cierre. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 4.1.3 | Aplicable | Oír estados de escucha, revisión, fallo y tiempo sin locuciones repetitivas. Comprobar que VoiceOver no interfiere con la captura. | Limitado | Código y previews P | E | Validar en D | Equipo |
