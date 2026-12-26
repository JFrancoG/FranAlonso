# 20.6 · Qué podemos recuperar hoy

**Ensayos técnicos del 17 al 25 de diciembre de 2026 con datos sintéticos.** El ensayo más completo incluye el cierre
de las dos ventas con ambos PDF locales y el acuse de subida de la factura todavía pendiente. Se reabre una copia aislada
en el mismo simulador y, para el fallo anterior a la subida, en otro iPad simulado. La demo permite ensayar entradas y salidas de stock en un almacén aislado.
Falta recuperar una instalación de uso real. No usar este ensayo para trasladar datos del salón.

## Continuar en destinos nuevos sin depender del origen

25 de diciembre de 2026. [Propuesta](20-7-nuevos-destinos-propuesta.md)
y [guía para Fran](20-7-guia-fran.md). Cuatro procesos Swift Testing por Xcode MCP
en dos simuladores iPadOS 27.2. Cada proceso arranca un mostrador nuevo en
memoria. Se pasan al modelo de presentación las carpetas temporales del Mac y
la referencia anotada aparte. Solo material sintético de Debug-Develop.

| Proceso | Permisos sobre el origen | Resultado |
|---|---|---|
| Pro M5 · 94019FE9 | Lectura y escritura | Una copia, una llave y un comprobante. Saldos 9 y 2. |
| mini A20 Pro · 768C0C30 | Directorios en modo 0500 | Abre la referencia y crea otra en tres directorios nuevos sin modificar el inventario ni añadir archivos al origen. |
| Pro M5 · A7D2D6BA | Directorios en modo 0000 | Abre la referencia nueva, confirma dos veces una entrada de tres y suma una sola vez. Saldos 12 y 2. |
| mini A20 Pro · 2FC3BD33 | Directorios en modo 0000 | Reabre la segunda versión de destino con 12 y 2. Dos archivos por carpeta nueva. |

Se comprobó por separado la falta de permiso de escritura en el primer
directorio de origen y posteriormente la falta de lectura en los tres.
Se verificó el comprobante tras cada ciclo y se comparó el mostrador local
antes y después en cada reapertura. La prueba temporal y sus archivos se
retiraron. Se restituyó la huella del fichero de pruebas.

- Si se interrumpe la escritura tras crear la copia y antes de la llave,
  puede quedar una copia cifrada sin pareja. No se anuncia como recuperada.
  Al reintentar queda una sola versión completa y se conserva el archivo
  huérfano. Si la pareja ya estaba escrita, se relee antes de crear otra.
  Si el fallo se limita al comprobante se puede reparar sin duplicar la pareja.
  Tras el traslado, la reparación, la reactivación y la exportación manual
  rechazan las carpetas retiradas y las que se solapan con ellas dentro del
  ciclo. La demo no guarda ese historial al cerrar la práctica.
- El ensayo no mide retención, subida, permisos de Archivos ni pérdida física
  del dispositivo. Pendiente repetir con otro equipo y proveedor acordado,
  cerrando el origen y verificando fuera del iPad la versión elegida. Comprobar
  además una interrupción de red, la falta de espacio y el tiempo hasta recuperar
  la actividad. No se ha habilitado un almacén real ni la emisión de documentos.

## Reabrir las tres carpetas por referencia

25 de diciembre de 2026. [Propuesta](20-7-referencia-propuesta.md) y
[guía de práctica](20-7-guia-fran.md). Cuatro procesos Debug-Develop con Xcode MCP
en dos simuladores iPadOS 27.2. Cada proceso arranca un mostrador sintético nuevo
en memoria. Solo se comparten tres carpetas temporales del Mac y una anotación
de la referencia esperada por versión. Tras el alta inicial, cada proceso pasa
la referencia y las carpetas al modelo de presentación, sin buscar el comprobante
por archivo ni volver a activar su guardado.

| Proceso | Operación | Resultado |
|---|---|---|
| Pro M5 · C1E563D7 | Crear copia y activar comprobantes. | 9 unidades y una versión. |
| mini A20 Pro · 59FAD5BD | Abrir aparte con 9 y confirmar una entrada de 3. | 12 unidades y dos versiones. |
| Pro M5 · FE1FA915 | Abrir con 12 y descontar un envase terminado. | 11 unidades y tres versiones. |
| mini A20 Pro · AA905DAA | Abrir con 11 sin editar. | Tres copias, tres llaves y tres comprobantes verificados por recuento. |

Cada lectura verificó la versión elegida. En ambos ajustes se comparó el
mostrador local con su estado anterior y se repitió la confirmación sin duplicar
el movimiento. Retirados prueba temporal y archivos, con huella del fichero de
pruebas restituida. No se ejercitaron el selector del sistema, permisos reales,
desinstalación, sincronización remota ni la custodia. Una versión antigua completa
puede ser válida. Sigue haciendo falta cotejar la última referencia fuera del iPad.

## Recibir mercancía y terminar un envase en sesiones distintas

25 de diciembre de 2026. [Propuesta](20-7-entrada-recuperada-propuesta.md)
y [guía](20-7-guia-fran.md). Cuatro procesos de Swift Testing con Xcode MCP,
iPadOS 27.2 simulado, Debug-Develop y un nuevo mostrador sintético en memoria
en cada ejecución. El ensayo conserva la referencia esperada fuera de la app
para elegir el comprobante correcto. No determina por sí solo cuál es el último.

| Simulador | Comprobación | Resultado |
|---|---|---|
| Pro 11 M5 | Prepara 9 unidades y activa los comprobantes automáticos. | 1/1, `4D4D56E6` |
| mini A20 Pro | Recupera 9. Reactiva comprobantes y confirma una entrada de 3. | 1/1, `77AD9198` |
| Pro 11 M5 | Recupera 12. Reactiva comprobantes y descuenta un envase terminado. | 1/1, `21E367CD` |
| mini A20 Pro | Recupera 11. El otro producto sigue en 2. | 1/1, `B9B15915` |

En los dos ajustes se repitieron confirmación y comprobación. El mostrador
de destino siguió intacto y quedaron tres copias con tres llaves y tres
comprobantes en total. Las selecciones se entregaron al modelo sin manejar
Archivos. Se retiraron el test temporal, las tres referencias y los nueve
archivos sintéticos de las carpetas privadas del mismo Mac.

No se desinstaló la app ni se utilizó un proveedor externo real. Quedan por
probar la instalación limpia, la subida y la recuperación física, la identidad
y custodia, y si Fran puede reconstruir el día a partir de sus anotaciones.
Nunca repetir un movimiento incierto ni recrear un cobro desde esta práctica.

## Si se pierde el acceso a la llave después de descontar

