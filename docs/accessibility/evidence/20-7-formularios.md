# 20.7 · Formularios de inventario, catálogo y documento

17 de diciembre de 2026. QA local parcial. Este registro compara las superficies modificadas con
las matrices de cada recorrido. Conserva los resultados históricos y las deudas sin observar.
La revisión de cada criterio de la tabla se aplica a los tres recorridos salvo indicación expresa.

## E · Entorno, responsable y alcance

- **I**. [Producto](09-4-product-screens.md) y [ajuste](09-6-stock-adjustment.md), PLU-54 y PLU-57.
  [Inventario](20-3-inventory.md) conserva su propia cobertura de lista y búsqueda.
- **C**. [Servicio](10-5-service-screens.md) y retorno de [producto vinculado](10-6-linked-product-selector.md),
  PLU-65 y PLU-67. El tipo profesional o producto determina el vínculo de stock. Las categorías
  comerciales que Fran quiere crear seguirán siendo independientes de este selector.
- **F**. [Selección de documento](13-5-billing-selection-form.md), PLU-101. El historial, la entrega
  de PDF y el correo conservan la evidencia de [20.5](20-5-documentos.md). La recuperación de una
  familia guardada comparte el selector pero no edita un destinatario.
- Equipo iOS, tras estabilizar los flujos con Fran y antes del primer candidato de uso real.
  Sigue abierta la validación de [dictado de catálogo](20-3a-dictation.md) y de
  [facturación](20-4a-checkout-dictation.md). Estos resultados no cierran ningún issue.

## P · Previews

Xcode MCP 27.3. iPad Air M4 de 11 pulgadas e iPhone 17e simulados con 27.2. Datos sintéticos.
Nombre base de cada PNG en FranAlonso-20.7-areas fuera del repositorio. Salvo la serie contrast, el sufijo 0 indica Large
claro en español vertical. El 1 indica XXX Large claro en inglés con contraste aumentado en
iPad apaisado. El 2 indica AX 5 oscuro en español vertical. La serie contrast usa AX 5 oscuro en inglés con contraste aumentado. El texto de los datos de muestra
no se traduce con la interfaz. Comparación de encuadres iniciales, sin atribuirles desplazamiento,
medición táctil, locución ni lectura del PDF.

- I. beforeproduct2 y beforeservice2 compartían «Nuevo». phoneproduct2 y phoneedit2 identifican
  producto y acción con la barra compacta y los botones originales. El título de ajuste se mantiene.
  phonedirection2 repetía «Tipo de ajuste». finaldirection2 muestra un encabezado, ambas filas,
  la marca de Salida y el consejo completo sobre el envase. El ejemplo aislado usa estado constante.
- C. finalservice2 y finallink2 distinguen alta y edición. El ejemplo del nombre ya no se corta.
  El campo mantiene el rótulo Nombre comercial. En finaltype2 se lee el aviso antes de cambiar de
  producto a profesional. El selector de moneda queda parcialmente fuera del encuadre. Esta muestra
  aislada solo sirve para disposición, sin simular la escritura ni el borrado del vínculo.
- F. beforebill2 solo mostraba la elección actual. finalbill2 muestra el comienzo del aviso en el
  tamaño máximo. Desplazar para terminar de leerlo y elegir. Comprobar que escoger Factura de nuevo
  no toca el borrador y que el aviso no aparece al recuperar un documento existente.

Las muestras before son la línea base. phone identifica la primera iteración con rótulos duplicados
en direction, type y bill y un campo de servicio sin ejemplo en tamaño accesible. Las muestras final
las sustituyen en esos estados. No hubo cambios posteriores en el formulario de producto.
En iPad se revisaron las tres variantes de alta de producto, alta de servicio, ajuste y factura
de mostrador. ipadstock1 e ipadstock2 se quedaron en carga. livestock1 y livestock2 muestran el
formulario cargado. En ipadcounter2 caben las dos opciones y el aviso en AX 5. Las muestras live
de edición, tipo, sentido y ticket complementan las fotos iniciales. liverecovery1 y liverecovery2
parten de un ticket guardado. Falta cambiar allí a factura. El aviso de borrado queda fuera de
la recuperación por la condición isEditing. El prefijo live indica únicamente el modo de preview
interactivo con espera de un segundo. No implica activación de servicios.

