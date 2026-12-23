# 20.2 · Acceso al mostrador y recuperación de apertura

**Alcance.** Desde el arranque hasta la entrada autenticada, cambio de sección y salida. Incluye fallo de
apertura y reintento. Los recorridos internos de [productos](09-4-product-screens.md),
[servicios](10-5-service-screens.md), [Jornada](11-5-workday-screens.md) e
[histórico](11-9-sales-history.md) conservan sus hallazgos previos.

- **E.** 17 de diciembre de 2026. Árbol local de 20.2, Xcode 27.3, Develop. iPad Air M4 de 11 pulgadas simulado
  con iPadOS 27.2. Previews de Xcode MCP. La demo y las primeras previews autenticadas usan navegación integrada.
  La segunda serie incorpora el mostrador autenticado sin fichas y la simulación de apertura fallida antes
  del reintento. Los anuncios quedan pendientes de escucha con VoiceOver.
- **T.** Selección permitida y prohibida, entrada de una sesión nueva, apertura tras errores y ausencia de consultas
  de ficha en mostrador. Comprobar inventario bilingüe con el validador del proyecto.
- **P.** Large en ES vertical claro, XXX Large en EN horizontal claro, AX 5 en ES vertical oscuro. Muestras
  adicionales de demo y RTL. El contenido de prueba conserva sus nombres al cambiar el idioma de la interfaz.
  En vertical AX 5 el control de pestañas muestra un indicador de desbordamiento. Probar acceso a Servicios y
  desplazamiento por teclado y ayudas. Las capturas estáticas de carga no demuestran el final de la consulta.
- **D.** Pendiente de comprobación en dispositivo antes del candidato 20.7. Revisar Inspector, VoiceOver,
  Control por voz, Control por botón, teclado completo, multitarea, preferencias, contraste, puntero y medidas
  táctiles. Repetir tras estabilizar el flujo. Sin cierre integral ni aplazamiento formal de demo acordado.

## 20.7 · Conservar los datos ante un fallo de apertura

**E2.** 18 de diciembre, Develop en iPad A16 27.2 simulado, Xcode MCP 27.3. El primer fallo pide
conservar la instalación y evitar un segundo cobro. Al volver a fallar el título cambia a
«Los datos siguen sin abrirse». Un reintento correcto sale de este estado. No se ofrece reinicio
del almacén, restauración manual de archivos ni cambio de cuenta.

- **T2.** CounterEntryTests verifica las transiciones del primer fallo, reintento fallido y apertura,
  con la venta original y sin reiniciar Firebase. LocalizationResourceTests comprueba ES y EN.
- **C2.** El icono está oculto al lector. Encabezado de nivel 1 con foco accesible inicial, mensaje
  y botón con el mismo texto que el visible. El reintento mantiene el botón y solicita un anuncio
  del nuevo título por cada fallo sin mover el foco al principio. Tamaño mínimo de etiqueta 44 × 44 pt.
  Revisar que se oye el título inicial y el aviso al reintentar, incluso con varias ventanas.
- **P2.** Cuerpo y acción visibles completos en ambas variantes del iPad a Large ES claro vertical,
  XXX Large EN claro apaisado y AX 5 ES oscuro vertical. Contraste aumentado en Large de ambos temas.
  En iPhone 17e 27.2 AX 5 se requiere desplazamiento para terminar de leer y llegar al botón. La vista
  usa ScrollView y adapta las líneas al ancho. Pendiente comprobar movimiento y alcance reales.
- **Contraste.** Sobre los PNG originales, comparar el píxel de texto de mayor contraste con el fondo
  predominante de cada recorte por luminancia relativa sRGB. Coordenadas normalizadas al lado largo
  de 490 y redondeadas al píxel original. Muestras puntuales, no acreditan el mínimo de todos los
  glifos, controles o estados.

| Configuración | Zona de mensaje | Contraste | Zona del botón | Contraste del texto |
|---|---|---|---|---|
| Large ES claro | 64,244–276,264 | 19,54 a 1 | 146,274–193,291 | 16,40 a 1 |
| XXX Large EN claro | 130,168–360,196 | 20,72 a 1 | 220,204–270,222 | 16,51 a 1 |
| AX 5 ES oscuro | 55,214–278,340 | 21 a 1 | 114,353–228,378 | 15,09 a 1 |
| Large ES claro aumentado | 64,244–276,264 | 21 a 1 | 146,274–193,291 | 15,78 a 1 |
| Large ES oscuro aumentado | 64,244–276,264 | 21 a 1 | 146,274–193,291 | 13,16 a 1 |

