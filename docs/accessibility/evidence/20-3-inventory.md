# 20.3 · Inventario y acceso al ajuste

**E.** 17 de diciembre de 2026, Develop en Xcode 27.3. iPad Air M4 de 11 pulgadas simulado con iPadOS 27.2.
Desde [Productos](09-4-product-screens.md) en el [mostrador](20-2-counter-entry.md) y el catálogo integrado.
Se revisan la búsqueda, la lectura de saldo y precio, los fallos por separado y la apertura de la hoja de
ajuste existente. El alta, la edición de PVP en Servicios y el interior de la hoja conservan su evidencia propia.

**P.** Xcode MCP, muestras sintéticas interactivas con tres segundos antes de la captura. Large en ES vertical
claro, XXX Large en EN horizontal claro, AX 5 en ES vertical oscuro. La localización del texto de aplicación
no cambia las denominaciones del catálogo ni presupone una región distinta para el formato de moneda.
Las capturas list30–32 muestran el producto con cinco unidades, el concepto asociado, PVP 19,95 € y una
segunda fila inactiva con cero. En AX 5 la acción pasa debajo de los datos. Tras acortar la indicación del
buscador se lee completa en las tres muestras. err30–32 separan los dos reintentos, sin sustituir el fallo
por un saldo cero. state33 muestra el inicio de la lista de 250 productos. state34, state35 y state31 distinguen
búsqueda sin resultados, fallo general y almacén vacío. No se midió latencia, ni se hizo una operación real.