24 de diciembre de 2026. [Propuesta](20-7-rescate-propuesta.md) y
[guía](20-7-guia-fran.md). Tres ejecuciones separadas de Swift Testing por
Xcode MCP. Simuladores con iPadOS 27.2 y composición de mostrador nueva
en memoria en cada proceso. Las carpetas se suministraron a las acciones
del selector, sin interacción con Archivos.

1. Pro de 11 pulgadas M5, `6BB4D457`, 1/1. Guardó la copia con saldos 2 y 9,
   la llave y el comprobante automático.
2. Mini A20 Pro, `2D3999C0`, 1/1. Abrió la versión en un inventario separado.
   Se retiró la llave de su carpeta una vez elegida la unidad. Tras confirmar
   la salida, la comprobación entró en pausa. Se eligieron tres carpetas
   nuevas. Tras confirmar y comprobar de nuevo quedó exactamente un archivo
   en cada una. Se descartó la práctica y se cerró la sesión.
3. Pro de 11 pulgadas M5, `F968AEAB`, 1/1. El nuevo comprobante y las
   carpetas nuevas recuperaron saldos 2 y 8. Se abrió de nuevo el inventario
   operativo de práctica sin añadir otra copia en origen ni en destino.

Tras reforzar la separación de subcarpetas bajo un directorio renombrado
se repitieron los tres pasos con otras carpetas. Resultados 1/1 por proceso
en `5DF69873`, `5CFB129D` y `816F21AD`, con los mismos saldos.
Se retiraron la prueba temporal y los seis archivos sintéticos de cada pasada.
Las carpetas
eran privadas del mismo Mac. Esto no demuestra una subida, una reinstalación
real, la recuperación de la llave perdida ni la disponibilidad del proveedor.
El rescate necesita el inventario ya abierto, autenticado y aún en memoria.

## Continuar el inventario sin reemplazar los datos locales

24 de diciembre de 2026. [Propuesta](20-7-inventario-recuperado-propuesta.md)
y [guía](20-7-guia-fran.md). Swift Testing mediante Xcode MCP. Tres procesos
independientes, composición de mostrador nueva en memoria en cada arranque,
iPadOS 27.2 simulado, sin permisos recordados. Se pasaron las tres carpetas
privadas del Mac a las mismas acciones que recibe la app tras la selección.

1. Air M4 de 13 pulgadas, `0B66266C`, 1/1. Se añadió una unidad y se generó
   la primera pareja y el comprobante con saldos 2 y 9.
2. Mini A17 Pro, `DA184361`, 1/1. La base distinta impidió reanudar el
   mostrador local. El inventario separado reutilizó la pareja comprobada.
   Tras activar los comprobantes, terminar una unidad dejó dos copias, dos
   llaves y dos comprobantes, incluso después de una comprobación adicional.
3. Mini A17 Pro en otro proceso, `9A960AE9`, 1/1. Se abrió la versión nueva
   con saldos 2 y 8 y se pudo trabajar. Al salir y consultar la primera
   con 2 y 9 ya no se ofreció abrirla para trabajar. No hubo tercera copia.

Se retiraron la prueba temporal y los seis archivos de ensayo. La prueba
permanente coteja la base local completa antes y después y abre otra sesión.
Se ensaya un almacén recién creado, sin desinstalar la app. Sin selector
real, proveedor externo, restauración de permisos, garantía de última versión
global, recuperación de caja ni sustitución del almacén de uso real.

## Volver a abrir y reanudar sin crear una versión vacía

24 de diciembre de 2026. [Propuesta](20-7-reanudar-propuesta.md). Tres
ejecuciones de Swift Testing en procesos distintos mediante Xcode MCP.
Escenario sintético de mostrador, dos simuladores con iPadOS 27.2 y tres
carpetas privadas del mismo Mac. Se entregan las ubicaciones directamente
a las acciones que recibe la aplicación tras el selector.

1. Air de 13 pulgadas M4, `AB06A30F`, 1/1. La primera ejecución generó una
   copia automática, una llave y un comprobante. Se dejó terminar el proceso
   sin llamar a la acción de parada ni cerrar sesión expresamente.
2. En el mismo Air, `AACD1EF4`, 1/1. Se comprobó que cambió el proceso. Al
   arrancar, el ciclo estaba apagado y sin referencia previa. Tras elegir
   comprobante y carpetas, el mostrador coincidía. La reanudación conservó la
   referencia. Se volvió a activar la tercera carpeta. Seguía habiendo un
   archivo de cada clase. Se sumó una unidad y se comprobó dos veces.
   Quedaron dos copias, dos llaves y dos comprobantes. Se detuvo el ciclo
   y se cerró la sesión antes de pasar al otro simulador.
3. Mini A17 Pro, `B545BE8C`, 1/1. Desde un tercer proceso, el mostrador inicial
   permitió consultar las 9 unidades de la segunda versión pero no reanudar.
   Al consultar después la primera se leyeron 8 unidades. Aunque correspondía
   al estado inicial, se marcó como anterior y no se habilitó la reanudación.

En una prueba adicional se interrumpió la reanudación, primero retirando
el comprobante y en otro caso simulando una descarga en curso. Al abrir una
copia más reciente por archivo, el ciclo quedó desactivado antes de cerrar
la consulta. Reponer el comprobante y reintentar no activó la pareja anterior.
Se comprobó por separado que un ciclo ya confirmado sigue activo.

Sonda retirada y huella del archivo de pruebas restituida. Se eliminaron
los seis archivos sintéticos y los dos marcadores temporales del ensayo.
La comparación de fechas solo alcanza las consultas de la misma ventana.
El ensayo cubre ciclos en procesos separados con la composición de prueba.
Quedan pendientes el cierre y arranque manual de la app distribuida, Archivos,
iCloud, pérdida física, recuperación del trabajo y autoridad del último punto.
No utilizar una pareja de demo para recuperar datos del salón.

## Consultar dos versiones eligiendo la carpeta de llaves

24 de diciembre de 2026. [Búsqueda desde el comprobante](20-7-carpeta-llaves-propuesta.md)
en la demo del mostrador. Sonda temporal de Swift Testing mediante Xcode MCP
en dos iPad simulados con iPadOS 27.2.

1. El Air de 13 pulgadas M4 generó una versión con 8 unidades y otra con 9.
   La tercera comprobación mantuvo dos copias, dos llaves y dos comprobantes.
   El Mac no proporcionó señal de subida del comprobante. Se detuvieron las
   copias y se cerró la sesión antes de abrir el destino. Air `4ED241AA`, 1/1.