**D2.** Equipo iOS, PLU-25, repetir al estabilizar la entrada y antes del candidato real. Faltan
Inspector, VoiceOver, Control por voz y por botón, teclado externo, giro, RTL, ventanas y ayudas
en iPad físico. No se provocó una avería en el dispositivo del salón. No se da por cerrado D.

| Estado | RenderPreview local |
|---|---|
| openinitial0 | `opening-failure-light-portrait-large-es-ipad-a16-2026-12-18-164846.png` |
| openretry0 | `retry-failed-light-portrait-large-es-ipad-a16-2026-12-18-164848.png` |
| openinitial1 | `opening-failure-light-landscape-left-xxx-large-en-ipad-a16-2026-12-18-164854.png` |
| openretry1 | `retry-failed-light-landscape-left-xxx-large-en-ipad-a16-2026-12-18-164856.png` |
| openinitial2 | `opening-failure-dark-portrait-ax-5-es-ipad-a16-2026-12-18-164901.png` |
| openretry2 | `retry-failed-dark-portrait-ax-5-es-ipad-a16-2026-12-18-164903.png` |
| openretry2compact | `retry-failed-dark-portrait-ax-5-es-iphone-17e-2026-12-18-164937.png` |
| openinitial0increase | `opening-failure-light-increased-contrast-portrait-large-es-ipad-a16-2026-12-18-164938.png` |
| openretry2increase | `retry-failed-dark-increased-contrast-portrait-large-es-ipad-a16-2026-12-18-164940.png` |

## 20.7 · Entrada durante el ensayo de archivos del 19 de diciembre

En la sesión Fran Archive Transfer (A16 simulado, 27.2) el centro de Email no abrió el teclado
en el primer intento. Funcionó el extremo sobre el texto. Reproducir con el teclado de pantalla
y con teclado físico antes de atribuirlo a la superficie táctil. El acceso a Copias desde Inventario
y el regreso a la barra se documentan en [R3 y R4](20-7-copias.md). Aunque se solicita el foco
de teclado y accesibilidad en Copias tras cerrar, la jerarquía marca Cerrar sesión. Mantener
2.4.3 pendiente y 2.5.8 limitado en PLU-25, equipo iOS, antes del candidato real.

## 20.7 · Entrada y aviso de pausa del 23 de diciembre

Xcode MCP 27.3. Previews del iPad A16 simulado con 27.2. `shell0` sin acceso de demo y
`shell3` con aviso de pausa. Sufijos -0 Large ES claro vertical, -1 XXX Large EN claro
horizontal, -2 AX 5 ES oscuro vertical. `shell2-0` invierte la disposición sin aviso.
En horizontal aparece la barra lateral y en AX 5 vertical se mantiene el desbordamiento de
pestañas. Revisar copias automáticas conserva el título completo en las tres muestras y
en dos líneas en `shell3-2compact`, iPhone 17e 27.2 simulado. En esta última queda poco
espacio para la lista. Verificar el desplazamiento del último producto y el foco en D.
Contraste puntual del texto en los tres originales del iPad, con el método de la
[matriz de Copias](20-7-copias.md), 20,36:1, 20,61:1 y 21:1 respectivamente.