Se conservan los nombres originales de RenderPreview en la tabla de artefactos.

Las imágenes de C y F descritas arriba preceden al hallazgo R. El prefijo final identifica la
corrección del encabezado repetido, anterior a la estabilización de las filas. Para ver el último
estado de C y F se usan stable y contrast en iPad y narrow en iPhone. Las variantes de recuperación
y los formularios de I no dependen de la corrección incremental.

En stablecounter2 y contrastcounter2 se ven aviso, ticket y factura sobre la banda de dictado.
En stabletype2 y contrasttype2 se ven completos tipo, aviso y moneda. En narrowbill2, narrowlink2 y
narrowservice2 hay que desplazarse para terminar de leer la advertencia y llegar a las opciones.
Se comprobó la disposición inicial. Falta completar el recorrido con teclado y ayudas en ventana estrecha.

### Contraste de la marca de selección

Muestreo en PNG sRGB de Xcode. En el 16 % derecho de cada captura de las filas se tomó el color
más frecuente de la marca con rojo al menos 36 niveles por encima del verde y el fondo interior
de la fila. Cociente de luminancias relativas sRGB ajustadas en 0,05, incluido el rasterizado.
Valores aproximados por imagen. Sin inferencias sobre el foco, estados desactivados o todos los textos.

| Muestra | Marca | Fondo | Relación |
|---|---|---|---|
| stabletype0 | #7B2F70 | #FFFFFF | 8,46 a 1 |
| stabletype1 | #6B1F5D | #FFFFFF | 10,61 a 1 |
| stabletype2, stablecounter2, finaldirection2 | #E49ACE | #1C1C1E | 7,95 a 1 |
| contrasttype2, contrastcounter2, contrastdirection2 | #F4B2DF | #242426 | 9,06 a 1 |

## T · Caracterización y semántica

- I. StockAdjustmentViewModelTests cambia de dirección sin guardar. Al confirmar una salida de una
  unidad y repetir el guardado queda un único movimiento de −1. La lectura de 7 se prepara en el doble
  de prueba. El momento en que se agota el envase lo reconoce Fran.
- C. ServiceFormProductSelectionTests verifica cambios de tipo, vínculo y bloqueo durante operaciones.
  Un aviso previo explica la desvinculación. El producto permanece en inventario.
- F. BillingSelectionViewModelTests recorre los seis campos escritos. Repetir Factura los mantiene.
  Pasar a Ticket y volver deja los campos vacíos antes de cualquier nueva precarga. No se prepara
  documento ni se consulta la autoridad. El aviso es informativo, sin confirmación adicional ni deshacer.

## R · Toques en demo sintética de Jornada

DeviceInteractionSynthesize en el iPad simulado de E, Develop, ES y tamaño del sistema. Solo datos
de demostración. Cada sufijo de esta sección identifica una jerarquía y una imagen temporales de Xcode.
Lectura de marcos y estado Selected, sin extrapolar a toda la superficie de toque o a la locución.
La ocultación de la etiqueta visual repetida mantiene en la jerarquía un título de sección y botones
individuales con el nombre de la opción. No se usaron permisos, terminal, correo ni servicios reales.

Primera prueba con prefijo Fran QA Forms. Filas de 548 × 74 pt.

- I. 23_25_44_671, 23_25_48_675, 23_25_49_888 y 23_25_51_065. De Entrada a Salida se ve el
  consejo completo, al volver a Entrada se retira. Tras cancelar quedan 8 unidades.
- C. 23_26_00_614, 23_26_04_571, 23_26_05_663, 23_26_10_718, 23_26_16_603, 23_26_17_675,
  23_26_18_758 y 23_26_27_719. Tras cambiar a Profesional y volver a Producto se requiere elegir
  producto. De euro a dólar y de vuelta a euro. Descartado sin guardar.