2. En el mini A17 Pro se eligió el archivo de comprobante y la carpeta de
   llaves. Al sustituir esa carpeta por otra en la misma ruta con la misma
   llave, la app rechazó la consulta y volvió a pedir el comprobante sin
   mostrar saldos. Se repuso la carpeta original y se repitió la selección.
3. Una consulta por carpeta de copias y otra por archivo dieron 8 y 9 unidades
   entre ambas, con coincidencia del comprobante. Tras cada consulta se leyeron
   las 8 unidades locales en un contexto nuevo. Mini `6EE4AF98`, 1/1.

Se retiró la sonda, se comprobó la huella previa del fichero de pruebas y se
eliminaron los seis archivos sintéticos. Se pasaron las ubicaciones directamente
desde tres carpetas del mismo Mac. Esto no prueba Archivos, permisos externos,
subida real, acceso tras perder el iPad ni restitución de un almacén operativo.
Las señales de iCloud se ensayan por separado mediante inyección en pruebas.

## Un comprobante automático por versión

24 de diciembre de 2026. [Propuesta](20-7-comprobantes-automaticos-propuesta.md)
sobre la consulta con comprobante. Sonda temporal de Swift Testing por Xcode MCP.
Tres carpetas privadas del mismo Mac, dos simuladores con iPadOS 27.2.

1. El Air de 13 pulgadas M4 activó la tercera carpeta después de verificar la
   primera pareja. Al sumar una unidad y repetir la comprobación sin cambios
   quedaron dos copias, dos llaves y dos comprobantes. Se detuvo el ciclo y se
   cerró la sesión de origen antes de acceder desde el mini.
2. En el mini A17 Pro se probaron ambos comprobantes, uno con la carpeta de
   copias y otro con un archivo individual. En los dos intentos se rechazó
   primero la llave cruzada sin mostrar saldos. Con la llave correcta se
   obtuvieron 8 y 9 unidades entre ambas consultas. El producto del destino
   mantuvo sus 8 unidades después de cada una.
3. Air `0FB65D2B` y mini `02FECD65`, 1/1 por destino. Se retiró la sonda, se
   cotejó la huella previa del archivo de pruebas y se eliminaron los seis
   archivos de ensayo. No se usó el selector nativo ni un proveedor remoto.

La tercera carpeta es voluntaria por ventana. En el siguiente ciclo se relee el
comprobante del mismo punto sin sobrescribirlo. Al cambiar los datos se genera
uno para la versión verificada. Una interrupción del proveedor puede dejar el
archivo escrito. Al elegir de nuevo la carpeta se admite solo si coincide con
el esperado. Ante pérdida, sustitución o conflicto se pausa el complemento.
Mientras tanto pueden generarse parejas nuevas sin comprobante. Al reactivar
se comprueba el punto actual, sin rellenar los huecos. No se conservan permisos
al cerrar ni se garantiza que una carpeta esté fuera del iPad. Permanecen los
límites de la consulta y las condiciones de custodia indicadas más abajo.

## Comprobar la versión con el origen desconectado

24 de diciembre de 2026. [Propuesta](20-7-comprobante-propuesta.md). En Xcode MCP
se usaron dos simuladores 27.2 y tres carpetas privadas del mismo Mac.

1. El Air M4 de 13 pulgadas generó dos parejas automáticas con una unidad de
   diferencia. Se guardó el comprobante de la segunda y se detuvo el ciclo.
   La sesión de origen se cerró antes de abrir la consulta en el mini A17 Pro.
2. En la instalación de destino, la primera llave se rechazó al compararla con el
   comprobante, antes de mostrar saldos. Con la segunda, tanto la búsqueda en la
   carpeta como la selección individual dieron coincidencia y saldos de 9 y 2.
   El producto local conservó 8 unidades después de cada consulta.
3. Sonda temporal de Swift Testing, Air `FAA768E8` y mini `FE9B683C`, 1/1 cada uno.
   Se retiró y se verificó la huella previa del archivo de pruebas. Eliminados
   los cinco archivos sintéticos. Sin selector nativo ni red en esta prueba.

El archivo Check-DEMO guarda solo versión de formato, identificador completo y
huella de la copia cifrada. Se genera a petición durante una sesión automática
activa. No hace falta conservar el iPad de origen si ya se tienen los tres archivos.
Conservar el comprobante por una vía independiente y de confianza es esencial.
No se detecta el reemplazo del conjunto ni se descarta que exista otra versión.
Las rutas sin comprobante siguen disponibles por separado y carecen de este cotejo.
La llave de ensayo sigue sin cifrar. Pendientes custodia, proveedor, titular real,
prueba física y recuperación operativa.

## Llave pendiente y copia con nombre cambiado

24 de diciembre de 2026. [Propuesta](20-7-llave-externa-propuesta.md). Con Xcode MCP
y una sonda temporal de Swift Testing sobre el servicio de ensayo, dos simuladores
27.2 y dos carpetas privadas distintas del mismo Mac.

1. El Air M4 de 13 pulgadas añadió una unidad y escribió una pareja automática.
   Se simuló que iCloud informaba de datos de la copia mientras la llave estaba
   pendiente. Al cambiar únicamente la señal de la llave se mantuvieron la fecha,
   la referencia y un solo archivo en cada carpeta. Se detuvo el ensayo y se
   cerró la sesión de origen.
2. En el Mac se cambió el nombre de la copia cifrada sin alterar sus bytes.
   En el mini A17 Pro la consulta por llave y carpeta falló como se esperaba.
   Al cambiar a archivo individual se comprobó la misma llave y se obtuvo la
   referencia esperada con saldos de 9 y 2. El producto del destino conservó 8.
3. En las pruebas permanentes se rechazan la copia de otra versión, la llave
   modificada y el acceso revocado. Cambiar de modalidad descarta el reintento
   de carpeta anterior. Los cambios de señal se difieren mientras la consulta
   manual ocupa la pantalla y solo se ofrece el último aviso al regresar.

Los archivos, el cambio de nombre y la reconstrucción en memoria fueron reales
dentro del ensayo. Los estados de iCloud y la autorización del servicio fueron
dobles de prueba. Se retiraron archivos y sonda. Pendientes Archivos, permisos
reales, proveedor, custodia, acceso independiente y reanudación del trabajo.

## Pérdida del primer archivo entre selecciones

24 de diciembre de 2026. [Relectura](20-7-relectura-propuesta.md) con Xcode MCP.
Sonda temporal de Swift Testing sobre la demo y la sesión de mostrador, con dos
carpetas privadas del Mac. Sin usar el selector nativo ni un proveedor remoto.

1. Un iPad Air de 13 pulgadas M4 simulado con 27.2 añadió una unidad, escribió
   y verificó la pareja automática. Se detuvieron las copias y se cerró la sesión.
