# 20.3 · Crear, editar, eliminar y buscar categorías

## E · Alcance y responsables

18 de diciembre de 2026. Evidencia local parcial de Inventario, Servicios, sus hojas de categorías y búsqueda
manual al cobrar. No extiende la validación a dictado, venta o factura. Equipo iOS, con seguimiento en
[PLU-54](https://linear.app/plusprojects/issue/PLU-54), [PLU-65](https://linear.app/plusprojects/issue/PLU-65) y [PLU-79 en caja](11-6-sale-service-selector.md).
La [propuesta](../../progress/20-3-categorias-propuesta.md) delimita este incremento. La prueba física D es
obligatoria tras la revisión de Fran y antes del primer candidato de uso real. Sin cierre de deuda.

- C. Inspección de SwiftUI, recursos nativos y catálogos ES/EN. El texto introducido por Fran es literal.
- T. [Pruebas locales](../../../FranAlonsoTests/CatalogueCategoryTests.swift) con Swift Testing y SwiftData.
- D. En el iPad de 9.ª generación y en teléfono compatible, probar VoiceOver, rotor, Control por voz y por
  botón, teclado y puntero. Recorrer alta vacía, duplicado, búsqueda sin coincidencias, edición con activos
  e inactivos, elementos ocupados, quitar, cancelar, guardar y retorno a la búsqueda. Verificar homónimos,
  nombres largos, desplazamiento y foco después de filtrar. Medir objetivos, contraste normal y aumentado,
  color, movimiento y transparencia reducidos, RTL, ventanas y rotación. Registrar hallazgos por criterio.
  Las pruebas automáticas y las capturas no verifican el uso de ayudas.

## H · Reasignación de servicios · 26 de diciembre de 2026

[Alcance](../../progress/20-3-traslado-servicios.md). Seguimiento en PLU-65 y PLU-54, con PLU-79
para la búsqueda al cobrar. Equipo iOS tras el feedback y estabilización, antes del primer candidato
para uso real. H complementa G y la matriz de E sin dar por superadas las comprobaciones físicas.

- C y T · 3.2.2, 3.3.1–4 y 3.3.7. Sin destino se explica cómo crear otra categoría de servicios.
  Elegir no guarda. El resumen distingue productos de servicios, incluye el total y los inactivos
  si los hay y permite conservar o cambiar el destino. Un fallo de escritura conserva la elección.
  Si el catálogo ha cambiado, la revisión queda sin confirmación y se ofrece recargar.
  [Pruebas](../../../FranAlonsoTests/CatalogueCategoryTests.swift) con filtro y destino ocupado.
- C · 1.3.1, 2.4.3, 2.4.6, 2.5.3 y 4.1.2–3. Encabezado agrupado y foco diferenciado en elección y
  confirmación. Ayuda en los destinos. Al cancelar se solicita foco en la acción de revisión. Al
  terminar se solicita foco en el resultado agrupado con origen, cantidad trasladada y destino.
  No hay anuncio adicional del borrado. Error con texto y anuncio si el foco ya estaba allí.
- P · 1.4.4 y 1.4.10. RenderPreview en Develop, iPad mini A20 Pro simulado 27.2. Horas de los PNG
  del 26 de diciembre. Large ES claro vertical estándar, XXX Large EN oscuro apaisado y AX 5 ES
  claro vertical. Las dos últimas variantes con contraste aumentado.

| Estado | Large | XXX Large | AX 5 |
|---|---|---|---|
| Servicios sin otro grupo | 012352 | 012358 | 012403 |
| Elegir destino de servicios | 012413 | 012418 | 012423 |
| Confirmar servicios | 012434 | 012439 | 012444 |
| Resultado de servicios | 012809 | 012814 | 012819 |
| Catálogo cambiado | 012517 | 012523 | 012528 |
| Elegir destino de productos | 012558 | 012603 | 012607 |
| Confirmar productos | 012538 | 012543 | 012548 |

En AX 5 el destino largo y la acción de mover servicios ocupan dos líneas. Los tres servicios,
el inactivo incluido, la acción de conservar y el aviso de recarga se leen en sus respectivos
estados. Sin solapamientos ni elipsis en esas muestras. La lista de miembros continúa por debajo
del área visible. P no mide la hoja en uso. El resultado se repitió tras la corrección del contador.
Las demás vistas no muestran el directorio y el ajuste de desplazamiento solo sucede al volver.
RenderPreview necesitó reintentos por un fallo de compilación de esquema y por
`__designTimeSelection` en la instrumentación. Se inspeccionaron los PNG obtenidos al reintentar.

**P2 · 1.4.3.** En Large claro, el contador nativo de miembros del destino dio 4,35 a 1
en 012454 (#797979 sobre blanco). Se sustituyó por un número en TextPrimary. El botón tiene
como etiqueta el nombre literal y como valor la cantidad localizada, incluido el cero.
Muestras antes y después en sRGB, sin redimensionar. Conversión a BMP con sips para la lectura.
Máximo contraste del trazo del 3 respecto al fondo dominante del recorte, luminancia relativa sRGB.

| PNG | Recorte en píxeles | Texto y fondo | Contraste |
|---|---|---|---|
| 012809 | 882,645 a 948,700 | #121214 y #FFFFFF | 18,71 a 1 |
| 012814 | 1410,700 a 1460,765 | #FFFFFF y #242426 | 15,49 a 1 |
| 012819 | 877,1340 a 930,1420 | #000000 y #FFFFFF | 21,00 a 1 |

### H · Recorrido en la hoja del simulador

DeviceInteractionSynthesize en el mismo simulador vertical, Develop en español. Demo de mostrador
aislada con datos ficticios. Capturas y jerarquías de «Revisar Categorías De Servicios Demo».
La primera sesión caducó antes de instalar. El ensayo se hizo en otra sesión, ya cerrada.

- 01_23_45_386. Inicio sin categorías. En 01_23_56_324 ya aparece el destino creado.
  En 01_24_13_050 figuran el destino y el origen con dos servicios. La segunda sesión muestra
  explícitamente los valores 0 y 2.
- 01_24_19_904 y 01_24_22_976. La confirmación aparece al elegir destino. Resumen agrupado con
  origen, cantidad y destino. Cambiar, conservar y confirmar exponen botones de 508 × 74 pt. El botón
  de barra Cancelar tiene marco de 93,5 × 36 pt. Pendiente comprobar sus límites táctiles efectivos.
- 01_24_29_675. Conservar vuelve con ambos seleccionados y el botón de revisión visible. La etiqueta
  del nombre quedó bajo la barra hasta desplazar arriba en 01_24_33_882. Muestras anteriores al ajuste
  de desplazamiento de retorno y al cambio de contador en el directorio.
- 01_24_44_970, 01_24_48_852 y 01_24_51_901. Cambiar destino vuelve a la elección. Al elegir de
  nuevo y confirmar, resultado agrupado con dos servicios trasladados. 01_24_55_029 y 01_24_59_457.
  Al abrir el destino se conservan ambos servicios y precios y se explica cómo crear otro grupo.

**P3 · 2.4.3 y 2.4.11.** Tras retirar el anclaje superior al cancelar se repitió el recorrido
«Servicio retorno y contador» en el mismo simulador en vertical. Sesión cerrada.
En 01_29_37_548 las filas de destino y origen muestran valores accesibles 0 y 2. En 01_29_50_882
al conservar y en 01_30_01_674 al cancelar desde la barra se ven el rótulo y el botón de revisión
en las posiciones iniciales de 01_29_40_759. Se mantienen los dos servicios seleccionados.
En 01_30_08_590 y 01_30_12_412 se confirma el traslado y el destino queda con valor 2.

D sigue pendiente. Probar con VoiceOver la transición entre los dos resúmenes, el recuento en
destino, ambos retornos y la recuperación tras error. Incluir teclado, rotor, Control por voz y por
botón, puntero, objetivos táctiles, desplazamiento, otras ventanas, RTL, contraste y preferencias
en el iPad objetivo y teléfono. Sin Inspector ni validación integral.

POST independiente de accesibilidad favorable para la demo parcial. Se revisaron los 21 PNG de H
y las jerarquías del simulador. Se precisó la secuencia de creación de los grupos de prueba.

## G · Edición y eliminación · 25 de diciembre de 2026

[Alcance](../../progress/20-3-gestion-propuesta.md). Mismos responsables, vínculos y plazo de E.
G amplía C, T y P. Se conserva la clasificación por criterio de la matriz. Validación parcial de demo.

- C. Nombre y búsqueda con rótulos persistentes, borde primario y trazo más grueso con foco.
  La acción de revisión ocupa una fila propia. Si hay cambios, una indicación explica cómo proceder.
  No hay destino preseleccionado. Elegir muestra origen, número total y destino antes de la acción
  destructiva. Hay botones para volver, conservar el grupo y cambiar de destino. El gestor ofrece
  foco en el nombre, resumen, error, resultado y retorno de la revisión. El resultado se anuncia.
- T. [Pruebas del editor y persistencia](../../../FranAlonsoTests/CatalogueCategoryTests.swift).
  Rechazo de duplicados, revisión cancelada, traslado con inactivos y fallo al cambiar el catálogo.
  No se permite guardar durante la revisión. Sin pruebas de locución ni de orden real de foco.
- P. RenderPreview en iPad mini A20 Pro simulado, iPadOS 27.2, Develop. Horas de los PNG del 25
  de diciembre en RenderPreview, en orden Large ES claro vertical, XXX Large EN claro horizontal
  y AX 5 ES oscuro vertical con contraste aumentado.

| Estado | Large | XXX Large | AX 5 |
|---|---|---|---|
| Nombre y acceso a la revisión | 151009 | 151014 | 151019 |
| Nombre largo sin guardar | 151103 | 151108 | 151113 |
| Elección de destino | 150703 | 150745 | 150750 |
| Confirmación de traslado | 150641 | 150646 | 150652 |

Muestras del borde superior del nombre en los PNG sRGB originales de 979 × 1500, sin redimensionar.
A x = 500 se tomó el píxel de mayor contraste del trazo respecto al fondo superior próximo,
por luminancia relativa sRGB. En 151103, y = 217 frente a 210, #29292B sobre #FFFFFF, 14,52 a 1.
En 151113, y = 301 frente a 291, #F4F4F4 sobre #242426, 14,09 a 1. Medición puntual del campo
en reposo. No acredita su estado activo ni los bordes de la barra.

En AX 5, el nombre largo ocupa tres líneas. El aviso y el destino se ajustan sin elipsis.
El listado continúa por desplazamiento. Las muestras de elección y confirmación preceden al
ajuste de contorno en los campos del editor, ocultos en esos dos estados. No se midió el contraste
de todos los controles. D sigue pendiente. Probar también el borrado en vacío, los avisos de
bloqueo, la cancelación y el retorno al botón de revisión, fallo y éxito con ayudas, nombres
largos y teclado visible dentro de la hoja real. No se acredita cierre integral.

POST independiente de accesibilidad favorable para la demo parcial, con inspección de las doce
capturas de G y jerarquías del simulador. Sin Inspector ni validación integral. Seguimiento en E.

### G · Recorrido en la hoja del simulador

DeviceInteractionSynthesize en el mismo iPad mini con la demo aislada de mostrador, datos ficticios.
Capturas y jerarquías de `Fran QA Category Transfer Trial`. Sesión cerrada.

- 15_16_28_648 y 15_16_31_926. Origen con un champú, destino vacío y revisión con origen, cantidad
  y destino. Las acciones de revisión y traslado miden 508 × 74 pt. 15_16_37_934, tras conservar
  la categoría el champú sigue seleccionado en el origen.
- 15_16_41_141 y 15_16_42_177. Origen eliminado y champú en el destino. 15_17_00_613, al buscar
  el destino aparece solo el champú, con 8 unidades y 20 € en esta muestra.
- 15_16_49_991. Un toque 18 pt por debajo del centro del nombre (384, 472,5) activa teclado y foco
  pese al marco interno de 22 pt. Búsqueda de 44 pt. Faltan los demás bordes y los de la barra de
  36 pt. El ensayo no mide el uso real de VoiceOver.

## P y R · Muestras locales

- P. RenderPreview, Develop en iPad A16 27.2 simulado, 18 de diciembre. Editor de servicios
  en Large claro ES vertical (131239), XXX Large claro EN apaisado (131251) y AX 5 oscuro ES
  vertical (131237). Alta y cierre del gestor vacío de productos en Large (131301) y AX 5 (131258).
  En AX 5 el contenido continúa al desplazar. La preview a pantalla completa no mide la hoja en uso.
- R. DeviceInteractionSynthesize, Fran QA Categories en el mismo simulador, demo aislada de Jornada.
  13_12_37_493 muestra Categorías en Más. 13_12_42_932 presenta Crear categoría de 548 × 74 pt.
  13_12_48_186 y 13_12_57_010 documentan nombre y selección. 13_13_03_869 confirma la categoría.
  13_13_13_408 devuelve solo el servicio elegido al buscar ColorQA y 13_13_28_254 recupera la lista.
  La segunda sesión cubre la reapertura y la entrada a productos. Sin datos reales ni confirmación de voz.
- R mide 38 pt en la opción del menú, 36 pt en botones nativos de barra y 22 pt en los campos internos.
  Son marcos de la jerarquía. Comprobar la respuesta efectiva en los bordes antes de dar por cumplidos
  44 × 44 pt, y revisar el acceso desde Más al girar y con multitarea.

### Primer POST y correcciones

En la primera versión, contraste máximo del texto de ayuda de búsqueda en sRGB de 1,82 a 1
en 131239, 1,80 en 131251 y 2,68 en 131237. Encabezados pequeños de 3,93 y 3,82 a 1 en 131301
y 131239. Fallos 1.4.3 y 3.3.2. Se sustituyeron las pistas por rótulos persistentes y se indicó
estilo primario en encabezados. Se agregó anuncio al pasar a cero coincidencias y aviso de búsqueda
por nombre con reintento cuando falla la lectura del índice en inventario, servicios y caja.

- R2. Segunda ejecución con los campos y las pistas corregidas. Fran QA Category Review en
  DeviceInteractionSynthesize. Grupo con un servicio (13_30_19_846), selección tras reabrir
  (13_30_26_158), filtro (13_30_30_632), desmarcar, cancelar y confirmar descarte (13_30_34_334).
  Al reabrir seguía seleccionado (13_30_37_344). Productos sin grupos (13_30_53_779 y 13_30_55_294).
  Filas de 74 o 99,5 pt. Persisten marcos de 22 y 34 pt en campos, 36 pt en barra, 38 pt en menú.
  No se infiere su superficie táctil efectiva.

### Comprobación posterior

Se repitieron las muestras con rótulos independientes de los campos. La primera corrección con el
estilo jerárquico primario conservó el gris del encabezado de sección en claro. Se aplicó el color
TextPrimary del catálogo en la cabecera de creación, selección y pie de grupo ocupado. El indicador
de búsqueda de las tres listas se acortó a «Nombre o grupo» para evitar el recorte de la barra.
El mensaje de conflicto también sirve para un grupo aún sin crear.

Medición de los PNG originales sRGB sin redimensionar. Contraste entre el píxel de texto de mayor
contraste y el fondo dominante del recorte, luminancia relativa sRGB. Coordenadas de referencia
sobre el lado largo normalizado a 490, redondeadas al píxel en el original. Muestras puntuales,
sin extrapolar el resultado a otros elementos o configuraciones.

| Muestra | Zona (x, y, x final, y final) | Texto y fondo | Contraste |
|---|---|---|---|
| readyedit0 · Selección | 17, 150, 155, 159 | #060607 y #F2F2F7 | 18,15 a 1 |
| readyedit0 · Buscar por nombre | 17, 100, 100, 109 | #000000 y #FFFFFF | 21 a 1 |
| readyedit1 · Selección | 18, 158, 190, 170 | #0B0B0D y #F2F2F7 | 17,62 a 1 |
| readyedit2 · Selección | 17, 228, 280, 277 | #FFFFFF y #000000 | 21 a 1 |
| readyempty0 · Instrucciones | 18, 40, 247, 49 | #010103 y #F2F2F7 | 18,69 a 1 |

**P3 detectado en 20.3, 1.4.3.** La pista «Nombre o grupo» de la barra de búsqueda nativa cabe, pero su
contraste máximo en los PNG sRGB es inferior a 4,5 a 1. Inventario y Servicios dan 3,30 / 3,27 /
3,44 a 1 y Caja 3,22 / 3,25 / 3,44 a 1 en Large / XXX Large / AX 5. Recortes normalizados Large
(253, 19, 311, 27) y AX 5 (255, 19, 320, 27). La indicación persistente del gestor explica la
búsqueda por categoría con contraste alto. Falta comprobar la barra en el dispositivo y ofrecer
ayuda persistente accesible junto a la búsqueda sin depender de la pista. Equipo iOS, PLU-54,
65 y 79 tras estabilización y antes del candidato real. Se conserva aquí el fallo observado. La nueva medición de 20.7 figura a continuación.

## 20.7 · Buscar por nombre o grupo

18 de diciembre, segunda revisión. Mismo alcance E y las 55 filas de este registro. [Propuesta](../../progress/20-7-busqueda-recuperacion-propuesta.md)
y [código](../../../FranAlonso/Features/Categories/Presentation/CatalogueSearchField.swift).
Los tres flujos comparten un campo nativo con etiqueta persistente fuera del texto editable.
El nombre del campo coincide con el rótulo. Hay una acción Borrar búsqueda. Botón Buscar
con atajo ⌘F en Inventario y Servicios. En el selector de Caja se entra directamente en el campo.
La intención de borrar devuelve el foco al campo. Al enviar se retira el foco del teclado. El campo se dispone
debajo del rótulo en anchura compacta y tamaños de accesibilidad. El filtro y el modelo de
selección permanecen bajo los mismos ViewModels.

### B · Primera interacción en simulador

Sesión Fran QA Search Controls de DeviceInteractionSynthesize. iPad A16 27.2, Develop con Jornada
sintética. Interacción táctil ordinaria, sin herramientas de asistencia activadas. No se realizan
ventas ni se usan datos reales.

- 16_10_07_966 muestra la entrada a Servicios. Lupa de 44 × 44 pt con centro en (170, 348,5).
  En 16_10_23_498 y 16_10_41_596 se confirma el foco de teclado tras pulsar a 21 pt por encima
  y por debajo del centro. Campo de 604 × 44 pt sin consulta y 556 × 44 pt al escribir.
- 16_10_29_543 filtra por «corte». Aspa de 44 × 44 pt con centro en (778, 348,5).
  En 16_10_33_657, pulsar 21 pt por encima recupera la lista y mantiene el foco.
  En 16_10_38_207, Intro retira el foco de teclado.
- Con la barra ligada al contenido cambiante por safeAreaInset se perdió el foco al entrar en
  «Sin resultados». En 16_10_50_108 y 16_10_57_031 solo entró la primera letra de «zzqa».
  En 16_11_10_022 y 16_11_13_841 se repitió al escribir «cortexyz», detenido en «cortex».
  El aspa 21 pt por debajo del centro recuperó ambas filas sin conservar el foco en 16_11_05_297.
  Se sustituyó la inserción superior prevista por un VStack en las tres pantallas. El campo mantiene
  su identidad al cambiar la lista por el estado sin resultados. La inserción de dictado de caja
  conserva su posición inferior.

### C2 · Repetición con campo estable

- Servicios, misma sesión y dispositivo. Estado inicial 16_12_32_330. La lupa a −21 pt
  activa el campo en 16_12_36_921. En 16_12_40_495 figura «cortexyz» completo, sin coincidencias
  y con foco de teclado. El aspa a +21 pt devuelve los dos servicios y conserva el foco en
  16_12_43_794. Buscar «corte» e Intro dejan uno y retiran el teclado en 16_12_47_108.
  Lupa a +21 pt en 16_12_50_799 y aspa a −21 pt en 16_12_54_067. Los dos centros mantienen
  su posición y las alturas son de 44 pt. Las coordenadas comprueban los puntos ensayados.
- Productos. En 16_14_00_295 se ven dos productos. En 16_14_04_746 «champu» encuentra
  «Champú». En 16_14_08_197 «champuxyz» entra completo y mantiene el foco sin resultados.
  En 16_14_31_905 el aspa a +21 pt devuelve los dos productos y el campo conserva el foco.
- Selector compartido con Caja, recorrido adicional posterior al POST desde un borrador de Jornada
  en Fran QA Checkout Search, misma configuración. En 16_23_24_890 se lee «cortexyz» completo,
  con foco de teclado y sin resultados. El aspa de 44 × 44 pt devuelve las dos filas de 548 × 105 pt
  en 16_23_28_395 y el campo vacío conserva el foco de teclado. «corte» e Intro en 16_23_32_080
  dejan una sola coincidencia, sin foco de teclado.
- Sin uso de datos del salón. Falta repetir con el perfil normal de mostrador. Las comprobaciones
  táctiles anteriores no demuestran VoiceOver, teclado externo, Control por voz o por botón.
  Mantener D, incluido ⌘F con varias pestañas y ventanas, apertura del teclado, edición intermedia,
  acción de borrar y retorno desde Ajustar stock.

### C3 · Entrada directa en el selector

- En la primera versión, al pulsar la lupa nada más abrir el selector, el borde se activaba pero
  «cortexyz» no entraba. Fran QA Checkout Search, 16_23_06_444 y 16_23_10_822. Se repitió al
  reabrir en 16_23_44_055 y 16_23_52_021. El toque directo sí funcionó en C2.
- Para evitar un botón sin efecto se amplía el campo sobre la zona de la lupa solo en el selector.
  El atajo ⌘F del botón también deja de ofrecerse en esta hoja. PLU-79, equipo iOS, comprobar entrada,
  tabulación, borrado y retorno con teclado externo y ayudas antes del candidato real.

- Fran QA Direct Search, mismo iPad A16 27.2 y demo Jornada. 16_29_10_155 y 16_29_16_682,
  campo vacío de 540 × 44 pt, toque en (410, 386) y «cortexyz» completo con foco de teclado.
  16_29_20_182, borrar devuelve las dos filas de 548 × 105 pt y mantiene ese foco. 16_29_23_998,
  «corte» e Intro dejan una fila y retiran el teclado. 16_29_31_533 y 16_29_35_926, se reabre
  y se prueba (162, 386), a 22 pt del extremo izquierdo del campo. Se admite «cortexyz» completo
  a la primera y se muestra «Sin resultados». Sin elegir un servicio ni guardar cambios.

### P2 · Contraste del rótulo que sustituye a la pista

Con la misma medida sRGB de P sobre los originales, el rótulo «Nombre o grupo» presenta los
siguientes máximos de contraste observados en las tres superficies. Es una muestra del texto,
no de todos los contornos ni de todos los estados del teclado.

| Configuración | Zona normalizada | Texto y fondo | Contraste |
|---|---|---|---|
| 0 · Large claro ES | 7, 64, 58, 77 | #000002 y #FFFFFF | 20,98 a 1 |
| 1 · XXX Large claro EN | 7, 64, 67, 76 | #101012 y #FFFFFF | 19,01 a 1 |
| 2 · AX 5 oscuro ES | 7, 73, 155, 90 en las listas y 7, 42, 155, 61 en caja | #FFFFFF y #000000 | 21 a 1 |

Las cuatro capturas directcheckout y directcompact corresponden al ajuste C3 y sustituyen las
anteriores del selector para comprobar su campo y disposición. El rótulo se conserva.

En Servicios con contraste aumentado, 21 a 1 en ambos recortes ES. La caja en iPhone 17e 27.2
AX 5 conserva el rótulo y el campo en vertical. El contenido de la lista continúa por debajo
del primer encuadre. Pendientes desplazamiento, ventana mínima y teclado con las ayudas reales.

| Muestra · Xcode MCP 27.3 | Original local en RenderPreview |
|---|---|
| stableproducts0 | `productlistscreen-line-220-light-portrait-large-es-ipad-a16-2026-12-18-161308.png` |
| stableproducts2 | `productlistscreen-line-220-dark-portrait-ax-5-es-ipad-a16-2026-12-18-161309.png` |
| stableproducts1 | `productlistscreen-line-220-light-landscape-left-xxx-large-en-ipad-a16-2026-12-18-161315.png` |
| stableservices0 | `servicelistscreen-line-167-light-portrait-large-es-ipad-a16-2026-12-18-161329.png` |
| stableservices2 | `servicelistscreen-line-167-dark-portrait-ax-5-es-ipad-a16-2026-12-18-161330.png` |
| stableservices1 | `servicelistscreen-line-167-light-landscape-left-xxx-large-en-ipad-a16-2026-12-18-161337.png` |
| directcheckout0 | `service-selector-light-portrait-large-es-ipad-a16-2026-12-18-163019.png` |
| directcheckout1 | `service-selector-light-landscape-left-xxx-large-en-ipad-a16-2026-12-18-163025.png` |
| directcheckout2 | `service-selector-dark-portrait-ax-5-es-ipad-a16-2026-12-18-163031.png` |
| directcompact2 | `service-selector-dark-portrait-ax-5-es-iphone-17e-2026-12-18-163057.png` |
| stablecheckout0 | `service-selector-light-portrait-large-es-ipad-a16-2026-12-18-161350.png` |
| stablecheckout2 | `service-selector-dark-portrait-ax-5-es-ipad-a16-2026-12-18-161351.png` |
| stablecheckout1 | `service-selector-light-landscape-left-xxx-large-en-ipad-a16-2026-12-18-161358.png` |
| stablefield0 | `category-search-light-portrait-large-es-ipad-a16-2026-12-18-161412.png` |
| stablefield2 | `category-search-dark-portrait-ax-5-es-ipad-a16-2026-12-18-161413.png` |
| stablefield1 | `category-search-light-landscape-left-xxx-large-en-ipad-a16-2026-12-18-161419.png` |
| compactcheckout2 | `service-selector-dark-standard-contrast-portrait-ax-5-es-iphone-17e-2026-12-18-161521.png` |
| contrastservices0 | `servicelistscreen-line-167-light-increased-contrast-portrait-large-es-ipad-a16-2026-12-18-161456.png` |
| contrastservices2 | `servicelistscreen-line-167-dark-increased-contrast-portrait-ax-5-es-ipad-a16-2026-12-18-161458.png` |

## Registro por criterio

| ID | Aplicabilidad | Justificación | Resultado | Método y artefacto | Dispositivo/iOS/configuración/fecha | Hallazgo y disposición | Revisor |
|---|---|---|---|---|---|---|---|
| 1.1.1 | Aplicable | Etiqueta y botón de alta con texto. Marca decorativa asociada al estado seleccionado. | Limitado | C | E | Completar D | Equipo iOS |
| 1.2.1 | N/A | No se reproduce audio ni vídeo. | — | Inspección C | E | Sin función asociada | Equipo iOS |
| 1.2.2 | N/A | Sin vídeo pregrabado. | — | Inspección C | E | Sin función asociada | Equipo iOS |
| 1.2.3 | N/A | Sin vídeo con información visual. | — | Inspección C | E | Sin función asociada | Equipo iOS |
| 1.2.4 | N/A | No se emite contenido audiovisual en directo. | — | Inspección C | E | Sin función asociada | Equipo iOS |
| 1.2.5 | N/A | Sin vídeo pregrabado. | — | Inspección C | E | Sin función asociada | Equipo iOS |
| 1.3.1 | Aplicable | Secciones, campo, botones de pertenencia y grupo actual con texto. | Limitado | C | E | Completar D | Equipo iOS |
| 1.3.2 | Aplicable | Revisar orden desde creación a selección, aviso de error y guardado. | Pendiente | C | E | Completar D | Equipo iOS |
| 1.3.3 | Aplicable | Nombre del grupo y texto de pertenencia independientes de posición o forma. | Limitado | C | E | Completar D | Equipo iOS |
| 1.3.4 | Aplicable | Comprobar ambas orientaciones y cambio durante edición en iPad. | Pendiente | C y P | E | Completar D | Equipo iOS |
| 1.3.5 | N/A | No se recaban datos personales en los campos de nombre de grupo o búsqueda. | — | Inspección C | E | Sin función asociada | Equipo iOS |
| 1.4.1 | Aplicable | Marca de selección y texto de grupo ocupado adicionales al color. | Limitado | C | E | Completar D | Equipo iOS |
| 1.4.2 | N/A | Sin reproducción automática de audio. | — | Inspección C | E | Sin función asociada | Equipo iOS |
| 1.4.3 | Aplicable | Falla histórica de la pista. Rótulos persistentes medidos en los tres buscadores. Contador corregido en H. Comprobar el resto de estados. | Limitado | P, P2 y H | E | Completar D | Equipo iOS |
| 1.4.4 | Aplicable | Texto escalable en detalles. Verificar títulos y campos dentro de la hoja real. | Limitado | C y P | E | Completar D | Equipo iOS |
| 1.4.5 | N/A | Sin imágenes que sustituyan texto. | — | Inspección C | E | Sin función asociada | Equipo iOS |
| 1.4.10 | Aplicable | Lista desplazable y nombres multilínea. Probar teclado y ventana estrecha. | Limitado | C y P | E | Completar D | Equipo iOS |
| 1.4.11 | Aplicable | Borde del nombre medido en G. Faltan selección y controles de barra en ambos temas. | Pendiente | C | E | Completar D | Equipo iOS |
| 1.4.12 | N/A | SwiftUI nativo sin marcado que permita ajustar el espaciado. Revisar 1.4.4 y 1.4.10. | — | Inspección C | E | Sin función asociada | Equipo iOS |
| 1.4.13 | Condicional | Comprobar ayuda nativa de botones al mantener el puntero o el foco. | Pendiente | C | E | Completar D | Equipo iOS |
| 2.1.1 | Aplicable | Recorrer alta, selección, filtro y confirmación con teclado externo. | Pendiente | C | E | Completar D | Equipo iOS |
| 2.1.2 | Aplicable | Probar salida de hoja, alerta de descarte y campos sin quedar atrapado. | Pendiente | C | E | Completar D | Equipo iOS |
| 2.1.4 | N/A | Sin atajos propios de una letra. | — | Inspección C | E | Sin función asociada | Equipo iOS |
| 2.2.1 | N/A | La edición de categorías no impone un límite de tiempo. | — | Inspección C | E | Sin función asociada | Equipo iOS |
| 2.2.2 | Condicional | No se programa actualización periódica. Revisar cambios de catálogo en la lista de origen. | Limitado | C | E | Completar D | Equipo iOS |
| 2.3.1 | Aplicable | Sin destellos propios. Revisar transiciones del sistema con movimiento reducido. | Limitado | C | E | Completar D | Equipo iOS |
| 2.4.1 | Condicional | Verificar navegación por secciones y salto de listas largas. | Pendiente | C | E | Completar D | Equipo iOS |
| 2.4.2 | Aplicable | Títulos distintos para productos y servicios. Revisar modo de edición y nombre existente. | Limitado | C y P | E | Completar D | Equipo iOS |
| 2.4.3 | Aplicable | Se conserva foco de teclado al filtrar y borrar en las listas. En G comprobar retornos de revisión y ayudas. | Limitado | C2 | E | Completar D | Equipo iOS |
| 2.4.4 | Aplicable | Verificar destino de los controles de apertura en ambos catálogos. | Pendiente | C | E | Completar D | Equipo iOS |
| 2.4.5 | Condicional | El gestor se abre en cada lista. Comprobar búsqueda y acceso por navegación. | Limitado | C | E | Completar D | Equipo iOS |
| 2.4.6 | Aplicable | Encabezado de selección y campos con nombres explícitos. | Limitado | C | E | Completar D | Equipo iOS |
| 2.4.7 | Aplicable | Revisar indicador visible con teclado completo y ayudas. | Pendiente | C | E | Completar D | Equipo iOS |
| 2.4.11 | Aplicable | Probar si teclado, barra o alerta ocultan la fila o el error enfocados. | Pendiente | C | E | Completar D | Equipo iOS |
| 2.5.1 | Aplicable | Acciones de un toque sin gestos complejos. Cerrar y cancelar visibles. | Limitado | C | E | Completar D | Equipo iOS |
| 2.5.2 | Aplicable | Verificar cancelación al soltar fuera de una fila. | Pendiente | C | E | Completar D | Equipo iOS |
| 2.5.3 | Aplicable | Probar nombres de botones y campos con Control por voz, incluidos homónimos. | Pendiente | C | E | Completar D | Equipo iOS |
| 2.5.4 | N/A | Sin activación por movimiento del dispositivo. | — | Inspección C | E | Sin función asociada | Equipo iOS |
| 2.5.7 | N/A | Sin acciones que exijan arrastrar. | — | Inspección C | E | Sin función asociada | Equipo iOS |
| 2.5.8 | Aplicable | G comprueba un punto del margen de nombre. Faltan los demás bordes y barras en dispositivo. | Limitado | R y C2 | E | Completar D | Equipo iOS |
| 3.1.1 | Aplicable | Recursos de sistema y catálogo ES/EN. Verificar locución de ambos idiomas. | Limitado | C y P | E | Completar D | Equipo iOS |
| 3.1.2 | Condicional | Probar pronunciación de marcas y precios junto al nombre de grupo libre. | Pendiente | C | E | Completar D | Equipo iOS |
| 3.2.1 | Aplicable | Comprobar que enfocar una fila no cambia pertenencias. | Pendiente | C | E | Completar D | Equipo iOS |
| 3.2.2 | Aplicable | Filtrar conserva marcados y el guardado exige pulsación expresa. | Limitado | C y T | E | Completar D | Equipo iOS |
| 3.2.3 | Aplicable | Misma entrada y disposición del gestor desde ambas listas. | Limitado | C | E | Completar D | Equipo iOS |
| 3.2.4 | Aplicable | Mismas acciones para guardar o cancelar en ambos ámbitos. | Limitado | C | E | Completar D | Equipo iOS |
| 3.2.6 | Condicional | Revisar coherencia de ayuda del sistema si aparece. | Pendiente | C | E | Completar D | Equipo iOS |
| 3.3.1 | Aplicable | Nombre vacío y duplicado, conflicto y fallo de persistencia con texto. | Limitado | C y T | E | Completar D | Equipo iOS |
| 3.3.2 | Aplicable | Falla inicial corregida en los rótulos persistentes. Revisar ayuda de reasignación. | Limitado | P y R2 | E | Completar D | Equipo iOS |
| 3.3.3 | Aplicable | Probar corrección de nombre y recuperación de catálogo cambiado. | Pendiente | C | E | Completar D | Equipo iOS |
| 3.3.4 | Aplicable | Descarte con confirmación y reasignación explícita. G y H exigen revisar el destino y confirmar el borrado. | Limitado | C y T | E | Completar D | Equipo iOS |
| 3.3.7 | Aplicable | Conservar selecciones al filtrar y tras fallo de escritura. | Limitado | C y T | E | Completar D | Equipo iOS |
| 3.3.8 | N/A | El recorrido comienza con sesión autorizada. Sin reto nuevo de autenticación en estas pantallas. | — | Inspección C | E | Sin función asociada | Equipo iOS |
| 4.1.2 | Aplicable | Revisar estado seleccionado, importe, tipo, inactivo, grupo ajeno y recuento en VoiceOver. | Pendiente | C | E | Completar D | Equipo iOS |
| 4.1.3 | Aplicable | Verificar anuncios de error, guardado, borrado y búsquedas sin resultados. | Pendiente | C | E | Completar D | Equipo iOS |

## Artefactos de las superficies afectadas

PNG locales de ActionArtifacts/default/RenderPreview. iPad A16 27.2. Sufijos 0 Large ES claro
vertical, 1 XXX Large EN claro apaisado y 2 AX 5 ES oscuro vertical. Los juegos finalnotice y
finalcatalog conservan las muestras de esas vistas sin cambios posteriores. El resto usa ready
tras corregir texto y contraste. El primer intento de readyshell0 agotó el tiempo de Xcode y se repitió.

| Muestra | Original local |
|---|---|
| readyedit0 | `service-category-light-portrait-large-es-ipad-a16-2026-12-18-132752.png` |
| readyedit2 | `service-category-dark-portrait-ax-5-es-ipad-a16-2026-12-18-132753.png` |
| readyedit1 | `service-category-light-landscape-left-xxx-large-en-ipad-a16-2026-12-18-132759.png` |
| readyempty0 | `empty-inventory-groups-light-portrait-large-es-ipad-a16-2026-12-18-132805.png` |
| readyempty2 | `empty-inventory-groups-dark-portrait-ax-5-es-ipad-a16-2026-12-18-132806.png` |
| readyempty1 | `empty-inventory-groups-light-landscape-left-xxx-large-en-ipad-a16-2026-12-18-132812.png` |
| finalnotice0 | `category-lookup-unavailable-light-portrait-large-es-ipad-a16-2026-12-18-132500.png` |
| finalnotice2 | `category-lookup-unavailable-dark-portrait-ax-5-es-ipad-a16-2026-12-18-132501.png` |
| finalnotice1 | `category-lookup-unavailable-light-landscape-left-xxx-large-en-ipad-a16-2026-12-18-132508.png` |
| readyproducts0 | `productlistscreen-line-217-light-portrait-large-es-ipad-a16-2026-12-18-132835.png` |
| readyproducts2 | `productlistscreen-line-217-dark-portrait-ax-5-es-ipad-a16-2026-12-18-132836.png` |
| readyproducts1 | `productlistscreen-line-217-light-landscape-left-xxx-large-en-ipad-a16-2026-12-18-132843.png` |
| readyservices0 | `servicelistscreen-line-164-light-portrait-large-es-ipad-a16-2026-12-18-132856.png` |
| readyservices2 | `servicelistscreen-line-164-dark-portrait-ax-5-es-ipad-a16-2026-12-18-132857.png` |
| readyservices1 | `servicelistscreen-line-164-light-landscape-left-xxx-large-en-ipad-a16-2026-12-18-132903.png` |
| readycheckout0 | `service-selector-light-portrait-large-es-ipad-a16-2026-12-18-132918.png` |
| readycheckout2 | `service-selector-dark-portrait-ax-5-es-ipad-a16-2026-12-18-132920.png` |
| readycheckout1 | `service-selector-light-landscape-left-xxx-large-en-ipad-a16-2026-12-18-132926.png` |
| readyshell0 | `counter-light-portrait-large-es-ipad-a16-2026-12-18-133203.png` |
| readyshell2 | `counter-dark-portrait-ax-5-es-ipad-a16-2026-12-18-133144.png` |
| readyshell1 | `counter-light-landscape-left-xxx-large-en-ipad-a16-2026-12-18-133149.png` |
| finalcatalog0 | `catalogue-light-portrait-large-es-ipad-a16-2026-12-18-132701.png` |
| finalcatalog2 | `catalogue-dark-portrait-ax-5-es-ipad-a16-2026-12-18-132701.png` |
| finalcatalog1 | `catalogue-light-landscape-left-xxx-large-en-ipad-a16-2026-12-18-132707.png` |