- F. 23_26_50_663, 23_26_54_851, 23_27_02_067, 23_27_07_858, 23_27_09_107, 23_27_10_308,
  23_27_11_512, 23_27_16_955 y 23_27_18_338. Pasar de Ticket a Factura y volver. Tras cancelar
  y cerrar, la venta sigue pagada a falta de documento.

Se detectó que al insertar o retirar el aviso antes de la selección en C y F se desplazaban 52 pt
las dos filas. En C el centro de Profesional pasaba de y 622 a 570. En F el centro de Factura pasaba
de y 659 a 711. En ambos casos el punto anterior quedaba en la opción contraria. La corrección
mantiene el texto en ambas selecciones durante la edición. El aviso describe el efecto de pasar de
una opción a la otra. La ayuda I queda después de la elección, sin desplazar las filas.

Repetición con prefijo Fran QA Stable. La explicación está antes de la selección con ambos valores.
Las dos filas de cada control se mantuvieron en su sitio al repetir el toque.

- C. 23_29_26_253, 23_29_33_578, 23_29_34_668, 23_29_35_737, 23_29_36_803 y 23_29_44_502.
  Desde un producto asociado, dos toques en (410, 622) mantienen Profesional. Producto en (410, 696)
  vuelve sin vínculo. Cambios descartados. Filas de 548 × 74 pt.
- F. 23_29_57_312, 23_29_58_649, 23_29_59_829, 23_30_00_988, 23_30_02_238 y 23_30_03_546.
  Dos toques en (410, 729.5) mantienen Factura. Ticket en (410, 655.5) vuelve sin desplazar las
  filas de 548 × 74 pt. Tras cancelar, la venta sigue pendiente de documento. Sin solicitudes.
- La primera iteración muestreó también dos puntos por opción de F, con 44 pt de separación
  en cada eje. Esta medición es anterior al cambio de posición. Las comprobaciones posteriores
  se centraron en la selección repetida. Queda por medir toda la zona operable con la versión final.

## D · Pendientes en el dispositivo

Ensayar I, C y F en el mostrador con teclado completo, puntero, VoiceOver, Control por voz y Control
por botón. Medir con Inspector, probar RTL, negrita, ventanas estrechas, rotación, texto en vivo,
transparencia y movimiento reducidos y distinción sin color. Leer el encabezado y la selección,
pasar por cada aviso antes de cambiar de opción y comprobar foco al actualizar la lista. Volver de una
validación fallida y de cancelar. Repetir con dictado disponible y sin permiso. Revisar la lectura
de cada etiqueta oculta visualmente por el encabezado visible y que el final de la hoja se alcance
con la banda de dictado y el teclado presentes. No se da por aceptada la superficie de 44 × 44 pt
por la sola presencia del marco en el código.

## Registro de criterios por recorrido