2. En un iPad mini A17 Pro simulado con 27.2 se eligió la llave y se retiró su
   archivo antes de elegir la carpeta. Se repitió el caso con la copia primero
   y la llave después, retirando esta vez el archivo de la copia.
3. En ambos recorridos se bloqueó la consulta y se volvió a la primera selección.
   Tras devolver el archivo, se eligieron de nuevo los dos elementos. Coincidieron
   la referencia y las existencias de 2 y 9. El producto del destino conservó 8.
   Se retiraron la sonda y los archivos sintéticos.

En las pruebas permanentes se sustituyó el contenido de la llave sin cambiar
el identificador durante una comprobación automática. Se conservó el comprobante
anterior. Al recuperar el archivo y reintentar, se verificó la pareja pendiente sin
duplicarla. También se ensayó la revocación del acceso durante la segunda lectura.

Ambos simuladores comparten el Mac. Quedan pendientes los permisos en Archivos,
el proveedor externo y el acceso independiente con el origen fuera de servicio.
Una modificación posterior a la última lectura puede pasar inadvertida.

## Un cobro en dos puntos de recuperación

24 de diciembre de 2026. [Propuesta](20-7-cotejo-propuesta.md). Con Swift Testing
en Xcode MCP, el Air M4 simulado escribió dos parejas automáticas en dos carpetas
privadas del Mac. Se detuvo el monitor y terminó la ejecución de origen. El mini
A17 Pro simulado leyó primero la segunda pareja y después la primera, con la llave
y la carpeta y también eligiendo los dos archivos. Ambos usaron 27.2 y datos sintéticos.

| Punto | Pagos | Sin solicitud | Con solicitud sin cerrar | PDF locales | Sin acuse de subida |
|---|---:|---:|---:|---:|---:|
| Tras registrar el cobro | 1 | 1 | 0 | 0 | 0 |
| Tras perder la respuesta de subida | 1 | 0 | 1 | 1 | 1 |

La respuesta perdida procede del doble de almacenamiento. Las dos vías devolvieron
el mismo informe por punto, con su referencia. El almacén de destino conservó cero
ventas y cero entregas. Se retiraron las parejas, las referencias y la sonda temporal.
Los archivos se leyeron fuera del simulador de origen. Ambos simuladores compartían
el mismo Mac. Esto deja pendientes el proveedor real, la custodia independiente,
la identificación de la versión vigente y la reanudación del trabajo en otro iPad.

Las pruebas permanentes cubren también el corte tras pedir número, el número ya
asignado sin PDF, la reconstrucción fallida, la venta cerrada con subida pendiente,
la confirmación final y una venta anulada. En la copia solo se consulta el estado
guardado. No se repiten ni la emisión ni los cobros.

## Espera en origen y conflicto en destino

24 de diciembre de 2026. [Propuesta](20-7-espera-propuesta.md). Con Xcode MCP,
dos simuladores 27.2 y dos carpetas privadas temporales del Mac. La sonda local
de Swift Testing utilizó señales inyectadas de Foundation y datos sintéticos.
Los archivos y la reconstrucción en memoria fueron reales dentro del ensayo.

1. En el Air de 13 pulgadas M4, añadir una unidad y activar las copias. Simular
   una descarga en curso al releer. No se acredita la pareja. Al volver al monitor
   con señal actual, se confirma una sola copia y una sola llave. Cerrar sesión.
2. En el mini A17 Pro, elegir la llave y la carpeta de copias. Simular conflicto
   sobre la copia. No hay informe ni reintento directo. Al retirar la señal y
   elegir de nuevo la carpeta, se reconstruyen 9 y 2 unidades. La vía de copia
   y llave devuelve el mismo informe y referencia. El producto del mini sigue en 8.
3. En ambos destinos, 39/39 con la sonda. Retirados la sonda y los archivos
   temporales. Las pruebas permanentes cubren también el conflicto tras leer
   cualquiera de las piezas y las dos direcciones de anidamiento de carpetas.

No se midió iCloud ni se abrió una cuenta real. Compartir el Mac no demuestra
custodia independiente. La llave de ensayo sigue sin cifrar. Falta validar con
el titular la versión esperada, el proveedor y la recuperación operativa tras pérdida.

## Reconstrucción automática y consulta en orden inverso

El 24 de diciembre de 2026 se probaron dos cortes de una misma jornada sintética.
Se usaron Xcode MCP y dos simuladores con iPadOS 27.2 en el mismo Mac.

En el iPad Air de 13 pulgadas M4, la operación de copia automática recibió primero la
imagen guardada tras el ticket y después la imagen guardada tras la factura con la
subida interrumpida. Las dos procedían del almacén de prueba en disco. La primera
comprobación, una repetición sin cambios y la comprobación inmediata de la factura
produjeron dos copias cifradas y dos llaves sintéticas en carpetas privadas distintas
del Mac. Hubo dos reconstrucciones locales en memoria. Terminó la prueba de origen
antes de consultar en destino. Origen 1/1 en
`RunSomeTests/5EA1F956-BA9B-4265-92CC-D80C83026D1D.txt`.

El mini A17 Pro abrió los archivos con el titular de prueba simulado. Las tres consultas
usaron destinos vacíos independientes y se comprobaron también los PDF no vacíos.

| Consulta | Vía | Existencias | Pagos | PDF | Pendientes | Aviso de fecha anterior |
|---|---|---:|---:|---:|---:|---|
| Tras la factura | Llave y carpeta | 2 | 2 | 2 | 1 | No |
| Tras el ticket | Selección manual de ambos archivos | 4 | 1 | 1 | 0 | Sí |
| Tras la factura otra vez | Llave y carpeta | 2 | 2 | 2 | 1 | No |

En las tres lecturas se conservaron los dos grupos. Las imágenes reconstruidas de la
primera y tercera consulta coincidieron íntegramente. El almacén de la demo receptora
permaneció igual. Destino 1/1 en `RunSomeTests/616EE360-1F53-4596-BE39-AECEAC0C99B3.txt`
y 1/1 en otra ejecución, `RunSomeTests/8E481DA3-27F2-4122-8FB4-8405DF0FA15C.txt`.
Se eliminaron las parejas y el índice de ensayo y se verificó la restauración de la
fuente de tests por huella. Las pruebas permanentes cubren por separado la reconstrucción
del cierre con los dos PDF y el orden de las consultas.

La prueba ejercita los modelos de presentación y los adaptadores. La comparación solo
recuerda en memoria la fecha mayor consultada en la ventana autorizada. Una copia
antigua abierta primero o con la misma fecha no dispara el aviso. El reloj no acredita
vigencia. Quedan pendientes proveedor externo, custodia, comprobación independiente
del titular, dos iPad físicos y reanudación operativa. No se emitieron documentos reales.