**D.** Pendiente de comprobación en dispositivo. El equipo debe probar el retorno del foco al mismo producto,
la agrupación y lectura de cada concepto con su PVP, las locuciones de saldo y fallo, la cancelación y el
reintento con VoiceOver, Control por voz, Control por botón y teclado completo. Medir áreas y contraste en
Inspector con las apariencias y preferencias aplicables, multitarea, puntero y RTL. Repetir al integrar
categorías y antes del candidato 20.7. [PLU-54](https://linear.app/plusprojects/issue/PLU-54) y
[PLU-57](https://linear.app/plusprojects/issue/PLU-57) corresponden a las superficies históricas de 09.
La revisión de desarrollo deja abierta la validación integral de 20.3. Sin cierre de demo ni aplazamiento formal.

La primera revisión independiente detectó un anuncio de error de precios sin resultados visibles. El listado
ahora condiciona el anuncio a la presencia del aviso con reintento y a que ninguna hoja esté activa. Prueba
automatizada de presentación con y sin resultados y revisión estática de las hojas. Se reutilizan las muestras
porque se conserva la misma disposición y el mensaje ya se mostraba solo junto a las filas. Queda oír el aviso
con VoiceOver. Criterio 1.4.12 revisado según la matriz de SwiftUI nativo.

## 20.7 · Nombre del concepto junto al PVP · 26 de diciembre de 2026

1.3.1, 1.4.4, 1.4.10, 2.5.3 y 4.1.2. En la primera [práctica](../../progress/20-7-calidad-candidato.md)
la jerarquía 02_42_52_567 repetía el nombre de Brisa en el botón de edición y en pantalla.
Cuando el único concepto tiene el mismo nombre que el producto, se muestra una vez junto con
el saldo y el PVP. En 02_50_47_607 se comprueba la corrección. Ajustar stock sigue siendo un
botón independiente. Sin cambiar las ofertas ni sus precios.

Xcode MCP Develop en iPad mini A20 Pro simulado 27.2. RenderPreview en Large ES claro vertical
estándar, XXX Large EN oscuro apaisado y AX 5 ES claro vertical, ambos con contraste aumentado.

| ProductRow | Large | XXX Large | AX 5 |
|---|---|---|---|
| Mismo nombre | 024558 | 024603 | 024608 |
| Nombres diferentes | 024618 | 024623 | 024628 |
| Varias ofertas, una a cero | 024638 | 024643 | 024648 |

En las muestras con dos precios se leen ambos nombres. En AX 5 la acción queda debajo de la
información y el PVP sigue visible. Algunas capturas muestran la consulta en curso. El simulador
con datos del ensayo confirma el saldo cargado. No se ha medido la locución.
PLU-54 y PLU-57, equipo iOS tras el feedback y estabilización, antes del primer candidato real.
Se mantienen las clasificaciones y la comprobación D.

## Capturas locales de la sesión

Artefactos temporales en `ActionArtifacts/default/RenderPreview`. Se conservan fuera de Git.

| Muestra | Artefacto |
|---|---|
| list30 | `productlistscreen-line-189-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-173620.png` |
| list31 | `productlistscreen-line-189-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-173658.png` |
| list32 | `productlistscreen-line-189-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-173646.png` |
| err30 | `stock-and-price-errors-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-173636.png` |
| err31 | `stock-and-price-errors-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-173702.png` |
| err32 | `stock-and-price-errors-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-173650.png` |
| state33 | `250-products-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-173709.png` |
| state34 | `no-matches-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-173713.png` |
| state35 | `error-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-173716.png` |
| state31 | `0-products-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-173720.png` |

## Registro del flujo

| ID | Aplicabilidad | Justificación | Resultado | Método y artefacto | Dispositivo/iOS/configuración/fecha | Hallazgo y disposición | Revisor |
|---|---|---|---|---|---|---|---|
| 1.1.1 | Aplicable | Iconos decorativos de ajuste e inactivo con texto. Verificar anuncio único. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.2.1 | N/A | Sin audio o vídeo grabado. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.2.2 | N/A | Sin vídeo pregrabado. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.2.3 | N/A | Sin vídeo con información visual. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.2.4 | N/A | Sin emisiones en directo. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.2.5 | N/A | Sin vídeo pregrabado. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.3.1 | Aplicable | Agrupación de detalles y botones nativos independientes. Comprobar árbol con Inspector. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.3.2 | Aplicable | Recorrer buscador, alta, ficha, saldo, concepto, PVP, reintento y ajuste en orden lógico. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.3.3 | Aplicable | El error explica la acción sin apelar a posición o color. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.3.4 | Aplicable | Probar giro y multitarea con sesión y selección conservadas. Mantener excepción de iPhone de ADR 0026. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 1.3.5 | N/A | Buscador y ajuste sin datos personales ni campos de perfil. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.4.1 | Aplicable | Estado inactivo y errores textuales. Verificar con Diferenciar sin color. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.4.2 | N/A | Sin reproducción automática de audio. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.4.3 | Aplicable | Medir texto principal y secundario en Light y Dark con contraste normal e incrementado. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.4.4 | Aplicable | Comprobar nombre largo, importe, reintento y acción con tamaños ampliados. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 1.4.5 | N/A | Sin imágenes que sustituyan texto. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.4.10 | Aplicable | Revisar redistribución, desplazamiento del error y ventanas estrechas. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 1.4.11 | Aplicable | Medir contraste de los botones de ajuste, reintento, símbolos y foco. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.4.12 | N/A | SwiftUI nativo sin marcado que permita modificar el espaciado. Dynamic Type y redistribución siguen en 1.4.4 y 1.4.10. | — | Inspección de tecnología | E | Sin marcado | Equipo |
| 1.4.13 | Condicional | Comprobar ayudas nativas del puntero sobre herramientas. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.1.1 | Aplicable | Acceder a buscador, alta, ficha, ajuste y reintentos por teclado. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.1.2 | Aplicable | Retorno tras cancelar, guardar y cerrar el teclado de búsqueda. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.1.4 | N/A | Sin atajos propios de una letra. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 2.2.1 | N/A | Sin límite temporal para ajustar o seleccionar. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 2.2.2 | Condicional | Verificar indicador de espera y Reducir movimiento. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.3.1 | Aplicable | Sin animaciones de destello añadidas. Verificar transiciones al abrir. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.1 | Condicional | Probar salto entre barra y contenido en iPad. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.2 | Aplicable | Revisar títulos Productos y Ajustar stock en su contexto de navegación. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.3 | Aplicable | Comprobar retorno desde ajuste a la acción original, tras reintento y al perder una fila. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.4 | Condicional | La ficha se abre por nombre de producto. Verificar distinción con ajuste. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.5 | Condicional | Ajuste accesible desde lista y ficha. Confirmar rutas en el mostrador. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.6 | Aplicable | Revisar nombres de producto, PVP, acciones y reintento. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 2.4.7 | Aplicable | Comprobar indicador de foco en controles nativos. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.11 | Aplicable | Probar foco con buscador, teclado y multitarea. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.5.1 | Aplicable | Ficha y ajuste mediante botones independientes de toque simple. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.5.2 | Aplicable | Verificar cancelación antes de soltar en Ajustar stock y reintento. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.5.3 | Aplicable | Contrastar etiqueta y orden por Control por voz en ambos idiomas. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 2.5.4 | N/A | Sin activación por movimiento del dispositivo. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 2.5.7 | N/A | Sin acciones que exijan arrastrar. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 2.5.8 | Aplicable | Medir 44 × 44 pt efectivos, en particular ajuste, alta y reintento. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 3.1.1 | Aplicable | Catálogo ES/EN validado. Revisar pronunciación en dispositivo. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 3.1.2 | Condicional | Revisar marcas de producto y partes en otro idioma. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.1 | Aplicable | Recibir foco no inicia un ajuste ni guarda movimientos. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.2 | Aplicable | Escribir filtra filas. Solo una acción explícita abre un formulario. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.3 | Aplicable | Mismo orden y acciones en las dos entradas del catálogo. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.4 | Aplicable | Ajustar stock reutiliza el nombre de la acción de la ficha. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.6 | Condicional | Si hay ayuda del sistema, comprobar ubicación estable. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.3.1 | Aplicable | Diferenciar errores de producto, saldo y precio. Comprobar lectura en contexto. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 3.3.2 | Aplicable | Buscar por nombre, marca o variante. Revisar cantidad, sentido y motivo en la hoja. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.3.3 | Aplicable | Errores de saldo y precio con reintento separado. Revisar recuperación del foco. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 3.3.4 | Aplicable | Comprobar revisión y cancelación del movimiento antes de guardar. La lista solo abre la hoja. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.3.7 | Condicional | La hoja recibe la identidad del producto una vez. Revisar reintento del ajuste. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.3.8 | N/A | Sin autenticación en este flujo. Registro de acceso en 20.2. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 4.1.2 | Aplicable | Comprobar nombre y rol de cada botón, lectura de saldo, PVP y estado inactivo. | Limitado | Código y previews P | E | Validar en D | Equipo |
| 4.1.3 | Aplicable | Escuchar errores, cambios de saldo y búsqueda vacía. Comprobar que no se solapan mensajes. | Limitado | Código y previews P | E | Validar en D | Equipo |