| ID | Aplicabilidad | Justificación | Resultado | Método y artefacto | Dispositivo/iOS/configuración/fecha | Hallazgo y disposición | Revisor |
|---|---|---|---|---|---|---|---|
| 1.1.1 | Aplicable | Iconos de cerrar y guardar con nombre en I y C. Comprobar marca de selección y dictado en los tres recorridos. | Limitado | Código y P o T | E | Completar D | Equipo iOS |
| 1.2.1 | N/A | No se reproduce audio ni vídeo. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.2.2 | N/A | Sin vídeo pregrabado. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.2.3 | N/A | Sin vídeo con información visual. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.2.4 | N/A | No se emite contenido audiovisual en directo. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.2.5 | N/A | Sin vídeo pregrabado. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.3.1 | Aplicable | Títulos del formulario, encabezados de sección, selección nativa y campos asociados. Revisar rotor y posibles repeticiones. | Limitado | Código y P o T | E | Completar D | Equipo iOS |
| 1.3.2 | Aplicable | Comprobar lectura de los avisos antes de cambiar tipo en C o documento en F. En I recorrer el consejo tras elegir Salida. | Pendiente | D pendiente | E | Completar D | Equipo iOS |
| 1.3.3 | Aplicable | Instrucciones por nombre de opción y momento de consumo, sin referencias espaciales. | Limitado | Código y P o T | E | Completar D | Equipo iOS |
| 1.3.4 | Aplicable | iPhone solo vertical por ADR 0026. iPad en P, pendiente giro en edición y ventana estrecha con teclado. | A/No pasa — excepción de producto aceptada | ADR 0026 y P | E | Excepción iPhone. Probar iPad en D | Equipo iOS |
| 1.3.5 | Aplicable | Aplicable en F al destinatario con tipos de contenido existentes. I y C sin datos personales. | Pendiente | D pendiente | E | Completar D | Equipo iOS |
| 1.4.1 | Aplicable | Marca nativa de selección, texto del aviso y errores escritos. Verificar distinción sin color. | Limitado | Código y P o T | E | Completar D | Equipo iOS |
| 1.4.2 | N/A | Sin reproducción automática de audio. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.4.3 | Aplicable | Medir texto, ayuda, títulos y marcadores sobre sus fondos en cuatro combinaciones de apariencia y contraste. | Pendiente | D pendiente | E | Completar D | Equipo iOS |
| 1.4.4 | Aplicable | P cubre títulos y secciones con tamaños hasta AX 5. Completar desplazamiento y cambio de tamaño en ejecución. | Limitado | Código y P o T | E | Completar D | Equipo iOS |
| 1.4.5 | N/A | Sin imágenes que sustituyan texto. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.4.10 | Aplicable | Opciones en filas y textos de varias líneas. Revisar avisos, última opción y acciones inferiores con teclado y en multitarea. | Limitado | Código y P o T | E | Completar D | Equipo iOS |
| 1.4.11 | Aplicable | Muestreo parcial de la marca de selección. Medir contorno de foco y demás controles con Inspector. | Limitado | P | E | Completar D | Equipo iOS |
| 1.4.12 | N/A | SwiftUI nativo sin marcado que permita ajustar el espaciado. Revisar 1.4.4 y 1.4.10. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 1.4.13 | Condicional | Probar ayuda nativa de las barras y puntero, posibilidad de ocultarla y permanencia. | Pendiente | D pendiente | E | Completar D | Equipo iOS |
| 2.1.1 | Aplicable | Activar cada fila, editar, confirmar y cancelar por teclado sin usar el dictado. | Pendiente | D pendiente | E | Completar D | Equipo iOS |
| 2.1.2 | Aplicable | Entrar y salir del selector de producto y las hojas sin atrapar teclado ni foco. | Pendiente | D pendiente | E | Completar D | Equipo iOS |
| 2.1.4 | N/A | Sin atajos propios de una letra. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 2.2.1 | N/A | Los formularios manuales carecen de tiempo límite. Los permisos de voz tienen su registro aparte. | — | Alcance | E | Sin límite temporal | Equipo iOS |
| 2.2.2 | Condicional | Probar estabilidad al actualizar el catálogo o cargar datos y con reducir movimiento activo. | Pendiente | D pendiente | E | Completar D | Equipo iOS |
| 2.3.1 | Aplicable | No se añaden destellos. Comprobar las transiciones de carga y error. | Limitado | Código y P o T | E | Completar D | Equipo iOS |
| 2.4.1 | Condicional | Navegar por encabezados y saltar a los campos desde la barra y el selector. | Pendiente | D pendiente | E | Completar D | Equipo iOS |
| 2.4.2 | Aplicable | I y C distinguen acción y entidad a tamaño accesible. Verificar anuncio del título de la hoja de F. | Limitado | Código y P o T | E | Completar D | Equipo iOS |
| 2.4.3 | Aplicable | Seguir foco al aparecer o desaparecer la ayuda en I, al cambiar campos, al validar y al volver de elegir producto. | Pendiente | D pendiente | E | Completar D | Equipo iOS |
| 2.4.4 | Aplicable | Comprobar propósito de Ajustar stock en I, producto vinculado en C y recuperación en F. | Limitado | Código y P o T | E | Completar D | Equipo iOS |
| 2.4.5 | Condicional | Formularios dentro de un proceso. Confirmar rutas desde las listas y el detalle pagado. | Pendiente | D pendiente | E | Completar D | Equipo iOS |
| 2.4.6 | Aplicable | Encabezados de ajuste, tipo, moneda y documento. Comprobar índice del lector con datos largos. | Limitado | Código y P o T | E | Completar D | Equipo iOS |
| 2.4.7 | Aplicable | Verificar foco de teclado y de ayudas en controles habilitados y bloqueados. | Pendiente | D pendiente | E | Completar D | Equipo iOS |
| 2.4.11 | Aplicable | Comprobar que teclado, búsqueda y banda de dictado no ocultan la fila activa. | Pendiente | D pendiente | E | Completar D | Equipo iOS |
| 2.5.1 | Aplicable | Opciones de toque simple, sin gestos compuestos ni trazado. | Limitado | Código y P o T | E | Completar D | Equipo iOS |
| 2.5.2 | Aplicable | Soltar fuera de cada opción y verificar que no cambia la selección ni se pierde el borrador. | Pendiente | D pendiente | E | Completar D | Equipo iOS |
| 2.5.3 | Aplicable | Probar nombres visibles en Control por voz, incluidas moneda, Salida y Ticket. | Pendiente | D pendiente | E | Completar D | Equipo iOS |
| 2.5.4 | N/A | Sin activación por movimiento del dispositivo. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 2.5.7 | N/A | Sin acciones que exijan arrastrar. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 2.5.8 | Aplicable | Filas de 548 × 74 pt en R. Medir área efectiva, separación y barra en Inspector y dispositivo. | Limitado | Código y R | E | Completar D | Equipo iOS |
| 3.1.1 | Aplicable | Localización ES/EN en P y catálogo compilado en T. Comprobar pronunciación con lector. | Limitado | Código y P o T | E | Completar D | Equipo iOS |
| 3.1.2 | Condicional | Revisar nombres de marca, monedas y destinatarios en otro idioma. | Pendiente | D pendiente | E | Completar D | Equipo iOS |
| 3.2.1 | Aplicable | Enfocar una fila no debe seleccionarla, retirar el vínculo ni borrar datos. | Pendiente | D pendiente | E | Completar D | Equipo iOS |
| 3.2.2 | Aplicable | Selección explícita en I, C y F. En R las opciones de C y F conservan posición al repetir un toque. | Limitado | Código, T y R | E | Completar D | Equipo iOS |
| 3.2.3 | Aplicable | Conservar orden de campos y ubicación de las acciones al cambiar de estado. | Limitado | Código y P o T | E | Completar D | Equipo iOS |
| 3.2.4 | Aplicable | Mismo control nativo en los cuatro selectores binarios. La elección de producto sigue siendo una lista. | Limitado | Código y P o T | E | Completar D | Equipo iOS |
| 3.2.6 | Condicional | Verificar que ayudas de sistema y dictado permanecen localizables. | Pendiente | D pendiente | E | Completar D | Equipo iOS |
| 3.3.1 | Aplicable | Recorrer errores de unidades y motivo, vínculo no disponible y primer campo fiscal obligatorio. | Pendiente | D pendiente | E | Completar D | Equipo iOS |
| 3.3.2 | Aplicable | I aclara el momento de la salida. C y F anticipan el efecto del cambio. Verificar lectura antes de activar. | Limitado | Código y P o T | E | Completar D | Equipo iOS |
| 3.3.3 | Aplicable | Corregir cantidad, precio, vínculo y destinatario tras error sin repetir la operación. | Pendiente | D pendiente | E | Completar D | Equipo iOS |
| 3.3.4 | Aplicable | Confirmación del ajuste y guardado siguen separados de la elección. C y F avisan pero no hay deshacer del cambio de tipo. | Limitado | Código y P o T | E | Completar D | Equipo iOS |
| 3.3.7 | Aplicable | T verifica conservación al repetir Factura y limpieza al elegir Ticket. Revisar reintroducción en los reintentos de I, C y F. | Limitado | Código y P o T | E | Completar D | Equipo iOS |
| 3.3.8 | N/A | El recorrido comienza con sesión autorizada. Sin reto nuevo de autenticación en estas pantallas. | — | Inspección del alcance | E | Sin función asociada | Equipo |
| 4.1.2 | Aplicable | En R se distinguen los nombres de las opciones, botones y selección. Verificar lectura, contexto y bloqueo con ayudas. | Limitado | Código y R | E | Completar D | Equipo iOS |
| 4.1.3 | Aplicable | Probar anuncios de validación, guardado, retirada del vínculo y cambio de destinatario, sin locuciones duplicadas. | Pendiente | D pendiente | E | Completar D | Equipo iOS |