## Reintento sin duplicados al escribir y sin volver al selector al leer

El 23 de diciembre de 2026 se repitió el traslado con Xcode MCP 27.3 entre un
iPad Air de 13 pulgadas M4 y un iPad mini A17 Pro simulados, ambos 27.2.
El monitor del Air escribió una copia cifrada y su llave de prueba en dos
directorios privados del Mac. Una señal inyectada de descarga antigua impidió
comprobar la pareja. El comprobante quedó vacío. Al retirar esa señal y reintentar,
el monitor verificó el mismo archivo y seguía habiendo una sola llave. Tras añadir
una unidad y comprobar de nuevo se obtuvieron dos parejas con referencias distintas.
Se detuvo el monitor. Origen 1/1 en `RunSomeTests/EB18E2C1-C79C-4B76-90F6-E3E19F8AF485.txt`.

En una sesión nueva del mini se cotejó la pista de cada llave antes de seleccionar
la carpeta. Se bloqueó por separado cada consulta con la misma señal de descarga.
Tras retirarla se llamó a la acción de reintento sin pasar otra URL. Se reconstruyeron
en memoria las versiones de 8 y 2 y de 9 y 2 unidades. La vía habitual de la demo
también abrió ambas. El inventario propio del mini seguía con 8 unidades del producto
ajustado. Destino 1/1 en `RunSomeTests/A90B6234-E218-485F-9BFE-185D9A43A45A.txt`.

Se retiraron el índice temporal, las copias, las llaves y la prueba de intercambio.
Se comprobó la huella del archivo de tests restaurado. Los casos permanentes están
en CounterAutomaticBackupTests. El ensayo usa el modelo de presentación y archivos
locales. Faltan el selector de un proveedor externo, sus permisos y sincronización,
custodia independiente, dos dispositivos físicos y la recuperación para seguir trabajando.

## Dos versiones con comprobación inmediata y reintento en el receptor

El 23 de diciembre de 2026 se activó la tarea de comprobación de la demo en el
iPad Air de 13 pulgadas M4 simulado, 27.2. Después de la primera escritura se añadió
una unidad de ejemplo y se solicitó la comprobación inmediata. La segunda ejecución
del monitor produjo una referencia distinta. Se conservaron dos archivos cifrados
y dos llaves sintéticas en directorios privados separados del Mac. Se detuvo el ciclo
y terminó la prueba de origen antes de iniciar la de destino.

El iPad mini A17 Pro simulado, 27.2, consultó ambas versiones directamente desde el
Mac con una sesión de prueba nueva. Para cada referencia se inyectó primero el estado
de descarga antigua en la lectura de la copia. La app impidió la consulta y, al quitar
esa señal, aceptó la misma carpeta sin pedir de nuevo la llave. La lectura normal
desde la composición de la demo coincidió en ambas versiones. Primero 8 y 2 unidades,
después 9 y 2. El receptor conservó 8 unidades del producto ajustado.

Xcode MCP 27.3. Origen 1/1 en `RunSomeTests/77535E8C-B8E9-43D9-B0FA-62B8AE13A08D.txt`.
Destino 1/1 en `RunSomeTests/125143FC-98FF-4B6B-B4A5-D59821E84154.txt`. Se retiraron
las dos parejas, el índice efímero de referencias y la prueba con las rutas del Mac.
Los tests permanentes de `CounterAutomaticBackupTests` cubren la orden inmediata y los
estados de descarga por separado. El ensayo no mide tiempos de iCloud ni acredita
custodia fuera del Mac. El siguiente paso físico requiere los originales de prueba
por separado, el primer iPad desconectado y comprobar la fecha de creación y la
referencia, incluidas las de la versión antigua. No usar información del salón.

## Copia automática directa al Mac y lectura en otro simulador

El 23 de diciembre de 2026, Xcode MCP 27.3 y Swift Testing. El iPad Air de 13 pulgadas
M4 simulado, 27.2, escribió directamente desde el ciclo automático de la app a dos
directorios privados temporales del Mac. El archivo cifrado ocupó 78 627 bytes y la
llave sintética 123. No se trasladaron los archivos entre simuladores. Se guardó aparte
un control efímero con referencia, fecha, identidad ficticia, modelo de origen y huella
de los registros de entrega completos con los PDF.

Terminada la ejecución de origen, una segunda en iPad mini A17 Pro simulado, 27.2,
comprobó que el modelo era distinto y usó la llave y la carpeta de copias del Mac.
El intento con otro titular falló sin importar productos, ventas ni entregas. Con el
titular del ensayo se verificaron la referencia y fecha, dos grupos, cinco movimientos,
dos unidades, dos pagos, dos documentos, uno pendiente, y la huella de ambos registros.
La prueba usó el adaptador de la app y un destino independiente en memoria.
Se retiraron la instrumentación intermedia, la pareja y el control externo.

Ambos simuladores comparten un Mac. Esta prueba demuestra escritura automática y lectura
desde otra instalación sin un paso manual de copia. No demuestra custodia independiente,
una subida real a iCloud, pérdida física ni funcionamiento sin el Mac. Para repetir el salto
hay que preparar de nuevo las rutas temporales fuera del repositorio. La prueba permanente
de las dos interrupciones de facturación coteja la imagen completa por la vía de llave
y carpeta y comprueba el rechazo de otro titular en el mismo simulador.

## Dos copias automáticas en otro iPad simulado

El 23 de diciembre de 2026 se activó la comprobación en el mostrador de prueba de un iPad
A16 simulado. Se usaron dos carpetas locales independientes. La primera verificación fue a
las 20:05:09. Tras registrar una entrada se verificó otra pareja a las 20:05:40, con el panel
cerrado. Se detuvo el ciclo. Para simular un transporte externo se copiaron por separado los
archivos a dos carpetas privadas temporales del Mac y de ahí al almacenamiento local de un
iPad mini A17 Pro simulado. Ambos simuladores usaban 27.2. El traslado fue manual.

En el mini se abrieron los archivos con el selector de la app sin crear un punto local.
Se cotejaron la hora y la referencia de ambas versiones con el origen.
[Secuencia en pantalla R6 y R7](../accessibility/evidence/20-7-copias.md).

| Vista | Champú | Mascarilla | Movimientos |
|---|---|---|---|
| Destino antes de abrir | 8 | 2 | Sin consultar |
| Copia reciente | 9 | 2 | 3 |
| Copia anterior | 8 | 2 | 2 |
| Destino tras salir | 8 | 2 | Sin consultar |