En R7 del mismo registro, la barra del mini simulado muestra Copias de seguridad
(45,5 × 36 pt) antes de Cerrar sesión (44,5 × 36 pt). El árbol no indica el foco final.
Pendientes la superficie efectiva de ambas acciones, el anuncio al pausar y el retorno
con teclado y VoiceOver. Mantener 2.5.8 Limitado y 2.4.3 Pendiente en
[PLU-25](https://linear.app/plusprojects/issue/PLU-25), equipo iOS, al estabilizar la ruta
y antes del primer candidato de uso real.

El aviso de pausa se difiere mientras la operación manual ocupa el panel.
[Corrección y prueba de intención E5](20-7-copias.md). Las vistas conservan el diseño y los
textos de las capturas anteriores. Sigue pendiente escuchar la salida con ayudas en D.

## Capturas locales de la sesión

Nombres de los artefactos temporales en `ActionArtifacts/default/RenderPreview`. No son evidencia de uso físico.

| ID | Pantalla | Variante | Artefacto |
|---|---|---|---|
| cL | AppShellScreen | Large, es | `counter-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-170306.png` |
| cAX | AppShellScreen | AX 5, es | `counter-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-170307.png` |
| cX | AppShellScreen | XXX Large, en | `counter-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-170313.png` |
| fL | ApplicationOpeningFailureView | Large, es | `opening-failure-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-170328.png` |
| fAX | ApplicationOpeningFailureView | AX 5, es | `opening-failure-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-170329.png` |
| fX | ApplicationOpeningFailureView | XXX Large, en | `opening-failure-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-170333.png` |
| demoL | AppShellScreen | Large, es | `workday-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-170343.png` |
| rtl | AppShellScreen | Large, es | `counter-rtl-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-170344.png` |
| authL | AuthenticationRootScreen | Large, es | `authenticated-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-170357.png` |
| authAX | AuthenticationRootScreen | AX 5, es | `authenticated-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-170358.png` |
| authX | AuthenticationRootScreen | XXX Large, en | `authenticated-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-170404.png` |
| cAXready | Mostrador con productos | AX 5, es, 3 s | `counter-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-170642.png` |
| authAXready | Jornada vacía | AX 5, es, 3 s | `authenticated-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-170659.png` |

## Segunda serie tras la revisión

En las muestras verticales Large y RTL aparece el menú de acciones adicionales en la barra superior al cargar
productos. Verificar el acceso al alta desde ese menú y con teclado. Las vistas de raíz autenticada muestran
el inicio de la carga de productos con Inventario seleccionado.

| ID | Pantalla | Variante | Artefacto |
|---|---|---|---|
| cL2 | AppShellScreen | Large, es | `counter-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-171400.png` |
| cAX2 | AppShellScreen | AX 5, es | `counter-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-171400.png` |
| cX2 | AppShellScreen | XXX Large, en | `counter-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-171406.png` |
| fL2 | ApplicationOpeningFailureView | Large, es | `opening-failure-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-171421.png` |
| fAX2 | ApplicationOpeningFailureView | AX 5, es | `opening-failure-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-171421.png` |
| fX2 | ApplicationOpeningFailureView | XXX Large, en | `opening-failure-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-171427.png` |
| rtl2 | AppShellScreen | Large, es | `counter-rtl-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-171438.png` |
| authL2 | AuthenticationRootScreen | Large, es | `authenticated-counter-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-171453.png` |
| authAX2 | AuthenticationRootScreen | AX 5, es | `authenticated-counter-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-171453.png` |
| authX2 | AuthenticationRootScreen | XXX Large, en | `authenticated-counter-light-landscape-left-xxx-large-en-ipad-air-11-inch-m4-2026-12-17-171458.png` |

## Registro del flujo

| ID | Aplicabilidad | Justificación | Resultado | Método y artefacto | Dispositivo/iOS/configuración/fecha | Hallazgo y disposición | Revisor |
|---|---|---|---|---|---|---|---|
| 1.1.1 | Aplicable | Los iconos de pestaña y salida tienen nombre nativo. Verificar anuncio único. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.2.1 | N/A | Sin audio o vídeo grabado. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.2.2 | N/A | Sin vídeo pregrabado. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.2.3 | N/A | Sin vídeo con información visual. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.2.4 | N/A | Sin emisiones en directo. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.2.5 | N/A | Sin vídeo pregrabado. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.3.1 | Aplicable | Pestañas con selección única y error con título, descripción y acción. Revisar árbol. | Limitado | Preview P | E | Validar en D | Equipo |
| 1.3.2 | Aplicable | Recorrer salida, selección, búsqueda, alta y contenido. Verificar orden en barra y sidebar. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.3.3 | Aplicable | El error explica la acción sin apelar a posición o color. | Limitado | Preview P | E | Validar en D | Equipo |
| 1.3.4 | Aplicable | Probar giro y multitarea con sesión y selección conservadas. Mantener excepción de iPhone de ADR 0026. | Limitado | Preview P | E | Validar en D | Equipo |
| 1.3.5 | Condicional | Autorrelleno de credenciales en login preexistente. Revisar al entrar de nuevo. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.4.1 | Aplicable | Comprobar el anuncio de selección y diferenciación sin color. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.4.2 | N/A | Sin reproducción automática de audio. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.4.3 | Aplicable | Mensaje y botón del fallo de apertura medidos en los dos temas. Resto de la entrada pendiente. | Limitado | P2 | E2 | Validar en D y D2 | Equipo |
| 1.4.4 | Aplicable | Comprobar títulos, etiquetas de pestaña y reintento con tamaños ampliados. | Limitado | Preview P | E | Validar en D | Equipo |
| 1.4.5 | N/A | Sin imágenes que sustituyan texto. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.4.10 | Aplicable | Revisar redistribución, desplazamiento del error y ventanas estrechas. | Limitado | Preview P | E | Validar en D | Equipo |
| 1.4.11 | Aplicable | Medir contraste de selección, salida, símbolos y foco. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 1.4.12 | N/A | SwiftUI nativo sin marcado de espaciado modificable. Texto ampliado en 1.4.4. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.4.13 | Condicional | Comprobar ayudas nativas del puntero sobre herramientas. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.1.1 | Aplicable | Acceder a pestañas, salida, alta, búsqueda y reintento con teclado. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.1.2 | Aplicable | Verificar retorno al cerrar hojas, teclado y barra lateral. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.1.4 | N/A | Sin atajos propios de una letra. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 2.2.1 | N/A | Sin temporizador de decisión en apertura o selección. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 2.2.2 | Condicional | Verificar indicador de espera y Reducir movimiento. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.3.1 | Aplicable | Sin animaciones de destello añadidas. Verificar transiciones al abrir. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.1 | Condicional | Probar salto entre barra y contenido en iPad. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.2 | Aplicable | Verificar correspondencia de pestaña con título de destino y error. | Limitado | Preview P | E | Validar en D | Equipo |
| 2.4.3 | Aplicable | Recorrer login, primer destino, cambio de pestaña, logout y reintento. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.4 | Aplicable | La etiqueta de cada sección identifica su destino. Revisar Cobrar al entrar en Jornada. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.5 | Condicional | Barra de pestañas y lateral en anchuras compatibles. | Limitado | Preview P | E | Validar en D | Equipo |
| 2.4.6 | Aplicable | Nombres localizados de acciones y encabezados. Comprobar contexto al cambiar de sección. | Limitado | Preview P | E | Validar en D | Equipo |
| 2.4.7 | Aplicable | Comprobar indicador de foco en controles nativos. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.4.11 | Aplicable | Probar foco con buscador, teclado y multitarea. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.5.1 | Aplicable | Pestañas y botones de toque simple sin gesto complejo obligatorio. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.5.2 | Aplicable | Probar cancelación antes de soltar en salida y reintento. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.5.3 | Aplicable | Contrastar etiqueta y orden por Control por voz en ambos idiomas. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 2.5.4 | N/A | Sin activación por movimiento del dispositivo. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 2.5.7 | N/A | Sin acciones que exijan arrastrar. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 2.5.8 | Aplicable | Medir 44 × 44 pt efectivos, en particular salida, alta, pestañas y reintento. | Limitado | Preview P | E | Validar en D | Equipo |
| 3.1.1 | Aplicable | Catálogo ES/EN validado. Revisar pronunciación en dispositivo. | Limitado | Test T | E | Validar en D | Equipo |
| 3.1.2 | Condicional | Revisar marcas de producto y partes en otro idioma. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.1 | Aplicable | El foco por sí solo no debe cambiar la pestaña ni repetir la apertura. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.2 | Aplicable | Reintento y cambio de pestaña explícitos. Verificar transiciones con ayudas. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.2.3 | Aplicable | Orden estable por perfil e inicio nuevo al cambiar de sesión. | Limitado | Test T | E | Validar en D | Equipo |
| 3.2.4 | Aplicable | Consistencia de la salida entre pestañas y distinción del alta. | Limitado | Preview P | E | Validar en D | Equipo |
| 3.2.6 | Condicional | Si hay ayuda del sistema, comprobar ubicación estable. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.3.1 | Aplicable | Mensaje genérico de fallo de apertura separado de la denegación de identidad. | Limitado | Preview P | E | Validar en D | Equipo |
| 3.3.2 | Aplicable | Instrucciones para reintentar o pedir ayuda si persiste el fallo. | Limitado | Preview P | E | Validar en D | Equipo |
| 3.3.3 | Aplicable | Reintento explícito y aviso de conservar la instalación y no duplicar cobros. | Limitado | T2, P2 | E2 | Validar en D2 | Equipo |
| 3.3.4 | Condicional | Verificar que salir no confirma modificaciones. Pagos y stock conservan matrices propias. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.3.7 | Condicional | El reintento local conserva la ruta de apertura. Revisar reautenticación. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 3.3.8 | Aplicable | Verificar login y alternativa a biometría en dispositivo con ayudas. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 4.1.2 | Aplicable | Revisar nombres, rol y selección de Tab, Button y controles de barra en Inspector. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
| 4.1.3 | Aplicable | Comprobar foco inicial y aviso tras cada fallo, sin duplicados al reabrir. | Pendiente | Manual pendiente | E | Validar en D | Equipo |