## Artefactos de las 72 previews

| Muestra | Original local de Xcode |
|---|---|
| beforearchive2 | `stored-invoice-dark-portrait-ax-5-es-iphone-17e-2026-12-17-231213.png` |
| beforebill2 | `invoice-form-dark-portrait-ax-5-es-iphone-17e-2026-12-17-231133.png` |
| beforecatalog2 | `servicelistscreen-line-135-dark-portrait-ax-5-es-iphone-17e-2026-12-17-231303.png` |
| beforeinventory2 | `productlistscreen-line-188-dark-portrait-ax-5-es-iphone-17e-2026-12-17-231242.png` |
| beforelink2 | `edit-product-dark-portrait-ax-5-es-iphone-17e-2026-12-17-231159.png` |
| beforeproduct2 | `create-dark-portrait-ax-5-es-iphone-17e-2026-12-17-231149.png` |
| beforeservice2 | `create-dark-portrait-ax-5-es-iphone-17e-2026-12-17-231116.png` |
| beforestock2 | `adjustment-dark-portrait-ax-5-es-iphone-17e-2026-12-17-231053.png` |
| finalbill2 | `invoice-form-dark-portrait-ax-5-es-iphone-17e-2026-12-17-232053.png` |
| finaldirection2 | `choices-dark-portrait-ax-5-es-iphone-17e-2026-12-17-232022.png` |
| finallink2 | `edit-product-dark-portrait-ax-5-es-iphone-17e-2026-12-17-232112.png` |
| finalservice2 | `create-dark-portrait-ax-5-es-iphone-17e-2026-12-17-232111.png` |
| finaltype2 | `choices-dark-portrait-ax-5-es-iphone-17e-2026-12-17-232037.png` |
| ipadcounter0 | `counter-invoice-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-232225.png` |
| ipadcounter1 | `counter-invoice-light-increased-contrast-landscape-left-xxx-large-en-plus-1-2026-12-17-232240.png` |
| ipadcounter2 | `counter-invoice-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-232248.png` |
| ipadproduct0 | `create-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-232146.png` |
| ipadproduct1 | `create-light-increased-contrast-landscape-left-xxx-large-en-plus-1-2026-12-17-232238.png` |
| ipadproduct2 | `create-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-232246.png` |
| ipadservice0 | `create-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-232217.png` |
| ipadservice1 | `create-light-increased-contrast-landscape-left-xxx-large-en-plus-1-2026-12-17-232239.png` |
| ipadservice2 | `create-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-232247.png` |
| ipadstock0 | `adjustment-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-232203.png` |
| ipadstock1 | `adjustment-light-increased-contrast-landscape-left-xxx-large-en-plus-1-2026-12-17-232239.png` |
| ipadstock2 | `adjustment-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-232246.png` |
| livedirection0 | `choices-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-232346.png` |
| livedirection1 | `choices-light-increased-contrast-landscape-left-xxx-large-en-plus-1-2026-12-17-232319.png` |
| livedirection2 | `choices-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-232335.png` |
| liveedit0 | `edit-inactive-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-232347.png` |
| liveedit1 | `edit-inactive-light-increased-contrast-landscape-left-xxx-large-en-plus-1-2026-12-17-232321.png` |
| liveedit2 | `edit-inactive-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-232337.png` |
| livelink0 | `edit-product-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-232349.png` |
| livelink1 | `edit-product-light-increased-contrast-landscape-left-xxx-large-en-plus-1-2026-12-17-232323.png` |
| livelink2 | `edit-product-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-232339.png` |
| liverecovery1 | `saved-document-family-choice-light-increased-contrast-landscape-left-xxx-large-en-plus-1-2026-12-17-232326.png` |
| liverecovery2 | `saved-document-family-choice-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-232342.png` |
| livestock1 | `adjustment-light-increased-contrast-landscape-left-xxx-large-en-plus-1-2026-12-17-232305.png` |
| livestock2 | `adjustment-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-232332.png` |
| liveticket0 | `ticket-selection-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-232351.png` |
| liveticket1 | `ticket-selection-light-increased-contrast-landscape-left-xxx-large-en-plus-1-2026-12-17-232324.png` |
| liveticket2 | `ticket-selection-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-232341.png` |
| livetype0 | `choices-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-232344.png` |
| livetype1 | `choices-light-increased-contrast-landscape-left-xxx-large-en-plus-1-2026-12-17-232312.png` |
| livetype2 | `choices-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-232334.png` |
| phonebill2 | `invoice-form-dark-portrait-ax-5-es-iphone-17e-2026-12-17-231810.png` |
| phonedirection2 | `choices-dark-portrait-ax-5-es-iphone-17e-2026-12-17-231737.png` |
| phoneedit2 | `edit-inactive-dark-portrait-ax-5-es-iphone-17e-2026-12-17-231852.png` |
| phonelink2 | `edit-product-dark-portrait-ax-5-es-iphone-17e-2026-12-17-231852.png` |
| phoneproduct2 | `create-dark-portrait-ax-5-es-iphone-17e-2026-12-17-231825.png` |
| phoneservice2 | `create-dark-portrait-ax-5-es-iphone-17e-2026-12-17-231841.png` |
| phonetype2 | `choices-dark-portrait-ax-5-es-iphone-17e-2026-12-17-231755.png` |
| contrastcounter2 | `counter-invoice-dark-increased-contrast-portrait-ax-5-en-ipad-air-11-inch-m4-2026-12-17-233312.png` |
| contrastdirection2 | `choices-dark-increased-contrast-portrait-ax-5-en-ipad-air-11-inch-m4-2026-12-17-233300.png` |
| contrasttype2 | `choices-dark-increased-contrast-portrait-ax-5-en-ipad-air-11-inch-m4-2026-12-17-233243.png` |
| narrowbill2 | `invoice-form-dark-portrait-ax-5-es-iphone-17e-2026-12-17-233333.png` |
| narrowlink2 | `edit-product-dark-portrait-ax-5-es-iphone-17e-2026-12-17-233326.png` |
| narrowservice2 | `create-dark-portrait-ax-5-es-iphone-17e-2026-12-17-233324.png` |
| stablecounter0 | `counter-invoice-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-233154.png` |
| stablecounter1 | `counter-invoice-light-increased-contrast-landscape-left-xxx-large-en-plus-1-2026-12-17-233222.png` |
| stablecounter2 | `counter-invoice-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-233235.png` |
| stablelink0 | `edit-product-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-233135.png` |
| stablelink1 | `edit-product-light-increased-contrast-landscape-left-xxx-large-en-plus-1-2026-12-17-233220.png` |
| stablelink2 | `edit-product-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-233233.png` |
| stableservice0 | `create-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-233043.png` |
| stableservice1 | `create-light-increased-contrast-landscape-left-xxx-large-en-plus-1-2026-12-17-233211.png` |
| stableservice2 | `create-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-233230.png` |
| stableticket0 | `ticket-selection-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-233157.png` |
| stableticket1 | `ticket-selection-light-increased-contrast-landscape-left-xxx-large-en-plus-1-2026-12-17-233223.png` |
| stableticket2 | `ticket-selection-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-233237.png` |
| stabletype0 | `choices-light-portrait-large-es-ipad-air-11-inch-m4-2026-12-17-233116.png` |
| stabletype1 | `choices-light-increased-contrast-landscape-left-xxx-large-en-plus-1-2026-12-17-233218.png` |
| stabletype2 | `choices-dark-portrait-ax-5-es-ipad-air-11-inch-m4-2026-12-17-233232.png` |