La versión antigua también se puede abrir. La fecha y la referencia permiten cotejar los
datos con el origen, sin demostrar que no haya otra copia posterior. Se comprobó igualdad
de los archivos en las tres ubicaciones y se retiraron las seis carpetas de ensayo con sus
doce archivos. Ninguna prueba acredita la sincronización de un proveedor, la recuperación
ante pérdida del titular, el funcionamiento en segundo plano ni el reemplazo del almacén.
Las pruebas de Swift Testing para las dos interrupciones de facturación verifican aparte
el contenido completo recuperado, incluidos los documentos, sin usar datos de clientes.

## Tres pruebas con objetivos distintos

- **Desde Inventario, 20.7.** Ejecutar Debug-Develop con `--franalonso-demo-counter`, iniciar sesión
  de prueba y seguir [la práctica de copia](20-7-guia-fran.md#prueba-la-copia-temporal-con-jesús).
  Solo este perfil ofrece el botón. Se conserva un punto lógico cifrado en la memoria de cada ventana.
  Solo incluye cambios guardados. Dos lecturas en contextos distintos, antes y después del cifrado,
  deben coincidir. Si difieren, se rechaza la actualización y se conserva el punto anterior.
  Esto detecta diferencias observables entre lecturas, sin garantía de aislamiento transaccional.
  La aplicación vuelve a crear las filas en una base vacía en memoria y compara el contenido completo.
  Muestra los recuentos y saldos de esa lectura y descarta la base auxiliar. No cambia la base activa.
  El cifrado y la serialización se hacen fuera del actor principal. Medir el coste de lectura y
  reconstrucción en iPad antes de contemplar volúmenes del salón.
- **Archivos fuera del proceso, 20.7.** Desde el mismo perfil se puede conservar el punto
  mediante dos escrituras explícitas en carpetas distintas y restaurarlo en otra sesión sin punto
  previo. [Práctica guiada](20-7-guia-fran.md#ensaya-el-traslado-a-otro-ipad-con-jesús).
  La fecha viaja cifrada con la imagen lógica. La llave de prueba contiene versión, referencia y
  secreto en claro. No se guarda dentro de la copia ni acredita quién abre la app. Se usa el titular
  de la sesión de destino. No se guardan permisos persistentes de Archivos. Solo se puede acreditar
  la lectura externa probándola en otro dispositivo. Dos carpetas podrían compartir soporte o cuenta.
  Los archivos persisten hasta que los elimine el operador o el proveedor. No hay rotación automática.
- **Traslado del almacén cerrado, 20.6.** El resto de este ensayo documenta el traslado de los archivos
  entre dos simuladores con ayuda de pruebas. Es un formato distinto. La pantalla no puede abrir esos
  archivos ni continuar operando con el almacén reconstruido.

## Qué ocurrió en la jornada

Se usa el ejemplo económico de la [ficha de mostrador](20-1-counter-workflow.md). El catálogo de prueba
contiene un producto, un concepto cobrable vinculado y un corte. Productos y Servicios tienen un grupo de prueba «Lavado» cada uno. No interviene el dictado ni se crean fichas.
La [prueba de integración](../../FranAlonsoTests/CounterRecoveryTests.swift) trabaja con el esquema completo,
el plan de migración de la app y contenedores distintos en disco. Las ventas parten de líneas terminadas.

| Interrupción o repetición | Comprobación al continuar |
|---|---|
| Falla el guardado de una recepción de cuatro envases. | Quedan dos. Aceptar la entrada y repetirla conserva seis. Consumir uno deja cinco. |
| Falla el guardado del pago de cada venta. | La venta sigue sin cobrar y el saldo no cambia. Aceptar y repetir el mismo pago descuenta una sola vez. |
| Ticket en efectivo con corte y un envase. | 39,70 € con 6,89 € de impuesto. Quedan cuatro envases. |
| Factura con registro de tarjeta por dos envases. | 31,00 € con 5,38 € de impuesto. Quedan dos envases. |
| Se pierde la respuesta de la reserva de factura. | La solicitud durable sigue sin número local ni PDF. Al reabrir, dos llamadas con la misma petición recuperan una asignación simulada. Cada familia usa su serie. |
| Se vuelve a abrir después de guardar el número. | El motor recupera la asignación y genera cada PDF una sola vez con la plantilla provisional. |
| La subida falla antes de guardar el PDF remoto o se pierde la respuesta después de guardarlo. | En el primer caso falta la copia remota. En el segundo ya existe. Ambos conservan la factura original local al cerrar. |
| Se abre el directorio duplicado y se reanuda la petición pendiente. | El segundo intento confirma la subida en ambos casos. Hay dos objetos remotos simulados. Al repetir, siguen idénticos los documentos, los recibos finales y los bytes. El origen conserva su pendiente. |

**Resultado en ambos ensayos** — 2 unidades, 5 movimientos contando el saldo inicial, 2 pagos por 70,70 €,
1 ticket y 1 factura consultables mediante la lectura de Historial, 0 fichas. Se comprueban los vínculos
entre línea, producto, movimiento y pago, el catálogo y las operaciones locales pendientes de sincronización.
Confirmar la subida del PDF no vacía las colas de catálogo, stock y ventas.

## 20.7 · Catálogo y protección del arranque

- Al buscar «Lavado» en la copia, Inventario encuentra el producto y Caja solo su concepto vinculado.
  Se comprueban los dos ámbitos, identificadores, nombre, pertenencias codificadas, operación pendiente,
  revisión y ausencia de marca de borrado. Se repite en el origen y en el destino tras el reintento.
- Una copia con solo un grupo vacío rechaza tanto otra cuenta como la falta de vínculo. Tras dañar
  las pertenencias en la copia, el índice da error al abrir y al reintentar. Intentar copiar encima
  falla y se conservan los bytes dañados. Una nueva copia en otra carpeta recupera el grupo del origen.
  Ningún ensayo propone autorizar una copia desconocida en función de su contenido.
- [Arranque](../../FranAlonso/App/Persistence/ModelContainerFactory.swift) comprueba antes de abrir
  un almacén persistente que el archivo, si existe, sea regular y de tamaño positivo. Si falta pero
  hay restos con sufijo `-wal`, `-shm` o `-journal`, interrumpe la apertura. Los errores de consulta
  se propagan. No elimina archivos ni reconstruye saldos. Un archivo no vacío sigue sometido a la
  validación y migración de SwiftData. La comprobación no valida la integridad de una copia ni
  detecta la pérdida de archivos auxiliares cuando existe el principal.
- [Ensayo de entrada](../../FranAlonsoTests/CounterEntryTests.swift) con principal vacío, directorio
  en su lugar o un auxiliar suelto. El fallo no habilita el mostrador ni escribe un sustituto.
  En otro caso el test retiene el archivo original, simula vacío, devuelve el original y reintenta
  expresamente. Reaparece el producto. Esta manipulación se limita a archivos temporales de prueba.

## 20.7 · Traslado protegido entre simuladores

El 18 de diciembre, con Xcode MCP y Swift Testing en Develop, el iPad Air de 13 pulgadas (M4)
generó una copia de 770 621 bytes. El iPad mini (A17 Pro) abrió esa copia en una carpeta nueva.
Ambos simulaban iPadOS 27.2 en el mismo Mac. Se comprobó que los modelos de origen y destino
fueran diferentes. No fue una migración entre dispositivos físicos.

1. Origen. Tras fallar la subida de la factura antes de guardar el objeto, cerrar los contenedores
   sintéticos y usar [la protección de la imagen](../../FranAlonso/Features/Recovery/Data/ProtectedCounterBackup.swift).
   El [adaptador de pruebas](../../FranAlonsoTests/CounterRecoveryStore.swift) admite un directorio
   privado en reposo, con archivo principal y WAL si existe. El índice auxiliar de memoria compartida
   no se transporta. Rechaza enlaces, archivos inesperados y diario de reversión. No usar con escritores
   ni como copiador genérico de una carpeta de la app.
2. Cifrar los datos con AES-GCM de CryptoKit y una clave aleatoria de 256 bits. Autenticar además
   versión, punto esperado y titular opaco exacto, sin incluirlos como cabecera legible. La referencia
   de ensayo contiene por separado la clave, el punto y las huellas SHA-256 de los dos registros de
   entrega codificados con claves ordenadas, incluidos los PDF. Se usaron dos directorios temporales
   privados en el mismo Mac. Esto permite el ensayo sin demostrar independencia de custodia.
3. Destino. Comprobar el modelo distinto y rechazar un vínculo ajeno y la copia truncada antes
   de crear la carpeta de destino. Con el vínculo de ensayo correcto, autenticar, decodificar y
   escribir con nombres fijos y protección completa en un directorio nuevo. Un fallo de publicación
   descarta solo la preparación propia. Reabrir con el plan de migración y el autorizador de la app
   con Keychain simulado. Comprobar que otra sesión tampoco puede leer el contenido ya recuperado.
4. Ambos registros coinciden con las huellas de origen. Se repite la conciliación de grupos,
   saldos, pagos, series, PDF y colas. Reanudar solo la subida de factura. En el transporte simulado
   nuevo se observa un objeto, cero solicitudes de numeración y cero generaciones de PDF. Queda
   el mismo original con el segundo intento confirmado. Reabrir y conciliar otra vez.
5. Se retiraron el archivo, la referencia con clave efímera y la instrumentación específica de
   traspaso. Los [casos permanentes](../../FranAlonsoTests/CounterRecoveryTests.swift) usan el mismo
   formato en contenedores separados del mismo simulador, incluidas las dos interrupciones de subida.
   Para repetir el salto entre modelos se necesita preparar de nuevo el intercambio de ensayo.

### 19 de diciembre · Traslado del contenido lógico

Con Swift Testing en Develop, el iPad Air M4 de 13 pulgadas simuló una factura pendiente de
subida. Se guardó la copia de 78 627 bytes y una llave separada de 121 bytes en directorios
temporales privados del Mac fuera de ambos simuladores. Otra ejecución en iPad mini A17 Pro,
también 27.2, verificó un modelo diferente y usó el titular de prueba procedente de un control
independiente. Coincidieron 2 pagos, 2 documentos, 1 pendiente, 5 movimientos, 2 categorías,
2 unidades y las huellas SHA-256 de los dos PDF. Se retiraron los archivos, el control y la
instrumentación entre modelos. El caso permanente abre el par y compara toda la imagen en
ambas interrupciones de facturación. El ensayo usa el adaptador de la app desde pruebas.
El selector nativo y el traspaso entre simuladores se comprueban por separado.
Las medidas entre modelos son anteriores a la corrección que renueva la llave en cada
exportación. Se conserva el formato y se repite el ensayo permanente con la nueva emisión.

### Próximo ensayo con proveedor externo e iPad físico · Pendiente

Usar solo la demo y un destino de prueba acordado. Seguir la
[guía para Fran](20-7-guia-fran.md#ensaya-el-traslado-a-otro-ipad-con-jesús). En esta variante,
exportar también la primera captura de 8 y 2 antes de la entrada de producto. Anotar aparte
las horas de ambas capturas y sus saldos. Conservar ambas parejas y el origen.

| Comprobación | Resultado que se debe observar |
|---|---|
| Guardar con el proveedor sin conexión | Si el proveedor admite escrituras locales, distinguir la verificación de lectura local del acceso externo pendiente hasta leer desde el otro iPad. |
| Desconectar el primer iPad después de sincronizar | Desde una instalación limpia, localizar la copia fuera del iPad y la llave en la ubicación independiente. Si hace falta el dispositivo de origen, el ensayo falla. |
| Abrir sin llave, con la de otro intento y luego con la correcta | Solo el último intento muestra la fecha prevista y 9 y 2 unidades. El inventario del segundo iPad conserva 8 y 2. |
| Comprobar una pareja anterior válida | La consulta puede abrirla. Detectar la fecha y el saldo anteriores con el control independiente. Detenerse ante cualquier duda sobre la vigencia. |
| Cerrar y volver a abrir la demo de destino | Repetir la lectura sin crear un punto local y sin acceder al primer iPad. Dejar constancia del resultado y del tiempo transcurrido. |

Si falla una comprobación, conservar la última pareja verificada. Un ensayo de consulta completo
sigue dejando pendiente recuperar la operación del negocio y verificar los documentos.

### Variante por referencia en instalación limpia · Pendiente

Preparar con Jesús tres ubicaciones de ensayo independientes y accesibles
desde ambos dispositivos. Usar material ficticio, sin mezclarlo con el del
salón. Anotar en un control separado la referencia, fecha, último movimiento
y saldos de la última versión comprobada en origen. No apuntar la
llave ni rutas privadas en el informe. Tras sincronizar los archivos, dejar el iPad
de origen desconectado y arrancar en una instalación de prueba sin selecciones
previas. No borrar la instalación de Fran.

| Paso | Condición para continuar |
|---|---|
| Sin conexión y con el comprobante más reciente sin descargar, seleccionar la referencia, las llaves y los comprobantes. | Se avisa de que falta el archivo o la descarga. Es posible cancelar o repetir. No se guarda ningún archivo. |
| Recuperar la conexión y seleccionar los tres destinos con la referencia anotada. | Coinciden fecha, referencia, movimientos y saldos. Si el control indica una versión posterior, detenerse y conciliar aunque la copia se abra. |
| Revocar el acceso al comprobante después de revisar y antes de abrir el inventario. | La primera comprobación falla sin recrearlo. Reintentar tras restaurar el acceso o empezar otra consulta. |
| Abrir el inventario separado y recibir tres unidades sobre nueve. | Aparecen doce y una única versión nueva en las tres carpetas. El mostrador original y la caja no cambian. |
| Volver a abrir desde otro dispositivo tras dejar el segundo desconectado. | Se leen doce unidades y el último movimiento con la nueva referencia. Sin repetir la entrada ni activar otra vez los comprobantes. |

Registrar proveedor, versiones del sistema, tiempo hasta la recuperación y
resultado por paso. Si el proveedor no permite provocar una condición, dejar
esa fila pendiente. Si hay dudas de vigencia, pérdida de acceso o movimientos
sin conciliar, conservar las versiones y detener el ensayo. La prueba no
autoriza emisión ni sustitución del almacén del salón.

### Límites antes de una restauración real

- El traslado de archivos en frío sigue separado del mostrador. El ciclo de 30 segundos
  solo existe en el ensayo. No hay calendario ni restauración de datos del salón. El ensayo limita el origen a 8 MiB y el archivo
  cifrado en memoria a 12 MiB. No se ha determinado la capacidad para una jornada real acumulada.
- La última copia aceptable se identifica desde fuera del archivo. Cambiar solo el punto invalida
  la apertura. Presentar juntos una referencia antigua y su copia anterior aún funcionaría. Hace
  falta una referencia fiable del último punto y conciliación de los cambios posteriores. El cifrado
  no acredita la consistencia de un origen ya dañado.
- Fran indica el 24 de diciembre que no tiene dónde guardar copias del negocio y elige a Jesús para acceder a la copia si pierde el iPad y custodiar la clave. Concretar dónde guardar la clave fuera del iPad,
  cómo recuperarla y revocarla, cómo se acredita al titular en un equipo limpio, dónde guardar la
  copia y qué hacer si falta la clave. No transmitir contraseñas ni claves en el cuestionario.
  Antes de conectar la restauración, resolver el vínculo independiente del nuevo dispositivo,
  interrumpir y recuperar la preparación, probar el volumen previsto y verificar ambas series.

## Qué protege la prueba y qué falta en la app

- El [ensayo de acceso](../../FranAlonsoTests/CounterRecoveryAccessTests.swift) exige que la copia de prueba
  exista antes de abrirla. Rechaza una sesión diferente del vínculo y un almacén con una sola fila de
  documento sin vínculo. Una versión desconocida del registro da error de lectura y conserva sus bytes.
  El original permanece legible. Solo el ensayo exige que ya exista una base al reabrir. La app
  permite un primer arranque sin archivos. No distingue todavía la pérdida completa del conjunto
  de una instalación nueva. Queda por decidir cómo obtener esa certeza sin crear vínculos inseguros.
- El [adaptador de autorización](../../FranAlonso/Features/Authentication/Data/Adapters/KeychainLocalPrincipalDataSource.swift)
  usa un vínculo local. Simulamos un vínculo ya verificado para la prueba positiva. Según
  [ADR 0021](../ADRs/0021-local-store-principal-authorization.md), si el vínculo falta y hay datos, incluso
  el titular queda bloqueado. El vínculo de destino por sí solo tampoco prueba la procedencia de una copia.
  Antes de importar habrá que autenticar la copia y al titular de origen y resolver un destino ya vinculado.
  Nunca sustituir el almacén de otro usuario ni crear un vínculo por deducción.
- Los casos de acceso anteriores del [entorno de prueba](../../FranAlonsoTests/CounterRecoveryStore.swift) duplican un directorio temporal
  sintético sin escritores tras comprobar la liberación de los contenedores. No acredita una copia coherente
  en caliente ni una recuperación tras pérdida física. No exporta Keychain. No se debe copiar manualmente
  una base de producción. Se descartan los directorios temporales al terminar.
- La prueba invoca explícitamente el motor de 13.10 tras el cierre. La [consulta de 20.5](20-5-ensayo-documentos.md)
  solo relee. Falta integrar la reanudación autorizada en la app, recuperar originales ausentes y comprobar la
  numeración y conservación remotas. No se contactó con Firebase, almacenamiento externo, correo ni banco.

## Si hay una incidencia en el mostrador

Guion para validar con Fran antes de usar datos reales.

1. Si la app no abre o faltan datos, detener la operación afectada. Conservar el dispositivo y la instalación.
   No borrar, reinstalar, empezar de cero ni cambiar de cuenta para intentar desbloquearla.
2. Si el pago ya aparece registrado, comprobar la venta, el saldo y el estado del documento. No repetir el
   cobro, la salida de stock ni la emisión. Si hay duda sobre el pago externo, cotejarlo antes de seguir.
3. Si falta un acuse, conservar la solicitud y contrastar el estado remoto con quien dé soporte. Un PDF local
   no prueba que exista una copia recuperable. Volver a consultar no inicia una subida.
4. Si se pierde el iPad o el almacén sigue inaccesible, detener la emisión en la app, avisar al responsable
   y usar el procedimiento de continuidad acordado previamente. Si hay discrepancias, no reanudar hasta conciliar.

## Para poder entregar V1

- Fran y Jesús deben acordar pérdida máxima de cambios, plazo de recuperación, quién ayuda, quién restaura
  y cómo continuar durante el corte. Decidir qué ocurre con las operaciones posteriores a la última copia.
- El equipo debe elegir y aprobar custodia, cifrado, acceso y recuperación de claves, política de conservación
  y comprobación de integridad. Cubrir catálogo, grupos y pertenencias, vínculos y precios, movimientos, ventas y pagos, solicitudes,
  originales y recibos, historial y colas. Contrastar ambas series con la autoridad antes de emitir de nuevo.
- Hacer un ensayo autorizado en otro dispositivo limpio. Registrar fecha y último cambio cubierto, interrumpir
  con y sin red, restaurar sin sobrescribir el origen, impedir acceso ajeno, detectar copia incompleta o antigua,
  reanudar pendientes y comparar importes y documentos con el último estado conocido. Repetir con los formularios
  dictados y revisados. Anotar solo resultados agregados, sin PDF, direcciones ni identificadores.
- [Registro de validación](phase-20.md) · [Plan de entrega](20-plan-entrega-fran.md) · [Integración](../specs/17_sync_integration_hardening.md).
