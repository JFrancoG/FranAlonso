# 20.7 · Copias de seguridad en el mostrador de prueba

**E.** 18 de diciembre de 2026. Debug-Develop, datos de ejemplo. Desde Inventario hasta el
retorno al mostrador. [Acceso y sesión](20-2-counter-entry.md) mantienen su propia matriz.
El estado del panel y sus mensajes proceden de CounterBackupViewModel. La operación en curso
tiene anuncio y el resultado pide foco en el encabezado. Al cerrar se pide foco en la herramienta.
Son intenciones de código, pendientes de escucha con ayudas.

**T.** Swift Testing cubre la conservación del punto, errores, autorización y reintento.
[Registro y alcance de las pruebas](../../progress/phase-20.md).

**P.** Xcode MCP 27.3. Previews de CounterBackupScreen, con los mismos nombres locales que el
registro de la fase. `done` seguido de estado (0 inicio, 1 copia, 2 consulta, 3 error de restauración)
y variante (0 Large ES claro vertical, 1 XXX Large EN claro horizontal, 2 AX 5 ES oscuro vertical).
iPad A16 27.2 simulado, más consulta en iPhone 17e 27.2 y dos muestras de contraste aumentado.
La hora y los nombres del inventario son datos de ejemplo. Las capturas son de la parte visible,
sin demostrar acceso por desplazamiento a todas las filas. En AX 5 compacto el aviso ocupa casi todo el alto y hay que desplazarse para
ver el resultado. En XXX Large también puede quedar una acción bajo el pliegue. Los estados
visibles se redistribuyen sin elipsis. En los PNG originales se midió luminancia relativa sRGB
del píxel de texto o trazo más contrastado frente al fondo dominante en regiones acotadas.
En `done10` el aviso #0D0D0F sobre blanco da 19,42:1 y el borde izquierdo de Restaurar
#2C2C2F da 13,92:1. En `done32` el comienzo del error en AX 5 da 21:1. En los dos
`increase` (Large, ES, claro y oscuro) el aviso da 21:1 y los bordes 18,58:1 y 17,78:1.
Muestreo puntual, sin inferir mínimos de toda la pantalla. La preview `shellI0` muestra el
perfil normal sin herramienta de copia. Para el acceso de la demo se usa R.

**R.** Xcode MCP DeviceInteractionSynthesize, sesión Fran QA Counter Backup, iPad A16 27.2
simulado, vertical en castellano. Evidencia local, sufijos de jerarquías y capturas del 18 de diciembre.
El recorrido precede a la aclaración del aviso sobre volver al mostrador y al rechazo adicional
de trabajo sin guardar en el destino. P contiene el texto actualizado.

| Acción | Observación | Artefactos |
|---|---|---|
| Entrar, crear y cerrar | Herramienta con nombre, Crear copia y Volver al mostrador. 2 movimientos. | 18_12_58_608, 18_13_02_250, 18_13_07_704, 18_13_14_225 |
| Registrar entrada, reabrir y cancelar sustitución | Inventario 9 y 2. Desplazamiento para acceder a Actualizar copia. Se mantiene la hora inicial. | 18_13_34_834, 18_13_36_155, 18_13_47_887, 18_13_49_234, 18_13_53_145 |
| Consultar, volver, actualizar y consultar | Pares de nombre y saldo 8 y 2. Tras confirmar cambia la hora, 3 movimientos y saldos 9 y 2. Acciones internas 548 × 60 pt y diálogo 288 × 48 pt. | 18_13_54_323, 18_13_58_326, 18_14_01_659, 18_14_02_774, 18_14_03_965 |
| Abrir y cerrar desde ambos extremos verticales | Barra de acceso 45,5 × 36 pt y cierre 36 × 36 pt. Ambos responden a −21,5 y +21,5 pt respecto al centro. Queda por medir toda la superficie de 44 × 44 pt. | 18_14_22_833, 18_14_24_220, 18_14_27_763, 18_14_29_155 |

**P2 y R2.** El primer POST detectó una **Falla** en 1.4.3. En el diálogo anterior,
`18_13_49_234` y `18_14_01_659`, mensaje de 3,32–3,36:1 y acción de 2,74:1 sobre el
fondo del sistema. Se retiró ese diálogo. El panel ahora pregunta si se desea sustituir la copia,
explica la pérdida del punto anterior y presenta Cancelar antes de Actualizar copia.
Al entrar se pide foco en el encabezado y al cancelar en la acción de actualizar.

- `redo40`, `redo41`, `redo42` son las variantes 0, 1 y 2 de P para la confirmación. En Large ES
  claro se midieron 19,15:1 en el aviso y 20,73:1 en la acción, 11,88:1 en su borde. En XXX Large EN
  el aviso dio 19,66:1 y en AX 5 ES oscuro 21:1. En AX 5 se ven ambos botones completos en el iPad.
  En `redo40increase` y `redo42increase`, Large ES, el texto de ambos controles dio 21:1.
  Dos renders iniciales de la variante clara con contraste aumentado mostraron el resumen.
  Se descartaron y se verificó la confirmación al repetir en horizontal y vertical.
  `redo10`, `redo20`, `redo30` repiten copia, consulta y error en Large ES.
- R2. Fran QA Retest Copies en el mismo simulador y configuración que R. Desde
  `18_25_15_498` se abre el panel (`18_25_18_667`) y se crea la copia (`18_25_22_126`).
  En `18_25_25_026` el mensaje da 18,90:1 y los botones Cancelar y Actualizar copia 18,54:1
  y 18,14:1 sobre #F3F4F2. Ambos miden 548 × 60 pt. Cancelar figura como Focused.
  Se conserva la hora al cancelar (`18_25_28_047`), al volver a confirmar (`18_25_31_161`)
  se actualiza de 18:25:21 a 18:25:34 (`18_25_34_240`). Restauración 8 y 2, vuelta a la copia
  y al mostrador en `18_25_37_386`, `18_25_40_235`, `18_25_43_523`. Al cerrar, la jerarquía
  marca Cerrar sesión como Focused. Esto no demuestra dónde aterriza VoiceOver. Comprobar
  explícitamente el retorno a Copias de seguridad en D antes de aceptar 2.4.3.

**E3.** 19 de diciembre de 2026. Perfil de mostrador sintético, Xcode MCP 27.3. Guardar y abrir
en dos pasos con el selector de Archivos. La llave no se presenta en pantalla. El usuario elige
un archivo y el sistema autentica la correspondencia, sin exigir que recuerde un código. La captura
externa tiene fecha y encabezado propios. Errores de carpeta, de guardado y lectura, cancelación,
reintento y cambio de sesión. El título del paso, el mensaje de error y los botones de entrada tienen
solicitudes de foco independientes. [Pruebas de archivos](../../../FranAlonsoTests/CounterTransferTests.swift).

**P3.** Previews locales en `FranAlonso-20.7-traslado`. El número tras la f indica inicio (0),
punto temporal (1), exportación (5), separación de la llave (6), abrir copia (7), abrir llave (8),
guardado (9) y consulta externa (10). Tras el guion, 0 corresponde a Large ES claro vertical,
1 a XXX Large EN claro horizontal y 2 a AX 5 ES oscuro vertical. iPad A16 27.2 simulado salvo
variante compacta. Las muestras p son anteriores al ajuste de espaciado y foco. El texto alternativo y las solicitudes de foco se inspeccionan por separado.
El aviso y los dos botones de la llave caben en la muestra AX 5. El resto del panel se desplaza.
Muestras sRGB sobre PNG original, píxel más contrastado de la región frente al fondo dominante.
En `f6-0`, aviso 19,90:1, acción de carpeta 19,78:1 y borde izquierdo 11,70:1. En `f6-1` el
aviso dio 19,90:1 y en `f6-2` 21:1. En `f6-0contrast` y `f6-2contrast`, Large ES y contraste aumentado,
aviso y acción 21:1 con bordes de 16,29:1 y 15,76:1. En `f6-2compact`, iPhone 17e 27.2 en AX 5,
hay que desplazarse hasta las acciones. La primera imagen de consulta en AX 5 mostró el resumen
de la ventana. Se descartó y se comprobó el título externo en la repetición `f10-2`.
En `shell0-0`, `shell0-1` y `shell0-2` el perfil normal mantiene su navegación sin botón de demo.
Comprobar desbordamiento de barra en AX 5. No se infiere el mínimo de pantalla ni del selector nativo.

**R3.** Xcode MCP DeviceInteractionSynthesize. Sesión Fran Archive Transfer en iPad A16 27.2
simulado, español vertical. Solo sandbox local En mi iPad, sin iCloud ni archivos de terceros.
Sufijos de capturas y jerarquías del 19 de diciembre.

- Inventario `02_26_51_483`, panel `02_26_56_475`, crear `02_26_57_877`, guardar `02_26_58_907`,
  selector `02_27_05_344`, cancelar `02_27_22_958`, reabrir `02_27_28_311`, elegir carpeta
  `02_27_46_158`. En `02_27_49_834` el aviso de llave dio 19,02:1 y los botones 18,68:1
  y 18,50:1, ambos con marco de 548 × 60 pt.
- Elegir la misma carpeta `02_27_57_022` deja la operación en el paso de llave con un mensaje
  que indica cómo corregirlo (`02_28_01_794`). En este error la jerarquía marca Volver al
  mostrador como Focused. Verificar anuncio y foco real con ayudas. Al usar otra carpeta se
  ven los dos archivos guardados (`02_28_30_561`). Desplazamiento hasta Restaurar desde
  archivos `02_28_37_663`, primer paso `02_28_41_167`.
- Selección de la copia en `02_28_52_563`, segundo paso `02_28_57_960`, selección de llave
  `02_29_11_897` y consulta en `02_29_16_926`. Recupera la fecha 02:26:57, 8 y 2 unidades.
  Volver responde, aunque el borde inferior aparece parcialmente fuera de la zona visible.
  Inventario conserva esos saldos en `02_29_21_479`. Al cerrar, Focused en Cerrar sesión.
  En el login de esta prueba fue necesario tocar el extremo del campo de correo. Comprobar
  en la [entrada](20-2-counter-entry.md) antes de cerrar PLU-25.
- Se redujo la separación vertical del resumen, se distingue cada encabezado de paso al pedir
  foco y se añadió una petición de foco de teclado al volver al mostrador.

**R4.** Sesión Fran Archive Reopen, mismo iPad A16 simulado tras instalar y lanzar de nuevo.
Inventario `02_32_48_956`, panel sin punto `02_32_52_651`. Se abre la copia de R3 antes de crear
un punto local. Selección de la copia en `02_33_07_569`, segundo paso en `02_33_12_233`, llave
en `02_33_25_187`. La vista recuperada en `02_33_31_101` muestra 02:26:57, 8 y 2 unidades y
Volver completo en esta muestra (548 × 60 pt, y de 831 a 891). Se regresa al panel sin punto
`02_33_35_052` y a Inventario `02_33_36_133`. La jerarquía sigue marcando Cerrar sesión como
Focused. Pendiente comprobar retorno con teclado completo y VoiceOver físico. Nueva copia a las
02:33:49 (`02_33_49_644`), selección de llave `02_34_11_325`, dos copias en `02_34_15_969`,
rechazo de carpeta repetida `02_34_21_029`, segunda carpeta `02_34_33_124` y éxito
`02_34_37_407`. Se mantiene Focused en Volver al mostrador ante error y éxito. Las dos parejas
de prueba y las carpetas temporales se retiraron tras comprobar el resultado. No hay evidencia
de proveedor exterior por interfaz ni de ayudas físicas.

**P4.** Revisión de la referencia pública tras la primera auditoría. Mismo método de P3,
variantes `post7`, `post8` y `post9` con sufijos -0, -1 y -2. Se han comprobado el texto del aviso,
la referencia agrupada con su título y el ajuste del botón. En el iPad se ven la referencia
y las dos acciones también en AX 5. Contraste de la referencia en `post8-0`, `post8-1` y
`post8-2` de 20,01:1, 20,73:1 y 21:1. En `post8-0contrast` y `post8-2contrast`, ambos
21:1 con Large y contraste aumentado. Se descartó la primera captura clara de contraste
aumentado que mostraba el resumen y se repitió. En `post8-2compact` es necesario desplazar.
La referencia se muestra solo si el nombre sigue el formato del ensayo. La app solicita su
deletreo. Comprobar la locución y el cambio de foco tras el selector con VoiceOver en D.

**R5.** Fran Archive Reference en el mismo simulador tras renovar las llaves por exportación.
Se creó el punto en `02_48_06_588` y se guardó en dos carpetas locales en `02_48_52_985`.
El nombre de la copia en `02_49_12_939` y el de la llave en `02_50_02_140` empiezan por la
misma referencia de ocho caracteres. Coincide con la etiqueta agrupada entre las instrucciones
y las acciones en `02_49_18_490` y `02_49_18_976`. Muestras de contraste sobre esta última
captura, referencia 18,14:1 y acción 18,68:1. En `02_50_07_439` se leen 02:48:06, 8 y 2.
Los botones principales miden 548 × 60 pt. Volver al mostrador figura con foco y marco de
36 × 36 pt. Pendientes el área táctil efectiva y el foco de VoiceOver. Retirados la pareja
y los dos directorios de prueba. Se conservan las capturas locales `referencia` y `consulta`.

**E4.** 23 de diciembre de 2026. [Propuesta](../../progress/20-7-automaticas-propuesta.md)
y [pruebas](../../../FranAlonsoTests/CounterAutomaticBackupTests.swift). La ventana activa
solo programa comprobaciones con consentimiento y dos destinos. Pausa al salir del primer
plano. Detener, reintentar o salir de la cuenta sin esperar al temporizador. Error recuperable
por texto y acción. Se anuncia la pausa fuera del panel y el paso solicita foco dentro de él.
La revisión de otra sesión permite cotejar referencia y hora sin teclear la referencia.
Sin límites de tiempo para completar la selección. Los criterios 2.2.1 y 2.2.2 deben considerar
también el ciclo de actualización, que se puede detener sin perder la última pareja.

**R6.** Xcode MCP 27.3, Fran Auto Source, iPad A16 27.2 simulado, castellano vertical.
Apertura `20_03_46_760`, carpetas `20_03_50_148` y `20_04_32_954`. En la primera
verificación `20_05_09_908` la referencia tiene un contraste de 17,82:1 y la acción
Detener de 18,56:1. En el aviso sobre la llave, 19,02:1. Muestreo P3 de PNG original.
Volver al mostrador pasa de la cruz de 36 × 36 en R5 a un botón de texto de 548 × 60 pt
en esta muestra, 20,99:1. Funciona en `20_05_19_562`, con Focused en Cerrar sesión.
Entrada +1 en `20_05_37_916`, saldos 9 y 2 en `20_05_42_593`. Se reabre el panel en
`20_06_16_341`. Se ve la nueva referencia de las 20:05:40 tras la primera de las 20:05:09.
Desplazar en `20_06_20_924` muestra Detener completo y separado del cierre. Se detiene en
`20_06_25_865`. Después del ensayo se adelantó Detener por encima de las explicaciones
y se situó la acción de Copias antes que Cerrar sesión en la barra del perfil de prueba.

**R7.** Fran Auto Receive, iPad mini A17 Pro 27.2 simulado, vertical 744 × 1133 pt, ES.
Se usa una instalación sin punto manual. La herramienta Copias figura primero en la barra
en `20_10_13_541`. Restaurar desde archivos mide 548 × 60 pt en `20_10_17_791`.
Tras el [traslado de dos parejas](../../progress/20-6-ensayo-recuperacion.md), se elige
la copia reciente y su llave. La referencia y hora coinciden con R6 en `20_11_26_469`.
Tras desplazar en `20_11_35_432`, saldos 9 y 2 y tres movimientos. Volver a Copias en
`20_11_39_476`. Mismo recorrido para la anterior en `20_12_07_954`, `20_12_34_399` y
`20_12_40_503`, con saldos 8 y 2 y dos movimientos. Los dos botones de vuelta miden
548 × 60 pt cada uno a distintas alturas. Se recupera el mostrador con 8 y 2 en
`20_12_45_284` y `20_12_49_805`. No aparece Focused en el árbol final. Comprobar
retorno y locución con ayudas. El selector recuerda la última carpeta. Es necesario
navegar a la otra en cada paso. No se acreditan tiempos ni manejo autónomo de Fran.

**P5.** 23 de diciembre, Xcode MCP 27.3. iPad A16 27.2 simulado con variantes -0
Large ES claro vertical, -1 XXX Large EN claro horizontal y -2 AX 5 ES oscuro vertical.
Se revisan `a0` inicio, `a10` consulta externa, `a11` y `a12` carpetas, `a13` activación,
`a14` pausa y `a15` solapamiento. El cierre queda separado al pie y las etiquetas visibles
se ajustan. En horizontal hay que desplazar para completar la consulta. En AX 5 vertical
se ve el aviso de la llave y la activación completa. Hace falta desplazar para Cancelar,
ver los saldos, detener en el resumen y reintentar en pausa. En `a12-2compact`, iPhone
17e 27.2, el cierre ocupa dos líneas y hay que desplazar ya para terminar de leer el aviso.
Comprobar el alcance de la última acción con cada ayuda en D.

Muestreo puntual según P. Texto del aviso de la llave en `a12` de 19,90:1, 19,78:1 y
21:1. En `a12-0contrast` y `a12-2contrast` con contraste aumentado, Large ES sobre
claro y oscuro, 21:1. Se descartó la primera captura clara porque mostraba el resumen.
Detener en `a13-0` de 20,62:1 y error en `a14-2` de 21:1. Referencia en `a10-0` de
19,66:1 y en las dos consultas de R7 tras desplazar de 17,56:1 y 17,81:1.
[Acceso al panel desde el aviso de pausa](20-2-counter-entry.md).

El resumen manual `a1` y la selección de llave `a8` se repitieron en iPad mini A17 Pro
27.2 simulado con las tres variantes de P5 tras agotar el tiempo en A16 y Air al pedir
el resumen. En AX 5 se ven la referencia y ambas acciones del selector de llave completas
por encima del cierre. Para revisar el resumen y acceder a las acciones manuales se
requiere desplazar en AX 5 y en XXX Large horizontal.

**E5.** El POST detectó una omisión en 4.1.3. Si la comprobación fallaba durante
una transferencia o confirmación, ni la barra ni la hoja anunciaban la pausa al regresar.
Se aplaza el aviso por identificador de pausa hasta el fin de la operación manual o el cierre
de la hoja. Si se está creando o restaurando una copia manual, su resultado conserva
la solicitud de foco. Se evita repetir el anuncio al reabrir. Una pausa inmediatamente
visible en la hoja sigue solicitando foco en el encabezado. La prueba
`pauseAnnouncementWaitsForManualWorkAndIsNotRepeated` verifica las intenciones,
sin acreditar el orden ni la audición. Reutilizar P5 y R7 para el diseño, que no cambió.
En D comprobar especialmente la vuelta del selector, cancelar y confirmar, reintentar
y cerrar directamente, incluida la locución del resultado manual sin interrupción.

**E6.** 23 de diciembre de 2026. [Propuesta](../../progress/20-7-verificacion-externa-propuesta.md)
y [guía del ensayo](../../progress/20-7-guia-fran.md). En la consulta por llave y carpeta
no hace falta apuntar ni escribir un identificador para seleccionar los dos archivos.
Se conserva la llave durante el reintento de la carpeta. La opción de elegir ambos
archivos sigue disponible para nombres cambiados y parejas antiguas. El título del paso,
el mensaje de error y la vuelta a Buscar copia con la llave tienen solicitudes de foco.
La última verificación indica que se hizo en el iPad actual. El estado de subida del
archivo cifrado usa texto. El cambio de ese estado en la sección activa solicita un
anuncio localizado si no hay acción manual en curso. Pendiente comprobar la escucha.

**P6.** Xcode MCP 27.3. iPad mini A17 Pro 27.2 simulado, variantes -0 Large ES claro
vertical, -1 XXX Large EN claro horizontal y -2 AX 5 ES oscuro vertical. `b0` inicio,
`b1` punto manual, `b13` subida sin confirmar, `b14` pausa, `b16` llave, `b17` carpeta,
`b18` error, `b19` pendiente, `b20` incidencia y `b21` presencia comunicada por iCloud.
Las señales de iCloud son simuladas. El acceso desde inicio y las acciones de los dos
pasos se leen completos en las tres variantes. AX 5 requiere desplazar para reintentar
tras el error, leer el estado del proveedor y alcanzar las acciones del resumen manual.
En horizontal XXX Large también hay contenido bajo el pliegue. Volver al mostrador
permanece separado en el borde inferior. No se infiere que toda la ruta sea accesible.

Contraste puntual con el método P. Buscar copia con la llave, 20,36:1 en `b0-0` y 21:1
en `b0-2`. Error de carpeta, 20,48:1 en `b18-0` y `b18-1` y 21:1 en `b18-2`.
Mismo error con contraste aumentado en Large ES, claro y oscuro, 21:1 en
`b18-0contrast` y `b18-2contrast`. Se repitió la captura clara que inicialmente
mostraba el resumen. Señal de error en `b20-0` de 20,36:1 y presencia informada en
`b21-1` de 20,48:1. En D, probar cambio de estado con foco en Detener y la nueva ruta
con lectura seguida, teclado y controles por voz y por botón.

**R8.** Xcode MCP 27.3, Fran Lookup Trial. iPad A16 27.2 simulado, vertical en
castellano, 820 × 1180 pt. 23 de diciembre. Las capturas son de la versión de P6,
antes del ajuste de espacio inicial y de la aclaración sobre la carpeta predeterminada.

- Entrada con 8 y 2 en `21_30_17_481`. En `21_30_22_250` el botón de configuración
  termina en y 864 y el cierre empieza en y 852. Tras desplazar en `21_30_26_874` el
  botón se ve entero, y 768–828. Acciones de 548 × 60 pt.
- Primera copia automática y lectura local en `21_31_16_080`, con «No hay confirmación
  de subida» a 18,67:1. Detener en `21_31_19_747`. Elección de llave en `21_31_24_972`
  y `21_31_30_974`, carpeta en `21_31_35_907`. Acciones de 18,68:1 en cada paso.
- El selector recuerda la carpeta de las llaves. Al elegirla en lugar de la de copias se
  muestra el error en `21_31_47_672`, 19,02:1. La acción para repetir da 18,79:1.
  Sin repetir la llave se elige la carpeta correcta. En `21_32_07_863` y `21_32_12_127`
  coinciden la referencia, la fecha, 8 y 2 unidades y dos movimientos. Volver a Copias
  y al mostrador en `21_32_17_531` y `21_32_22_350`. Saldos originales, sin dato de
  foco final en la jerarquía. Área de Copias en barra de 45,5 × 36 pt. Pendiente en D.
  Sesión cerrada y archivos y carpetas de la prueba retirados.

**R9.** Mismo simulador y ajustes en Fran Lookup Layout. Tras reducir el espaciado de
inicio, Configurar se ve entero sin desplazar en `21_34_12_003`. De y 764 a 824,
28 pt antes del cierre. Pulsación y cancelación en `21_34_16_114` y `21_34_19_648`.
Buscar copia con la llave mide 548 × 60 pt e inicia el primer paso en `21_34_24_580`.
Se cancela en `21_34_29_067`. Ambos botones Cancelar de 548 × 60 pt. Inventario intacto
en `21_34_33_893`. Sin confirmación del foco real. El ajuste resuelve la visibilidad
inicial observada en R8 para esta configuración. Quedan el giro, el teclado y el tamaño
efectivo de la herramienta de barra en D.

**P7.** Tras R8, 26 renders en el mismo mini y variantes de P6. `c0`, `c13`,
`c14`, `c17`, `c18`, `c19`, `c20` y `c21` repiten los estados de igual índice.
Se conservan `b1` y `b16` sin cambios. En `c0-1` se ve Configurar completo, 20,36:1.
En `c0-0`, Buscar copia con la llave da 20,48:1. En `c17-2` la aclaración sobre la
carpeta y los dos botones aparecen completos. Error de carpeta de 20,48:1 en claro,
21:1 en AX 5 oscuro y 21:1 en ambas variantes de contraste aumentado Large.
Se descartó otra captura inicial de `c18-0contrast` que mostraba el resumen.
Mensaje de incidencia en `c20-0` y de presencia en `c21-1`, ambos a 20,48:1.
En AX 5 se requiere desplazar hasta los mensajes de subida y las acciones tras error.
Repetir la ruta con las ayudas en D.

**E7.** El POST detectó una posible omisión en 4.1.3. En E6 la creación y la
recuperación manual descartaban los cambios de subida y la transferencia y la
confirmación ocultaban el observador. El observador se sitúa ahora en la raíz de la hoja.
El ViewModel distingue cada ciclo y consume una sola vez la última señal vigente cuando
queda libre el panel. Detener o perder autorización descarta la señal. La locución se
solicita con prioridad baja, sin mover el foco manual. Swift Testing comprueba las
intenciones, incluidos el reinicio del ciclo y el cambio de incidencia a presencia comunicada
antes de regresar. Se conserva P7 sin cambios de aspecto. En D verificar si VoiceOver
lee el aviso completo después del resultado manual y si evita duplicados o interrupciones
al volver del selector. El estado sigue Pendiente.

**E8.** 23 de diciembre de 2026. [Propuesta](../../progress/20-7-comprobacion-inmediata-propuesta.md)
y [guía](../../progress/20-7-guia-fran.md). Comprobar cambios ahora solicita un ciclo
sin esperar al temporizador. No se puede iniciar durante una escritura. La comprobación
local y la creación se muestran con rótulos distintos, agrupados con su fecha y hora.
Se conserva el deletreo de la referencia. La pausa muestra antes la explicación y las
acciones que las fechas del último éxito. Al recuperar, un aviso de descarga o conflicto
indica cómo reintentar en el mismo paso. Se solicita foco de error. Al reabrir durante
la comprobación se solicita el encabezado automático. Sin nueva cuenta atrás ni gestos
obligatorios. Comprobar en D la secuencia de lectura del título, la fecha y la subida.

**P8.** Xcode MCP 27.3 en iPad mini A17 Pro simulado, 27.2. En la carpeta local
`FranAlonso-20.7-comprobacion` hay 22 muestras vigentes. Sufijos 0, 1 y 2 como P6.
`p13` activa, `p14` pausa general, `p22` descarga que impide verificar, `p23` descarga
que impide abrir y `q24` comprobación en curso en las tres variantes. También
`p19-0`, `p20-1` y `p21-2` con las señales de subida. Sufijos 3 y 4 en `p13` y
`p23` para Large ES con contraste aumentado, claro y oscuro.
El compilador de previews falló de forma intermitente al transformar las referencias
de método del selector y de Button. Se usaron closures explícitas que delegan las
mismas intenciones. Pasaron después los 22 renders seguidos.
En `p24-2` se veía solo el comienzo del título al reabrir. Se ajustó la posición
inicial de ese estado y se repitieron sus tres muestras. En `q24-2` ya aparecen el
título completo y Detener. En `p22-2` se ven aviso, Reintentar y Detener. En AX 5
se necesita desplazamiento vertical para alcanzar Comprobar cambios ahora y para
repetir el paso de carpeta. En horizontal XXX Large la guía puede continuar abajo.

Muestreo puntual según P, sRGB del PNG leído mediante sips. Texto de Comprobar
cambios ahora en `p13-0` de 20:1 y borde de 18,06:1. Error de recuperación en
`p23-0` de 20,24:1. En ambas apariencias de contraste aumentado esas dos muestras
de texto alcanzan 21:1. Aviso de pausa en `p22-0` de 20,73:1 y `p22-2` de 21:1.
Estas muestras no acreditan el contraste completo ni la operación con ayudas.

**R10.** Fran Check Now, iPad A16 27.2 simulado, castellano vertical, 820 × 1180 pt.
Selector nativo con dos carpetas de ensayo locales. Las filas no aparecían en su
jerarquía. Se recurrió a la captura tras comprobar que el punto genérico no respondía.
Primera copia en `22_38_59_357`. Creación y comprobación a las 22:38:58.
Con Comprobar cambios ahora, sin cambiar stock, en `22_39_05_950` la comprobación
avanza a las 22:39:04. La fecha de creación y la referencia coinciden. Se lee la falta
de confirmación de subida. Comprobar, Detener y Volver, 548 × 60 pt, visibles y
operables sin desplazar a mano. Detención en `22_39_10_216` y vuelta a Inventario
en `22_39_10_979` con 8 y 2 unidades. Cerrada la sesión y retiradas la copia,
la llave y las carpetas temporales. Sigue pendiente medir el área efectiva del botón
de barra, 45,5 × 36 pt en la jerarquía, y validar foco y locución con ayudas.

**E9.** 23 y 24 de diciembre de 2026. [Reintento](../../progress/20-7-reintento-de-pareja-propuesta.md)
y [traslado entre simuladores](../../progress/20-6-ensayo-recuperacion.md).
El paso de carpeta muestra los ocho caracteres de la llave sin verificar, con intención
de deletreo. El nombre del archivo no se muestra. Tras el error de descarga se ofrecen
Reintentar en esta carpeta y Elegir otra carpeta antes de la explicación. Ante un fallo
general de lectura solo se ofrece cambiar de carpeta. Se conserva Cancelar. El nuevo
intento solicita anuncio de trabajo y foco si vuelve a fallar. Swift Testing cubre
descarga repetida, selección cancelada, cambio de carpeta, invalidación y revocación.
Botones de texto con mínimo de 44 pt más relleno en código. Pendientes el área
efectiva, el retorno del selector, la lectura del código y el foco tras dos errores.

Tras el primer POST, el aviso ES/EN indica conservar las versiones y detenerse ante
un conflicto. El selector limpia el fallo general al volver a abrirse. Dos devoluciones
con error vuelven a cambiar el estado observable, cubierto en Swift Testing. El fallo
de descarga se conserva para poder reintentar tras cancelar el cambio de carpeta.
Sigue pendiente confirmar con VoiceOver la recepción de cada petición de foco.

**P9.** Xcode MCP 27.3 en iPad mini A17 Pro simulado, 27.2. Carpeta local
`FranAlonso-20.7-reintento`. Once capturas finales. `s17` selección, `t18` carpeta
no disponible y `t23` descarga pendiente. Sufijos 0 Large ES claro vertical,
1 XXX Large EN claro horizontal y 2 AX 5 ES oscuro vertical. `t23-3` y `t23-4`
añaden contraste aumentado a Large ES claro y oscuro. En `r18-2` la acción para
corregir la carpeta quedaba fuera de pantalla. En `t18-2` ya aparece bajo el error.
Se repitieron las ocho muestras de error tras el POST.
En `t23-2` se ven aviso, las dos acciones y la referencia completa. En AX 5 hace
falta desplazamiento vertical para la guía o Cancelar. Validar en D con la barra
inferior, ventana estrecha y ayudas. Sin inferir navegación o locución de las previews.

Muestreo sRGB según P. En `t23-0`, aviso 20,36:1, texto de Reintentar 20,48:1
y trazo izquierdo del botón 18,06:1. En `t23-3` y `t23-4` las tres muestras dan
21:1.
En `t23-2` el texto de Reintentar da 21:1. Sin extrapolar al resto de píxeles.

**E10.** 24 de diciembre de 2026. [Propuesta](../../progress/20-7-reconstruccion-automatica-propuesta.md)
y [ensayo con ticket y factura](../../progress/20-6-ensayo-recuperacion.md).
El encabezado de la consulta identifica una copia anterior si ya se consultó en
la misma ventana otra con fecha posterior. Le sigue el aviso sobre el inventario.
El encabezado recibe la solicitud de foco del paso de consulta. La comparación
solo utiliza fechas de consultas externas correctas. Swift Testing cubre cambio
de vía, fecha igual, vuelta a la versión posterior y un modelo nuevo sin historial.

La automatización separa fallo de reconstrucción, descarga y error general.
Se conserva el comprobante válido anterior tras el fallo y se muestran primero
las acciones de reintento y parada. En estado activo se presenta primero el
estado de subida, luego las acciones y a continuación las fechas. La explicación
distingue la comprobación en este iPad de la lectura en otro. Los avisos de
descarga piden detenerse y conservar las versiones ante un conflicto. En la
selección de archivos fallida se antepone la acción de selección a la guía.
El nombre accesible de los botones procede del texto localizado. Se mantienen los
controles nativos, el mínimo de 44 pt con relleno y los encabezados de nivel dos.
Pendientes el orden de locución y los objetivos efectivos con las ayudas de D.

**P10.** iPad mini A17 Pro simulado, 27.2. Xcode MCP. Carpeta local
`FranAlonso-20.7-reconstruccion`. Sufijos 0 Large ES claro vertical, 1 XXX Large EN
claro horizontal y 2 AX 5 ES oscuro vertical. Los sufijos 3 y 4 añaden contraste
aumentado en Large ES claro y oscuro. Se conservan 39 capturas vigentes.

- `u25` fallo de reconstrucción, `u26` versión anterior y `v13` estado activo en
  las cinco variantes. En `u13-2` las fechas dejaban fuera de pantalla Comprobar
  y Detener. En `v13-2` se ven ambas acciones y la hora de comprobación. En las
  variantes de subida `v19-2`, `v20-2` y `v21-2` también se ven ambas acciones.
- `v22` descarga que interrumpe el ciclo, `v24` comprobación en curso, `w27`
  fallo de descarga al elegir archivo, `w7`, `w8` y `w16` selección de copia y
  llave, en las tres variantes de texto. En `v27-2` la acción seguía a toda la
  explicación. En `w27-2` aparece justo tras el aviso.
- Consulta ordinaria `w10-0`, `w10-1` y `u10-2`. En AX 5 el encabezado, aviso,
  fecha y referencia de la versión anterior se leen completos. Para las métricas,
  el final de las instrucciones o Cancelar puede hacer falta desplazamiento vertical.
  Comprobar con la barra inferior y multitarea en D.

Muestreo sRGB según P. En `u25-0`, texto del error 20,86:1, Reintentar 20,13:1
y trazo izquierdo del botón 18,06:1. En `u26-0`, título de consulta anterior 20:1.
En `u25-2` y `u26-2` el error y el título dan 21:1. En contraste aumentado las
muestras de ambos estados alcanzan 21:1. En `v13-0` el texto de Comprobar da 19,66:1 y el trazo
izquierdo 18,06:1. En `v13-3` y `v13-4` ambas muestras alcanzan 21:1.
Medidas puntuales, sin extrapolar a toda la interfaz. Las capturas no demuestran
desplazamiento, activación, recepción del foco ni escucha de los avisos.

**E11.** 24 de diciembre de 2026. [Espera y conflictos](../../progress/20-7-espera-propuesta.md)
y [ensayo Air → mini](../../progress/20-6-ensayo-recuperacion.md). En Swift Testing se
distingue una espera acotada de una pausa. El identificador de espera solo cambia al
iniciarse otra. Se difiere el anuncio de prioridad baja durante trabajo manual, se
consume una sola vez y se descarta al terminar. Entrar en espera o volver al estado
activo desde ella no ordena un cambio de foco. La pausa mantiene el aviso del
mostrador. En la consulta, el fallo sigue siendo destino del foco y la acción para
volver a elegir precede a la guía. Se mantiene la altura mínima de 44 pt con relleno.
Ante conflicto no se ofrece repetir la lectura en la carpeta sin volver a elegirla.

**P11.** Xcode MCP, iPad mini A17 Pro 27.2 simulado, carpeta local
`FranAlonso-20.7-espera`. 19 muestras vigentes, sufijos según P10. Espera 28,
conflicto automático 29, conflicto al buscar en carpeta 30 o abrir archivo 31 y
llave en carpeta solapada 32. Los cinco estados en Large ES claro vertical y
XXX Large EN claro horizontal (`w`, sufijos 0 y 1). En AX 5 ES oscuro vertical,
`v28-2`, `v29-2`, `w30-2`, `v31-2` y `w32-2`. Se ven el aviso y la acción
principal completos. En `v30-2` se pedía otra carpeta aun pudiendo volver a la
misma tras resolver el conflicto. En `w30-2` se permite elegir carpeta y buscar.
La referencia, la guía o Cancelar requieren desplazamiento en algunas muestras.
Pendiente comprobar ese recorrido, la escucha y el retorno del foco en D.

Muestreo sRGB según P. En `w28-0`, aviso 20,36:1, texto de Detener 20,12:1 y
trazo izquierdo 18,06:1. En `w29-0`, aviso 20,73:1, texto de Reintentar 20,01:1
y trazo 18,06:1. En ambos estados con contraste aumentado (sufijos 3 y 4 en
Large claro y oscuro), las tres muestras dan 21:1. En AX 5 los avisos de 28,
29 y 32 y el rótulo de la acción de 30 dan 21:1. No acredita mínimos globales.

**E12.** 24 de diciembre de 2026. [Cotejo](../../progress/20-7-cotejo-propuesta.md)
y [un cobro en dos puntos](../../progress/20-6-ensayo-recuperacion.md).
Un componente común distingue por título la copia temporal, la última automática
verificada y la externa. Encabezado de nivel dos para pagos y de nivel tres para
solicitudes. Cada fila combina rótulo y cifra como un elemento. El aviso previo
pide no repetir cobro ni emisión. Se aclara la coexistencia de PDF y falta de acuse.
Sin pagos ni documentos, una frase evita recorrer nueve filas de ceros.
En el panel local las acciones preceden al detalle. En origen se conserva la referencia
antes del desglose, en destino la advertencia de versión anterior. Sin temporizador,
nuevo control, cambio de foco ni anuncio adicional para cada cifra.

**P12.** Xcode MCP, iPad mini A17 Pro 27.2 simulado, carpeta local
`FranAlonso-20.7-cotejo`, 20 muestras vigentes. Sufijos 0 Large ES claro vertical,
1 XXX Large EN claro horizontal y 2 AX 5 ES oscuro vertical. Los sufijos 3 y 4
son Large ES con contraste aumentado en claro y oscuro.

- `c0` en las cinco variantes con dos pagos, dos PDF y una subida sin acuse.
  `c1` en los tres tamaños sin pagos. En AX 5 se ven completos el aviso inicial
  y las cuatro filas de pagos. La sección de solicitudes continúa al desplazar.
  El mensaje de copia sin pagos se ve completo también en AX 5.
- `d1` punto creado, `d13` automática activa y `d10` consulta externa en los tres
  tamaños. En AX 5 se ven Comprobar y Detener en la automática, y en el receptor
  se ven fecha y referencia antes del detalle. Se necesita desplazamiento para
  las acciones del punto temporal y para el resumen completo con texto grande.
  También se revisaron `d2-0` consulta temporal, `d14-0` pausa con comprobante y
  `d26-0` versión anterior. Se conserva el aviso previo al desglose.

Muestreo sRGB según P. En `c0-0` el rótulo de venta sin solicitud da 20,36:1 y la
cifra de PDF sin acuse 19,15:1. En `c0-3` y `c0-4` ambas muestras dan 21:1.
En `c0-2` la etiqueta y cifra de venta sin solicitud y en `c1-2` el texto de
ausencia de pagos dan 21:1. No acredita mínimos globales. Pendientes en D
lectura con rotor, orden, desplazamiento hasta el final, barra inferior, teclado
y comprobación de que un nuevo ciclo no interrumpe la lectura.

**E13.** 24 de diciembre de 2026. [Relectura](../../progress/20-7-relectura-propuesta.md)
y [traslado entre simuladores](../../progress/20-6-ensayo-recuperacion.md).
El aviso identifica el archivo de la primera selección que ha cambiado o falta.
El de descarga o conflicto también distingue la copia de la llave. La referencia
caducada y el reintento de la carpeta dejan de estar disponibles. Se pide foco
en el error antes de la acción nativa de selección. Si cambia a la vez el paso,
el encabezado no solicita el foco. La pausa de la comprobación automática indica
conservar los archivos y revisar la llave. Se mantienen Reintentar, Detener
y el último comprobante. No se añade anuncio periódico ni plazo para elegir.

**P13.** Xcode MCP en iPad mini A17 Pro 27.2 simulado, carpeta local
`FranAlonso-20.7-relectura`. Sufijos 0 Large ES claro vertical, 1 XXX Large EN
claro horizontal y 2 AX 5 ES oscuro vertical. Los sufijos 3 y 4 son Large ES
con contraste aumentado en claro y oscuro.

- Cinco variantes de `r33` copia cambiada, `r34` llave cambiada y `r35` pausa
  automática. En AX 5 se ven el aviso y la selección del archivo o, en la pausa,
  las dos acciones. Desplazar para leer la ayuda completa, acceder a Cancelar
  y consultar el último comprobante según el caso.
- Los tres tamaños de `r27` descarga de copia, `r31` conflicto de copia, `r36`
  conflicto de llave y `r37` descarga de llave. Se identifica el archivo en el
  propio aviso y se ve la acción correspondiente incluso en AX 5.

27 muestras. Muestreo sRGB según P. En `r33-0` y `r34-0` el aviso da 20,48:1
y el texto del botón 20,24:1 y 20,13:1 respectivamente. En `r35-0` el aviso
da 21:1 y Reintentar 20,13:1. Las muestras de estos textos con contraste
aumentado y del aviso en `r34-2` dan 21:1. Sin garantía de mínimos globales.
Verificar en D foco al retroceder un paso, anuncio sin duplicación, lectura
y desplazamiento con barra inferior, teclado y retorno desde Archivos.

**E14.** 24 de diciembre de 2026. [Llave y archivo individual](../../progress/20-7-llave-externa-propuesta.md)
y [traslado de una copia renombrada](../../progress/20-6-ensayo-recuperacion.md).
Cada aviso de subida identifica su archivo y el estado sin usar solo color.
La app solicita un anuncio conjunto de baja prioridad si cambia uno de los
estados durante la comprobación periódica. Durante el trabajo manual se difiere
hasta recuperar el panel, sin acumular cambios intermedios. El cambio entre
carpeta y archivo usa botones nativos, un título de segundo paso y la misma
referencia provisional. Cambiar descarta el reintento de la carpeta previa.
Se mantiene el aviso antes de la acción al fallar, sin introducir temporizadores
para elegir ni revelar el nombre de archivo que proporciona Archivos.

**P14.** Xcode MCP en iPad mini A17 Pro 27.2 simulado, carpeta local
`FranAlonso-20.7-llave-externa`. Sufijos 0 Large ES claro vertical, 1 XXX Large EN
claro horizontal y 2 AX 5 ES oscuro vertical. Los sufijos 3 y 4 son Large ES
con contraste aumentado en claro y oscuro.

- Archivo individual `k38`, fallo `k39`, descarga `k40` y conflicto `k41`.
  En AX 5 se ven el aviso cuando procede, Elegir archivo de copia y Buscar por
  carpeta. En la descarga hay que desplazar para completar la referencia.
- Carpeta `k17`, fallo `k18`, descarga `k23` y conflicto `k30`. Se ven las
  dos vías incluso en AX 5. En `k23-2` también se ve Reintentar en esta carpeta.
  Comprobar desplazamiento para consultar la referencia, la ayuda y Cancelar
  con la barra inferior, también en horizontal en `k23-1`.
- Estados de copia y llave independientes. Sin señal en `k13`. Pendiente con llave
  declarada en 19, problemas en 20, copia declarada con llave pendiente en 21 y
  ambas declaradas en 42. En los cuatro últimos, la primera versión en AX 5
  dejaba parte de Detener bajo la barra. Se abreviaron los avisos conservando
  la identificación de cada archivo, el aviso de llave sin cifrar al detectar
  su subida y la necesidad de comprobar la versión.
- 45 muestras vigentes. En 19, 20, 21 y 42 usar el prefijo `v` para Large ES,
  `k` para XXX Large EN y `z` para AX 5 ES. El resto usa `k`. Se incluye contraste
  aumentado en 38, 21 y 42. Las variantes anteriores al ajuste del texto se
  conservan solo como antecedente. En AX 5 se ven ambos mensajes y las dos
  acciones completas. Desplazar para consultar el comprobante.

Muestreo sRGB según P. En `k38-0` el texto de Elegir archivo de copia da 20,73:1
y Buscar por carpeta 21:1 con trazo izquierdo de 18,06:1. En `k38-3` y `k38-4`
estas muestras dan 21:1. El aviso de `k39-0` da 20,36:1. En `v21-0` y `v42-0`
la señal de copia da 20,13:1 y la de llave 21:1. En las variantes 3 y 4 de
ambas, las dos muestras dan 21:1. Sin garantía de mínimos globales. Pendientes
en D foco tras el cambio de modalidad, avisos con la ventana activa, selector
nativo, orden de lectura, áreas táctiles y desplazamiento hasta el final.

**E15.** 24 de diciembre de 2026. [Comprobante independiente](../../progress/20-7-comprobante-propuesta.md)
y [ensayo entre dos simuladores](../../progress/20-6-ensayo-recuperacion.md).
El guardado se ofrece para la pareja automática verificada con la sesión activa.
Se conserva la fecha y referencia del punto elegido. La consulta tiene tres pasos
numerados. En caso de fallo se solicita foco en el aviso antes de la acción.
Si falla el cotejo, se permite corregir la llave o la copia. Si se pierde o se
sustituye el comprobante o la llave al reunir los archivos, se vuelve al inicio,
también al reintentar tras una descarga. La vista pide devolver el foco al control
de partida o al estado automático si ya no está disponible el botón de guardar.
El aviso de fecha anterior se conserva incluso si coincide el comprobante.

**P15.** Xcode MCP. iPad mini A17 Pro 27.2 simulado, carpeta local
`FranAlonso-20.7-comprobante`. 44 muestras vigentes. Sufijos 0 Large ES claro
vertical, 1 XXX Large EN claro horizontal y 2 AX 5 ES oscuro vertical. Los
sufijos 3 y 4 son Large ES con contraste aumentado en claro y oscuro.

- Guardado `f43`, carpeta no válida `f51`, cambio durante el selector `f52` y éxito
  `f49`. Las muestras iniciales `p43` y `p49` son antecedentes. En AX 5 la primera
  versión dejaba la acción de carpeta tras una explicación larga. Ahora se ve
  completa después de la fecha, la referencia y el requisito de separación.
  Si se repite carpeta se ve la corrección antes de la fecha y si cambió el
  punto se ve Cancelar. Desplazar para completar el consejo y volver tras guardar.
- Entrada `p0` y estado activo `p42`. En AX 5 se ven Restaurar con comprobante,
  ambos avisos de subida, Comprobar y Detener en sus respectivos paneles.
  Desplazar para completar Restaurar desde archivos y para guardar el comprobante
  después de la fecha y referencia del ciclo. En horizontal también hay que desplazar.
- Selección `p44` y reinicio `p48`. Se ven Elegir comprobante y el aviso de cambio
  en AX 5. Llave equivocada `p45`, carpeta `p46` y archivo `p50`. El error y la
  acción se ven en AX 5. Ambas modalidades de búsqueda quedan a la vista en el
  paso tres. Desplazar para leer la ayuda completa, la referencia del paso dos y cancelar.
- Coincidencia `p47`. En AX 5 se ven el alcance de la consulta, la coincidencia,
  la advertencia y la fecha. Desplazar para consultar la referencia, las cifras
  y la acción de volver. Contraste aumentado en 43, 44, 45 y 47.

Muestreo sRGB según P. La acción de carpeta en `f43-0` da 21:1. En `p44-0` la etiqueta Elegir comprobante da 20,73:1.
El error de llave en `p45-0` da 20,13:1 y la coincidencia en `p47-0`, 20,36:1.
Las mismas muestras en 3 y 4 dan 21:1. No acredita mínimos globales.
Verificar en D foco de regreso, selector de Archivos, áreas táctiles,
desplazamiento, lectura de referencia y anuncio si el punto cambia durante la elección.

**E16.** 24 de diciembre de 2026. [Comprobantes automáticos](../../progress/20-7-comprobantes-automaticos-propuesta.md)
y [traslado de dos versiones](../../progress/20-6-ensayo-recuperacion.md).
El panel explica que se requiere una tercera carpeta antes de abrir Archivos.
Distingue verificación local de acceso en destino. Solicita foco y desplazamiento
al resultado después de configurar, sin repetirlos al releer ni al generar otra
versión. Al desactivar solo los comprobantes pide volver al botón de activación
y anuncia que las copias continúan. Un problema en la carpeta cambia el título
y ofrece corregirla o desactivar el complemento. En el mostrador, el botón de
revisión y el anuncio distinguen qué se ha pausado. La pausa de copias tiene
prioridad. El aviso se difiere durante la consulta manual y se identifica por
episodio para evitar repetirlo en cada ciclo.

**P16.** Xcode MCP. iPad mini A17 Pro 27.2 simulado, carpeta local
`FranAlonso-20.7-comprobantes-auto`. 30 muestras. Sufijos 0 Large ES claro
vertical, 1 XXX Large EN claro horizontal y 2 AX 5 ES oscuro vertical. Los
sufijos 3 y 4 son Large ES con contraste aumentado en claro y oscuro.

- `r42` muestra la opción voluntaria y `f53` la confirmación al repetir los tres
  tamaños tras ajustar el foco. En 53 se conservan las muestras de contraste
  `r53-3` y `r53-4`. Las muestras iniciales `r53-0`, `r53-1` y `r53-2` quedan
  como antecedentes. En AX 5 se ven los mismos controles. Al abrir el panel
  en AX 5 o en horizontal hay que desplazar para llegar a los comprobantes
  bajo la referencia. Los avisos de copia y llave y las acciones Comprobar y
  Detener quedan visibles. `r43` conserva la elección de carpeta al guardar
  manualmente, con la ayuda actualizada para ambas modalidades.
- En `r54` las carpetas se solapan, en `r55` hay conflicto y en `r56` falta
  verificación. En AX 5 quedan completos la causa, la acción para volver a
  elegir y Desactivar solo los comprobantes. Desplazar para revisar la subida
  y los controles principales en estos tres estados.
- `s3` y `s4` muestran respectivamente la pausa de copias y de comprobantes.
  La barra de revisión del mostrador queda completa en los tres tamaños.
  En algunas muestras el inventario todavía está cargando. Solo se evalúa
  aquí el aviso persistente, sin inferir resultados para los productos.

Muestreo sRGB según P. La confirmación en `f53-0` y la acción del mostrador
en `s4-0` dan 21:1. En `r55-0`, la explicación da 20,98:1 y la etiqueta
para elegir carpeta 20,13:1. Las mismas muestras con sufijos 3 y 4 dan
21:1. No acredita mínimos globales. Pendiente en D comprobar el selector,
el foco efectivo de alta y baja, anuncios, teclado, área táctil y recorrido
con desplazamiento. Las capturas estáticas no demuestran la transición de foco.

**E17.** 24 de diciembre de 2026. [Búsqueda de llave por carpeta](../../progress/20-7-carpeta-llaves-propuesta.md)
y [traslado con sustitución de carpeta](../../progress/20-6-ensayo-recuperacion.md).
Tras elegir un comprobante, el segundo paso ofrece usar archivo o carpeta.
Conserva el comprobante al alternar y solicita foco en el encabezado del paso.
El error se presenta antes de las acciones. La corrección indica cuándo esperar,
elegir otro archivo o conservar las versiones y pedir ayuda. Si se sustituye la
carpeta durante la consulta, se vuelve al comprobante. No se exige recordar un
código. Tras verificar el comprobante automático, el aviso de baja prioridad
incluye su estado de subida junto al de la copia y la llave. La prueba de
cambio de señal cubre aplazamiento durante la consulta y ausencia de avisos
repetidos. El cambio de señal por sí solo no solicita un nuevo foco.

**P17.** Xcode MCP. iPad mini A17 Pro 27.2 simulado, carpeta local
`FranAlonso-20.7-carpeta-llaves`. 43 muestras estáticas de la pantalla
con el código final. Sufijos 0 Large ES claro vertical, 1 XXX Large EN claro
horizontal, 2 AX 5 ES oscuro vertical, 3 y 4 Large ES con contraste aumentado
en claro y oscuro.

- `k65` y `k45` muestran archivo de llave y error de correspondencia.
  `k60` a `k64` muestran carpeta, llave ausente, llave distinta, descarga
  y conflicto. En AX 5 se leen el paso, la causa si procede, el botón de
  selección y la alternativa completa. Desplazar para terminar de leer
  los consejos tras el error y acceder a Cancelar. Volver al mostrador
  permanece en la barra inferior.
- `k53`, `k57`, `k58` y `k59` distinguen subida sin confirmar, pendiente,
  declarada y con problema. Al abrir el panel en horizontal o AX 5 se ve
  primero el estado de copia y llave. El del comprobante queda más abajo.
- Sonda temporal de alta con fechas fijas, sin E/S y con la pantalla y
  las acciones reales del modelo. Las ocho capturas estáticas `p66`–`p69`
  solo alcanzaron el estado de comprobación. Se repitieron en modo interactivo
  con dos segundos de espera. `i66`–`i69`, sufijos 1 y 2, muestran los cuatro
  resultados completos al principio de la vista, seguidos de Desactivar solo
  los comprobantes. Se retiró la sonda y se cotejó la huella de la pantalla
  (`31fac797…31114c6`). El desplazamiento visible no acredita el foco hablado.

Muestreo sRGB según P. La etiqueta de Elegir carpeta en `k60-0` da 20,36:1
y el aviso de conflicto en `k64-0`, 20,48:1. En ambos con sufijos 3 y 4 y en
los avisos de `k57`–`k59` con sufijos 0, 3 y 4 se midió 21:1. Son muestras,
sin inferir mínimos globales. Pendiente en D comprobar si se solapan foco
y anuncio al activar, el orden al alternar archivo y carpeta, el retorno
desde Archivos, la corrección de errores, el recorrido con teclado y las
áreas de 44 × 44 pt. Conservar los resultados anteriores hasta ensayo físico.

**E18.** 24 de diciembre de 2026. [Reanudar copias](../../progress/20-7-reanudar-propuesta.md)
y [tres procesos de ensayo](../../progress/20-6-ensayo-recuperacion.md).
El paso inicial explica que se necesitan el comprobante y las dos carpetas.
La consulta distingue el cotejo del archivo y el del mostrador. No ofrece
reanudar con datos distintos, una versión anterior a otra consultada, un
ciclo en curso o un permiso solo de archivo. Antes de reanudar se explican el
uso futuro de las carpetas, la llave de ensayo sin cifrar y la configuración
independiente de comprobantes. Se conserva el foco del ciclo automático como
único destino solicitado al salir de la consulta para reanudar. Al fallar
se indica que no se creó otra copia y se puede reintentar o detener.

**P18.** Xcode MCP. iPad mini A17 Pro 27.2 simulado, carpeta local
`FranAlonso-20.7-reanudar`. 30 muestras vigentes. Sufijos 0 Large ES claro
vertical, 1 XXX Large EN claro horizontal, 2 AX 5 ES oscuro vertical, 3 y 4
Large ES con contraste aumentado en claro y oscuro.

- `w44` y `w48` muestran el primer paso y su error. Se ve Elegir comprobante
  en AX 5. Hay que desplazar para completar la ayuda y llegar a Cancelar.
  `w24` y `w13` conservan la acción de parada durante la comprobación y
  tras la activación. Se reutilizan estas doce muestras sin cambios de estado
  ni contenido en los ajustes siguientes.
- En la primera pasada, el aviso de divergencia empezaba debajo de la referencia
  y la preview de fallo incluía una pareja anterior que no corresponde al primer
  intento. Se adelantó el aviso y se corrigió la muestra. `v47`, `v66`, `v67`
  y `v68` sustituyen sus 18 capturas `w` iniciales. La consulta simple conserva
  su aviso. En AX 5 se ven completos el mensaje de diferencia y, en la pausa,
  el motivo y los dos botones de reintento y parada. En la consulta coincidente
  hay que desplazar para terminar de leer el consejo y llegar a Reanudar.
- Una muestra interactiva adicional `scroll66-2` posiciona la vista en el
  consejo mediante una sonda temporal de desplazamiento. Se ven enteros el
  texto y las dos líneas del botón Reanudar en AX 5. Retirada la sonda se
  comprobó la huella de la pantalla (`37384542…e6b17ac`). Esta captura no
  demuestra el gesto físico ni el recorrido con ayudas.

Muestreo sRGB según P. La etiqueta de Reanudar en `v66-0` da 20,24:1.
El mensaje de diferencia en `v67-0` y el de fallo en `v68-0` dan 20,36:1.
Las mismas muestras en 3 y 4 dan 21:1. No acredita mínimos globales.
Pendiente en D comprobar que el foco llega a la comprobación y su resultado
sin volver al selector, las pausas y anuncios con ayudas, el recorrido de
lectura hasta los pagos, el desplazamiento, el teclado y el área táctil.

**E18 y P18 · Revisión incremental.** Si una versión posterior cancela una
reanudación aún pendiente, la consulta explica antes de la fecha que las
copias quedan desactivadas. No se interrumpe un ciclo confirmado. En las
cinco capturas adicionales `z69` se lee el aviso entero, incluso en AX 5.
El muestreo del aviso da 20,48:1 en 0 y 21:1 en 3 y 4. En `z66-2` y `z67-2`
se repitieron los casos de coincidencia y diferencia sin cambio de orden.
En D comprobar además la lectura del aviso al abrir la versión posterior y
que ningún anuncio de espera anterior la interrumpe (1.3.2, 2.4.3 y 4.1.3).

**E19.** 24 de diciembre de 2026. [Inventario recuperado](../../progress/20-7-inventario-recuperado-propuesta.md)
y [tres aperturas](../../progress/20-6-ensayo-recuperacion.md). El acceso es
explícito tras el cotejo y explica las escrituras y la llave sin cifrar.
El inventario tiene título propio, encabezado de estado y acción por nombre.
Confirma la unidad con saldo actual y posterior. Si no queda producto o hay
nombres ambiguos, explica el impedimento. Distingue ajuste rechazado,
aceptación en memoria, pausa y copia verificada. Sin otro descuento antes de
verificar. Se solicita el foco del estado al cambiar de contexto, sin competir
con la configuración de copias. Salida fija, sin necesidad de arrastre y con
diálogo de descarte. Botones con mínimo vertical de 44 pt más relleno.

**P19.** Xcode MCP, iPad mini A17 Pro 27.2 simulado, carpeta local
`FranAlonso-20.7-inventario-recuperado`. Sufijos 0 Large ES claro vertical,
1 XXX Large EN claro horizontal, 2 AX 5 ES oscuro vertical, 3 y 4 Large ES
con contraste aumentado en claro y oscuro. 35 capturas finales.

- `q70` acceso y `q71` inventario. Al principio se abría desplazado a las
  copias, ocultando las existencias. Tras corregir el destino inicial se ve
  el producto primero. En AX 5 hay que desplazar para llegar a la entrada o
  terminar de leer el botón largo y ver los controles de copia.
- `q72` muestra producto, ambos saldos y acciones completas incluso en AX 5.
  `q73` muestra el ajuste verificado. `q74` alerta del ajuste en memoria y
  distingue reintentar de repetir un descuento. Se corrigió el consejo de
  elegir otras carpetas, indisponible durante la práctica. En AX 5 se requiere
  desplazamiento para alcanzar Reintentar. `q75` espera de descarga, `q76`
  ajuste rechazado, `q77` comprobación inicial y `q78` acceso denegado.
- Muestreo RGB de píxeles de texto y fondo en capturas, sin garantía de
  mínimos globales. En el botón de q71, región 135,373 de 690 × 31 px,
  20,98:1 en claro y 21:1 con contraste aumentado en ambas apariencias.
  Título de q72 en 135,134 de 690 × 36 px, 19,90:1 en claro y 21:1 con
  contraste aumentado. Acción de q72-2 en 138,949 de 690 × 86 px, 21:1.
- Pendientes en D el diálogo del sistema, el desplazamiento completo, saldos
  vacíos o ambiguos, áreas efectivas, ayudas, foco, avisos y dispositivos físicos.
  Un tiempo de arranque agotado se resolvió repitiendo el render. Se separó el
  contenido del panel para resolver un error de inferencia del compilador de previews.

**E20.** 24 de diciembre de 2026. [Rescate de una salida](../../progress/20-7-rescate-propuesta.md)
y [tres aperturas](../../progress/20-6-ensayo-recuperacion.md). Si falla la
copia de un ajuste, la pausa permite reintentar o cambiar los destinos sin
descontar otra unidad. Hay tres pasos numerados con botones específicos.
Se puede volver sin cambiar las carpetas. La confirmación indica el saldo,
la llave sin cifrar y el alcance del cambio. Se solicita foco para el título
del paso, cada fallo de selección y el retorno al cancelar. El resultado
distingue la verificación de la pareja del estado del comprobante y la subida.
El selector usa controles nativos. Las acciones de texto mantienen al menos
44 pt de altura más relleno.

**P20.** Xcode MCP, iPad mini A17 Pro y A20 Pro simulados, iPadOS 27.2. Carpeta local
`FranAlonso-20.7-rescate`. 36 capturas vigentes, sufijos 0 Large ES claro
vertical, 1 XXX Large EN claro horizontal, 2 AX 5 ES oscuro vertical, 3 y 4
Large ES con contraste aumentado en claro y oscuro.

- `r79`–`r81` permiten leer los tres avisos y pulsar la opción de elegir
  o volver en la altura mostrada con AX 5. `r82` muestra el ajuste y la
  confirmación. En AX 5 hay que desplazar para ver el saldo y las acciones.
- Tras el POST, `t85` sustituye a `r85` y se añade `t87` en mini A20 Pro.
  Se retira la instrucción redundante de guardar el comprobante si ya está
  verificado, tanto al abrir como tras ajustar. Se conserva el aviso del
  inventario separado. `t85` y `r86` distinguen la copia con comprobante y la que necesita
  revisarlo. En AX 5 se ven el aviso y el saldo. Para acceder a la carpeta
  y consultar la subida hay que seguir desplazando.
- En la primera pasada, los controles de pausa y de nueva selección quedaban
  debajo de la ayuda. Se adelantaron las opciones. Tras dos fallos por
  tiempo de espera en el A17 Pro, las 13 capturas `s74`, `s83` y `s84` del
  A20 Pro sustituyen las `r` del mismo índice. Las 17 muestras `r` vigentes son
  del A17 Pro. En AX 5 se ven completos Reintentar y Guardar ajuste en otras
  carpetas. Con error de solapamiento o permisos se ven la acción de elegir
  y la de volver. Hay que desplazar para terminar de leer la ayuda.
- Muestreo RGB de texto y fondo en `r82`, región 135,400 de 690 × 40 px.
  En claro 20,24:1 y en contraste aumentado claro y oscuro 21:1. En
  `r80-2` región 139,840 de 690 × 171 px, 21:1. No acredita mínimos globales.
- D mantiene pendientes el selector real, la espera breve, el desplazamiento
  completo, la escucha del segundo error, el retorno de foco, los objetivos
  táctiles y las ayudas en dispositivo físico.

**E21.** 25 de diciembre de 2026. [Entrada en el inventario de práctica](../../progress/20-7-entrada-recuperada-propuesta.md).
La acción incluye el nombre del artículo. El campo tiene un rótulo persistente,
nombre accesible equivalente y error textual antes de las unidades. Revisar o
pulsar Retorno presenta el producto, saldo anterior, unidades recibidas y saldo
nuevo. Permite corregir sin reescribir y cancelar antes de sumar. Reintentar una
copia no vuelve a mover existencias. Las acciones conservan la altura mínima de
44 pt. El campo usa contorno explícito y admite enfocar toda su superficie.

**P21.** Xcode MCP en iPad mini A20 Pro simulado, iPadOS 27.2.
Carpeta local `FranAlonso-20.7-entrada`. 26 capturas finales. Sufijos 0 Large ES claro vertical,
1 XXX Large EN claro horizontal, 2 AX 5 ES oscuro vertical, 3 y 4 Large ES
con contraste aumentado en claro y oscuro.

- `f88` sustituye al primer campo de contorno tenue. El error, el valor
  incorrecto, revisar y volver quedan visibles en AX 5. En `f89` se leen 2
  disponibles, 3 recibidas y 5 resultantes, con las tres acciones completas.
- `f87` permite leer el nombre del producto y la acción de recibir. En AX 5
  hay que desplazar para ver el final de la acción de descontar. En `f74`
  se ven el aviso, el reintento y el rescate sin atribuir otra salida.
- `f72` conserva la confirmación de salida. `f76` indica que no se registró
  el movimiento. `f82` aclara el rescate sin repetir la operación. En AX 5
  hay que desplazar para acceder a las acciones de estos dos últimos estados.
- Tras la revisión, `f90` muestra el rechazo de una entrada. Se conservan
  producto, saldo de partida y cantidad escrita. En los tres tamaños se ven
  el error, el valor 3 y las dos acciones. No se ofrece confirmar sin revisar
  de nuevo. El rechazo de una salida conserva el diseño de `f76`. En ninguno
  se presenta el resultado de otro movimiento bajo el aviso de rechazo.
- Medición puntual en PNG de 979 × 1500 px. Contorno superior del campo frente
  al fondo en x 220 y x 80 respectivamente. En y 364, `f88-0` da 8,57:1,
  `f88-3` 12,08:1 y `f88-4` 12,68:1. En y 880, `f88-2` da 15,02:1.
  No acredita contraste global ni el área táctil en un iPad.
- En D, revisar con teclado y ayudas el foco en errores repetidos, giro,
  vuelta tras corregir, cancelación, cantidades largas y pausa mientras se
  escribe. Comprobar la lectura de saldos negativos, de la suma y del aviso
  de guardado, y la selección con Control por voz. Sin Inspector ni ayudas
  ejecutadas. Sin cambios en la deuda previa.

**E22.** 25 de diciembre de 2026. [Recuperación por referencia](../../progress/20-7-referencia-propuesta.md)
en la demo. Se puede seguir eligiendo un archivo. El campo nativo admite
escritura y pegado, sin leer el portapapeles desde la app. Rótulo visible y
nombre accesible coincidentes, deletreo solicitado, altura mínima de 44 pt
y contorno semántico. Retorno valida y no concede acceso a las carpetas.
Cada error de transferencia recibe un identificador de foco y desplazamiento,
incluso si se repite sin editar. Prueba de cambio de identificador, no de
locución. Pasos numerados y referencia agrupada con su rótulo. El resumen
advierte del riesgo de una versión anterior, del uso de tres carpetas al
confirmar y de la llave de ensayo sin cifrar.

**P22.** Xcode MCP en iPad mini A20 Pro simulado, iPadOS 27.2.
Carpeta local de evidencias `FranAlonso-20.7-referencia`. En cada serie,
`-0` Large ES vertical claro, `-1` XXX Large EN horizontal claro y `-2` AX 5
ES vertical oscuro. Contraste aumentado en `f91-3` y `f91-4`, Large ES en
vertical claro y oscuro.

- `f91` y `f92`. Rótulo, campo y valor visibles. El error explica el formato
  y conserva los seis caracteres. En AX 5 se ven el error y el valor. Hay
  que desplazar para completar el aviso y continuar o cancelar.
- Muestra de contraste del contorno superior contra el fondo en PNG de
  979 × 1500 px. Comparación de x 220 y x 80 en y 227 para `f91-0` (17,90:1),
  `f91-3` y `f91-4` (21:1). En `f91-2`, y 501 (20,82:1). Medición puntual,
  sin conclusión sobre el contraste del resto de la pantalla.
- `before95` conserva la elección inicial con un primer paso ambiguo.
  Tras la revisión, `f95` muestra un encabezado común sin numeración, una
  acción por referencia y otra por archivo. La ayuda describe cada orden
  por separado. En AX 5 se ven ambas acciones y hace falta desplazar para
  leer la ayuda. `f48` cubre el regreso si el comprobante o la llave cambian.
  `f96` muestra
  la selección de llaves. `f93` distingue el fallo del comprobante y permite
  volver a elegir la carpeta. En AX 5 se ve la acción de la carpeta de
  comprobantes y se requiere desplazamiento para completar las instrucciones.
- `f94` avisa de datos locales distintos. En Large y XXX Large se ven la
  advertencia de versión, la llave sin cifrar y la acción para abrir aparte.
  En AX 5 la fecha empieza al final del primer encuadre. Pendiente comprobar
  el resto del recorrido mediante desplazamiento.
- En D, probar teclado y pegado, lectura carácter por carácter, errores
  repetidos, regreso del selector, giro, Control por voz y confirmación de
  las tres carpetas. Sin Inspector ni comprobación con ayudas físicas.

**E23.** 25 de diciembre de 2026. [Destinos nuevos](../../progress/20-7-nuevos-destinos-propuesta.md)
en la práctica abierta por referencia. Se ofrece antes del primer movimiento,
con los tres archivos verificados. Reutiliza el selector de tres pasos de E20.
Elegir no escribe. El botón de confirmación indica que se va a guardar otra
copia. Se repite la referencia de origen y se avisa de la llave sin cifrar.
El retorno solicita foco en la acción inicial. La pausa, la copia sin comprobante
y el éxito tienen títulos distintos. La referencia nueva usa el deletreo del
flujo existente. Se evita ocultar el botón de inicio durante una verificación
periódica. Las acciones conservan el mínimo de 44 pt definido en código.

**P23.** Xcode MCP, iPad mini A20 Pro simulado, iPadOS 27.2. Directorio local
`FranAlonso-20.7-destinos`. En cada serie, `-0` Large ES vertical claro,
`-1` XXX Large EN horizontal claro, `-2` AX 5 ES vertical oscuro. Contraste
aumentado en `f99-3` y `f99-4`, Large ES en vertical claro y oscuro.
Se repitieron renders tras fallos transitorios de `__designTimeSelection`.

- `f97` sitúa la opción antes de las existencias. En `f98` se ven elección y
  vuelta incluso en AX 5. `f99` advierte de los tres destinos y conserva visible
  la referencia de origen. En AX 5 hay que desplazar para confirmar o volver.
- En PNG de 979 × 1500 px, muestra del borde superior del botón de confirmación
  frente al fondo en x 220 y x 80 respectivamente. En y 402, `f99-0` da
  15,30:1, `f99-3` 19,68:1 y `f99-4` 19,09:1. En y 1323 de `f99-2`, 19,60:1.
  Medición puntual, sin acreditar el contraste global ni el área efectiva.
- `f101` muestra el éxito local, la referencia nueva y el aviso de comprobar
  la subida incluso en AX 5. No se afirma que la copia haya llegado a otro equipo.
- En `prev100` la pausa incluía un aviso genérico de dos carpetas. En `f100`
  se elimina ese aviso y se adelantan reintento y elección de otros tres
  destinos. Ambas acciones se ven completas en AX 5. Desplazar para leer
  el resto de la guía y comprobar la versión de origen.
- `prev102` dejaba la reparación del comprobante tras las existencias. En
  `f102` el conflicto y la acción para volver a elegir carpeta preceden
  al inventario. En AX 5 hay que desplazar para ver el segundo botón completo.
- Tras el POST, `review102` queda como evidencia anterior del título que
  afirmaba que faltaba el comprobante. `f102` confirma solo la pareja leída
  en el iPad y conserva el aviso concreto del conflicto. Si se desactivan
  los comprobantes, el título tampoco presupone que se borraran los archivos.
  `f51` (manual) y `f54` (automático) aclaran las carpetas que se deben
  evitar. En AX 5 se ven el aviso y la acción para elegir en ambos casos.
- En D, validar la secuencia con el selector real, la cancelación en cada
  paso, teclado, puntero, foco al confirmar, Control por voz y anuncios de
  éxito o fallo tras la espera. Pendientes Inspector, ayudas y prueba física.

**D.** [PLU-25](https://linear.app/plusprojects/issue/PLU-25), equipo iOS. Tras estabilizar la ruta
y antes del primer candidato de uso real, repetir en iPad con Inspector, VoiceOver, Control por voz,
Control por botón, teclado completo, puntero, multitarea y preferencias de pantalla. Probar estados
vacío, ocupado, sin autorización y fallo de creación, foco al cambiar de ventana y confirmación
antes de sustituir. Sin cierre integral. Repetir con el proveedor y la custodia definitivos.
Probar asimismo el selector nativo al guardar, cancelar, abrir y denegar permisos.

| ID | Aplicabilidad | Justificación | Resultado | Método y artefacto | Dispositivo/iOS/configuración/fecha | Hallazgo y disposición | Revisor |
|---|---|---|---|---|---|---|---|
| 1.1.1 | Aplicable | Botones de disco y cierre con texto localizado. Indicador redundante oculto. | Pendiente | E, T, P, R y E3–R7 | E, E3, E4 | Validar en D | Equipo iOS |
| 1.2.1 | N/A | Sin audio o vídeo grabado. | — | Inspección del alcance | E | Sin función asociada | Equipo iOS |
| 1.2.2 | N/A | Sin vídeo pregrabado. | — | Inspección del alcance | E | Sin función asociada | Equipo iOS |
| 1.2.3 | N/A | Sin vídeo con información visual. | — | Inspección del alcance | E | Sin función asociada | Equipo iOS |
| 1.2.4 | N/A | Sin emisiones en directo. | — | Inspección del alcance | E | Sin función asociada | Equipo iOS |
| 1.2.5 | N/A | Sin vídeo pregrabado. | — | Inspección del alcance | E | Sin función asociada | Equipo iOS |
| 1.3.1 | Aplicable | Encabezados y parejas etiqueta-valor agrupadas. Revisar árbol y rotor. E12 agrupa cada cifra y distingue solicitudes. E14 identifica en cada aviso si se refiere a la copia o a la llave. E15 identifica fecha y referencia al guardar. E16 identifica qué se ha pausado. E17 identifica el paso y el archivo de cada aviso. E18 distingue la consulta de la reanudación. E19 identifica saldo y producto. E20 tiene un encabezado por paso de rescate. E21. Saldo, entrada y resultado con su etiqueta. E22. Tres pasos con encabezados y referencia agrupada. E23. Confirmación con rótulo y referencia de origen. | Pendiente | E, T, P, R y E3–R7, E12 y P12, E14 y P14, E15 y P15, E16 y P16, E17 y P17, E18 y P18, E19 y P19, E20 y P20, E21 y P21, E22 y P22, E23 y P23 | E, E3, E4, E12, E14, E15, E16, E17, E18, E19, E20, E21, E22, E23 | Validar en D | Equipo iOS |
| 1.3.2 | Aplicable | Verificar orden de aviso, estado, hora, resumen, existencias y acciones. E10 antepone acciones a fechas y guía tras fallo. Acción tras conflicto en P11. Comprobar el orden del cotejo en E12. E13 coloca la selección tras el aviso. E14 presenta el estado de cada archivo antes de comprobar. E15 antepone el aviso a la corrección. E16 explica la carpeta antes de elegir. E17 prioriza la causa y las dos vías de corrección. E18 adelanta la diferencia respecto al mostrador. E19 sitúa la comprobación antes del ajuste. E20 separa copias, llaves y comprobantes antes del resumen. E21. Producto antes de unidades y revisión antes de sumar. | Pendiente | E, T, P, R y E3–R7, E10 y P10, E11 y P11, E12 y P12, E13 y P13, E14 y P14, E15 y P15, E16 y P16, E17 y P17, E18 y P18, E19 y P19, E20 y P20, E21 y P21 | E, E3, E4, E10, E11, E12, E13, E14, E15, E16, E17, E18, E19, E20, E21 | Validar en D | Equipo iOS |
| 1.3.3 | Aplicable | Instrucciones y confirmación sin depender de posición, forma o color. | Pendiente | E, T, P, R y E3–R7 | E, E3, E4 | Validar en D | Equipo iOS |
| 1.3.4 | Aplicable | Previews vertical y horizontal. Probar giro con confirmación y vista dividida. | Pendiente | E, T, P, R y E3–R7 | E, E3, E4 | Validar en D | Equipo iOS |
| 1.3.5 | N/A | La cantidad recibida no identifica datos personales de quien usa la app. | — | Inspección del alcance | E | Sin función asociada | Equipo iOS |
| 1.4.1 | Aplicable | Error, estado y sustitución expresados por texto. Probar sin color. | Pendiente | E, T, P, R y E3–R7 | E, E3, E4 | Validar en D | Equipo iOS |
| 1.4.2 | N/A | Sin reproducción automática de audio. | — | Inspección del alcance | E | Sin función asociada | Equipo iOS |
| 1.4.3 | Aplicable | Diálogo retirado tras contraste insuficiente. Muestras adicionales en P9. P10 añade reconstrucción y antigüedad. Muestras de espera y conflicto en P11. Muestras de etiquetas y valores en P12. Muestras del aviso de relectura en P13. Muestras en P14 de estado y cambio de modalidad. Muestras de avisos y acción en P15. Muestras de aviso y confirmación en P16. Muestras de aviso y botón en P17. Muestras de aviso y botón en P18. Muestras de acción y título en P19. Muestras de acción y título en P20. E22. Muestra del campo en P22. | Falla inicial, corrección parcial verificada | P2, R2, P3, P4 y R5, E9 y P9, E10 y P10, E11 y P11, E12 y P12, E13 y P13, E14 y P14, E15 y P15, E16 y P16, E17 y P17, E18 y P18, E19 y P19, E20 y P20, E22 y P22 | E, E3, E9, E10, E11, E12, E13, E14, E15, E16, E17, E18, E19, E20, E22 | Repetir en D con barra y cristal | Equipo iOS |
| 1.4.4 | Aplicable | Comprobar hora, nombres largos y cantidades en AX 5 al desplazar. P10 muestra acciones de comprobación en AX 5. P11 cubre cinco avisos. Comprobar las últimas filas de E12. Revisar el aviso y la acción de P13. Revisar ambos estados y acciones de P14. Comprobar el guardado y la consulta de P15. Comprobar el alta y la pausa en P16. Comprobar el aviso tras el alta en P17. Comprobar el aviso de diferencia en P18. P19 conserva ambas opciones de confirmación en AX 5. Comprobar el aviso de solapamiento en P20. E21. Comprobar también saldos largos con la letra máxima. E22. Comprobar el campo y valores pegados largos. E23. Comprobar el aviso de cambio a tamaño máximo. | Pendiente | E, T, P, R y E3–R7, E10 y P10, E11 y P11, E12 y P12, E13 y P13, E14 y P14, E15 y P15, E16 y P16, E17 y P17, E18 y P18, E19 y P19, E20 y P20, E21 y P21, E22 y P22, E23 y P23 | E, E3, E4, E10, E11, E12, E13, E14, E15, E16, E17, E18, E19, E20, E21, E22, E23 | Validar en D | Equipo iOS |
| 1.4.5 | N/A | Sin imágenes que sustituyan texto. | — | Inspección del alcance | E | Sin función asociada | Equipo iOS |
| 1.4.10 | Aplicable | Verificar desplazamiento vertical completo en ancho compacto y multitarea. P9 muestra el reintento antes de la guía. P10 conserva desplazamiento para las fechas. Revisar el final de la guía en P11. Desplazar el desglose de P12. Verificar desplazamiento tras la vuelta al primer paso de E13. Verificar desplazamiento con dos estados de subida en E14. Desplazar hasta el final en P15. Completar el desplazamiento de P16. Completar el desplazamiento de P17 hasta Cancelar. Completar el desplazamiento de P18 hasta la reanudación. Completar el desplazamiento de P19 hasta la última fila. Completar el desplazamiento del rescate en P20. E21. Comprobar la entrada con el teclado en pantalla. E22. Completar el recorrido con teclado en multitarea. E23. Completar la selección en multitarea. | Pendiente | E, T, P, R y E3–R7, E9 y P9, E10 y P10, E11 y P11, E12 y P12, E13 y P13, E14 y P14, E15 y P15, E16 y P16, E17 y P17, E18 y P18, E19 y P19, E20 y P20, E21 y P21, E22 y P22, E23 y P23 | E, E3, E4, E9, E10, E11, E12, E13, E14, E15, E16, E17, E18, E19, E20, E21, E22, E23 | Validar en D | Equipo iOS |
| 1.4.11 | Aplicable | Revisar bordes, foco, icono de disco y cruz sobre sus fondos reales. E21. Contorno del campo de unidades con el color de texto. E22. Contorno de la referencia medido en P22. E23. Contorno de la confirmación en P23. | Pendiente | E, T, P, R y E3–R7, E21 y P21, E22 y P22, E23 y P23 | E, E3, E4, E21, E22, E23 | Validar en D | Equipo iOS |
| 1.4.12 | N/A | SwiftUI nativo sin marcado de espaciado modificable. Texto ampliado en 1.4.4. | — | Inspección del alcance | E | Sin función asociada | Equipo iOS |
| 1.4.13 | Condicional | Revisar información emergente sobre las herramientas. | Pendiente | E, T, P, R y E3–R7 | E, E3, E4 | Validar en D | Equipo iOS |
| 2.1.1 | Aplicable | Probar entrada desde barra, desplazamiento y todas las acciones por teclado. E21. Retorno solicita revisar sin confirmar el movimiento. E22. Retorno valida la referencia sin elegir carpeta. E23. Selección, vuelta y confirmación con teclado. | Pendiente | E, T, P, R y E3–R7, E21 y P21, E22 y P22, E23 y P23 | E, E3, E4, E21, E22, E23 | Validar en D | Equipo iOS |
| 2.1.2 | Aplicable | Salir de la confirmación y del panel y recuperar el foco en Inventario. | Pendiente | E, T, P, R y E3–R7 | E, E3, E4 | Validar en D | Equipo iOS |
| 2.1.4 | N/A | Sin atajos propios de una letra. | — | Inspección del alcance | E | Sin función asociada | Equipo iOS |
| 2.2.1 | N/A | No se exige responder en un plazo. El intervalo de comprobación no limita las acciones. | — | Inspección del alcance | E | Sin función asociada | Equipo iOS |
| 2.2.2 | Aplicable | R6 y R10. Se puede detener la comprobación periódica. Revisar movimiento y anuncios al actualizar. | Pendiente | E, T, P, R y E3–R7 | E, E3, E4 | Validar en D | Equipo iOS |
| 2.3.1 | Aplicable | Sin destellos propios. Revisar transiciones del panel y confirmación. | Pendiente | E, T, P, R y E3–R7 | E, E3, E4 | Validar en D | Equipo iOS |
| 2.4.1 | Condicional | Probar rotor entre resultado y existencias con muchos productos. | Pendiente | E, T, P, R y E3–R7 | E, E3, E4 | Validar en D | Equipo iOS |
| 2.4.2 | Aplicable | Título del panel coincide con la herramienta de Inventario. | Pendiente | E, T, P, R y E3–R7 | E, E3, E4 | Validar en D | Equipo iOS |
| 2.4.3 | Aplicable | E8 y R10. Verificar entrada y salida de Archivos, error, cancelación y retorno a la acción correcta. E9 añade reintento sin selector. Probar el cambio a consulta anterior en E10. Comprobar la espera sin salto en E11. Verificar la lectura ante un ciclo nuevo en E12. Escuchar el error de E13 antes de volver a elegir. Verificar cambio entre carpeta y archivo y retorno del selector en E14. Verificar regreso a guardar y a consultar en E15. Verificar foco al activar y desactivar comprobantes en E16. Verificar foco al cambiar de modalidad y volver al comprobante en E17. Verificar foco tras pulsar Reanudar y reintentar en E18. Comprobar llegada al inventario y retorno del diálogo en E19. Probar retorno tras cancelar y segundo error en E20. E21. Probar foco al corregir, volver y repetir un error. E22. Objetivo de foco nuevo al repetir error. E23. Retorno al inicio del traslado al cancelar. | Pendiente | E, T, P, R y E3–R7, E9 y P9, E10 y P10, E11 y P11, E12 y P12, E13 y P13, E14 y P14, E15 y P15, E16 y P16, E17 y P17, E18 y P18, E19 y P19, E20 y P20, E21 y P21, E22 y P22, E23 y P23 | E, E3, E4, E9, E10, E11, E12, E13, E14, E15, E16, E17, E18, E19, E20, E21, E22, E23 | Validar en D | Equipo iOS |
| 2.4.4 | Aplicable | Distinguir consulta local, guardado externo, importación y los botones Volver por su nombre y contexto. | Pendiente | E, R y revisión manual | E | Validar en D | Equipo iOS |
| 2.4.5 | Condicional | Comprobar navegación y búsqueda del selector de archivos en carpetas extensas. | Pendiente | E3, R3 | E3 | Validar en D | Equipo iOS |
| 2.4.6 | Aplicable | Comprobar encabezados y diferencias entre volver a la copia y al mostrador. Acciones diferenciadas en P9. El encabezado de E10 distingue una versión anterior. Revisar espera y conflicto en P11. Los títulos de E12 identifican el origen. En E14 el segundo paso distingue la selección individual. E15 distingue tres pasos de consulta. E16 distingue pausa principal y de comprobantes. E17 identifica la llave en las acciones de búsqueda. E18 indica que se usarán las carpetas elegidas. E19 nombra el producto en cada acción. E20 distingue las tres carpetas en los botones. E22. Elección sin número y pasos de carpeta numerados. E23. Distinguir guardar copia y rescatar ajuste. | Pendiente | E, T, P, R y E3–R7, E9 y P9, E10 y P10, E11 y P11, E12 y P12, E14 y P14, E15 y P15, E16 y P16, E17 y P17, E18 y P18, E19 y P19, E20 y P20, E22 y P22, E23 y P23 | E, E3, E4, E9, E10, E11, E12, E14, E15, E16, E17, E18, E19, E20, E22, E23 | Validar en D | Equipo iOS |
| 2.4.7 | Aplicable | Revisar foco de teclado en barra, acciones y confirmación. | Pendiente | E, T, P, R y E3–R7 | E, E3, E4 | Validar en D | Equipo iOS |
| 2.4.11 | Aplicable | Resultado desplazado al inicio. Verificar foco bajo las barras y al confirmar. E21. Probar unidades y error sobre el teclado. E22. Probar el error y el campo sobre el teclado. E23. Verificar foco al volver del selector. | Pendiente | E, T, P, R y E3–R7, E21 y P21, E22 y P22, E23 y P23 | E, E3, E4, E21, E22, E23 | Validar en D | Equipo iOS |
| 2.5.1 | Aplicable | Acciones de un toque y botón para cerrar sin gesto. | Pendiente | E, T, P, R y E3–R7 | E, E3, E4 | Validar en D | Equipo iOS |
| 2.5.2 | Aplicable | Verificar cancelación al soltar fuera, incluida la confirmación. | Pendiente | E, T, P, R y E3–R7 | E, E3, E4 | Validar en D | Equipo iOS |
| 2.5.3 | Aplicable | Probar nombres de botones en ES y EN con Control por voz. Incluir ambas acciones de P9. E19 usa el título visible de cada acción. E20 usa rótulos visibles por carpeta. E21. Recibir incluye el producto y el campo conserva su rótulo. E22. Rótulo de la referencia y nombre coincidentes. E23. Nombres de acciones por destino. | Pendiente | E, T, P, R y E3–R7, E9 y P9, E19 y P19, E20 y P20, E21 y P21, E22 y P22, E23 y P23 | E, E3, E4, E9, E19, E20, E21, E22, E23 | Validar en D | Equipo iOS |
| 2.5.4 | N/A | Sin activación por movimiento del dispositivo. | — | Inspección del alcance | E | Sin función asociada | Equipo iOS |
| 2.5.7 | N/A | Sin acciones que exijan arrastrar. | — | Inspección del alcance | E | Sin función asociada | Equipo iOS |
| 2.5.8 | Aplicable | Acciones de 548 × 60 pt en R6 a R10. Acceso de 45,5 × 36 pt en barra. Verificar área efectiva en ambas orientaciones. Medir también los botones de E9. Volver a medir tras reordenar en E10. Repetir tras el cambio de E11. Medir tras volver a elegir en E13. Medir las acciones de E14. Medir botones de E15. Medir la barra y los controles de E16. Medir ambos controles de E17. Medir Reanudar y Reintentar en E18. Medir ajuste y descarte en E19. Medir cambio de destinos y vuelta en E20. E21. Altura mínima de 44 pt con superficie de enfoque en todo el campo. E22. Altura mínima de 44 pt del campo. E23. Altura mínima de 44 pt en acciones. | Pendiente | E, T, P, R y E3–R7, E9 y P9, E10 y P10, E11 y P11, E13 y P13, E14 y P14, E15 y P15, E16 y P16, E17 y P17, E18 y P18, E19 y P19, E20 y P20, E21 y P21, E22 y P22, E23 y P23 | E, E3, E4, E9, E10, E11, E13, E14, E15, E16, E17, E18, E19, E20, E21, E22, E23 | Validar en D | Equipo iOS |
| 3.1.1 | Aplicable | Catálogo ES/EN. Revisar pronunciación de la hora y de cantidades. | Pendiente | E, T, P, R y E3–R7 | E, E3, E4 | Validar en D | Equipo iOS |
| 3.1.2 | Condicional | Nombres del inventario conservados. Probar marcas en otro idioma. | Pendiente | E, T, P, R y E3–R7 | E, E3, E4 | Validar en D | Equipo iOS |
| 3.2.1 | Aplicable | El enfoque no crea, restaura ni confirma por sí solo. | Pendiente | E, T, P, R y E3–R7 | E, E3, E4 | Validar en D | Equipo iOS |
| 3.2.2 | Aplicable | Acciones explícitas. Revisar desplazamiento al cambiar el estado. | Pendiente | E, T, P, R y E3–R7 | E, E3, E4 | Validar en D | Equipo iOS |
| 3.2.3 | Aplicable | Acceso en Inventario y cierre estable. Comprobar desbordamiento de barra. | Pendiente | E, T, P, R y E3–R7 | E, E3, E4 | Validar en D | Equipo iOS |
| 3.2.4 | Aplicable | La confirmación reutiliza el nombre de la acción de actualizar. | Pendiente | E, T, P, R y E3–R7 | E, E3, E4 | Validar en D | Equipo iOS |
| 3.2.6 | N/A | Sin mecanismo de ayuda recurrente en el panel. | — | Inspección del alcance | E | Sin función asociada | Equipo iOS |
| 3.3.1 | Aplicable | E8. Diferencia descarga, fallo al crear, guardar, abrir, usar la misma carpeta y sesión caducada. P9 distingue descarga y carpeta no disponible. E10 diferencia fallo de reconstrucción y descarga. E11 separa conflicto de espera. E13 separa archivo cambiado, descarga y conflicto. E14 distingue el fallo del archivo individual. E15 distingue llave y copia incorrectas. E16 diferencia conflicto y solapamiento. E17 distingue ausencia de llave, versión distinta, descarga y conflicto. E18 distingue divergencia y fallo al comprobar de nuevo. E19 distingue el fallo del ajuste y el de copia. E20 distingue solapamiento y fallo de acceso. E21. Una entrada inválida conserva el texto y muestra el error antes del campo. Si el registro falla, se distingue del saldo anterior. E22. Error de formato diferenciado de archivo ausente. E23. Fallo del traslado separado del comprobante. | Pendiente | E, T, P, R y E3–R7, E9 y P9, E10 y P10, E11 y P11, E13 y P13, E14 y P14, E15 y P15, E16 y P16, E17 y P17, E18 y P18, E19 y P19, E20 y P20, E21 y P21, E22 y P22, E23 y P23 | E, E3, E4, E9, E10, E11, E13, E14, E15, E16, E17, E18, E19, E20, E21, E22, E23 | Validar en D | Equipo iOS |
| 3.3.2 | Aplicable | Aviso sobre alcance temporal y consulta separada. Referencia visible al elegir primero la copia. La otra ruta busca con la llave. E9 muestra la referencia provisional de la llave. E10 avisa si ya se consultó una fecha posterior. E14 ofrece el archivo si el nombre cambió. E15 explica la tercera carpeta. E16 identifica la tercera carpeta. E17 indica usar la carpeta protegida de confianza. E18 explica cómo volver a elegir carpetas. E19 explica la duración en memoria y la llave sin cifrar. E20 avisa de la llave sin cifrar antes de confirmar. E21. Rótulo de unidades recibidas separado del saldo actual. E22. Ocho caracteres hexadecimales y orden de carpetas. E23. Se explican los tres destinos y la llave sin cifrar. | Pendiente | E, T, P, R y E3–R7, E9 y P9, E10 y P10, E14 y P14, E15 y P15, E16 y P16, E17 y P17, E18 y P18, E19 y P19, E20 y P20, E21 y P21, E22 y P22, E23 y P23 | E, E3, E4, E9, E10, E14, E15, E16, E17, E18, E19, E20, E21, E22, E23 | Validar en D | Equipo iOS |
| 3.3.3 | Aplicable | R8 y E8. Reintento de carpeta conservando la llave. Repetir con ayudas y poco espacio. P9 permite reintentar o cambiar de carpeta. E10 pide conservar las versiones ante un conflicto. P11 pide preservar las versiones. E13 pide elegir de nuevo el primer archivo si cambia. E14 conserva la vía de carpeta. E15 indica cuándo reiniciar. E16 permite corregir o desactivar por separado. E17 permite volver a la elección por archivo. E18 permite detener o repetir sin crear archivos. E19 permite repetir la copia sin duplicar la salida. E20 permite elegir de nuevo la carpeta. E21. Aviso para números no positivos, fracciones o exceso de cifras. E22. Se conserva el texto para corregirlo. E23. Reintento y nueva selección. | Pendiente | E, T, P, R y E3–R7, E9 y P9, E10 y P10, E11 y P11, E13 y P13, E14 y P14, E15 y P15, E16 y P16, E17 y P17, E18 y P18, E19 y P19, E20 y P20, E21 y P21, E22 y P22, E23 y P23 | E, E3, E4, E9, E10, E11, E13, E14, E15, E16, E17, E18, E19, E20, E21, E22, E23 | Validar en D | Equipo iOS |
| 3.3.4 | Aplicable | Confirmación al sustituir, sin sobrescribir ficheros. Revisar aviso del secreto antes de guardar. E19 confirma la unidad y el descarte por separado. E20 permite volver sin cambiar las carpetas. E21. Revisión de producto, cantidad y saldo antes de confirmar la suma. E22. Revisión antes de activar las tres carpetas. E23. Revisar el origen y confirmar antes de escribir. | Pendiente | E, T, P, R y E3–R7, E19 y P19, E20 y P20, E21 y P21, E22 y P22, E23 y P23 | E, E3, E4, E19, E20, E21, E22, E23 | Validar en D | Equipo iOS |
| 3.3.7 | Aplicable | Se conserva la copia al repetir la llave o la llave al repetir la carpeta. En E9 se conserva también la carpeta tras fallo de descarga. E14 permite cambiar a archivo y comprobar de nuevo la llave sin reelegirla si sigue vigente. E15 conserva el comprobante al corregir una llave equivocada mientras siga disponible y sin cambios. E16 conserva el ciclo principal al cambiar de carpeta de comprobantes. E17 evita transcribir una referencia o volver a elegir el comprobante por cambiar de modalidad. E18 reutiliza ambas selecciones en la misma ventana con confirmación. Se conservan los pasos válidos al repetir una selección en E20. E21. Corregir cantidad y el rechazo de una entrada conservan el contenido. E22. Referencia una vez o selección por archivo. | Pendiente | E3, R3, E6, P6, R8, E9 y P9, E14 y P14, E15 y P15, E16 y P16, E17 y P17, E18 y P18, E20 y P20, E21 y P21, E22 y P22 | E3, E6, E9, E14, E15, E16, E17, E18, E20, E21, E22 | Validar en D | Equipo iOS |
| 3.3.8 | Aplicable | Llave en archivo, sin transcribir la referencia. Probar autenticación del proveedor y de la app. | Pendiente | E, T, P, R y E3–R7 | E, E3, E4 | Validar en D | Equipo iOS |
| 4.1.2 | Aplicable | Revisar nombres, rol y valor en la barra, la confirmación y los recuentos. Leer cada cifra de E12 con su rótulo. E21. Campo nativo, etiqueta visible y ayuda de error. E22. Probar deletreo y lectura del valor. | Pendiente | E, T, P, R y E3–R7, E12 y P12, E21 y P21, E22 y P22 | E, E3, E4, E12, E21, E22 | Validar en D | Equipo iOS |
| 4.1.3 | Aplicable | E5–E8. Escuchar comprobación, pausa y subida diferidas, errores y resultado sin solapamiento. Repetir tras dos fallos seguidos en E9. Escuchar la pausa y el aviso temporal de E10. Escuchar una sola espera en E11. Escuchar el error de E13 sin solaparse con el título. Verificar un aviso conjunto si solo cambia la señal de la llave en E14. Escuchar la coincidencia y el cambio durante la elección en E15. Escuchar el aviso diferido y sin duplicados de E16. Escuchar en E17 si el aviso conjunto se solapa con la lectura del resultado de alta. Comprobar en E18 el anuncio al pasar de comprobación a pausa o activación. Comprobar en E19 la locución de la copia nueva y de la pausa. Verificar aviso de comprobación y resultado de comprobante en E20. E21. Escuchar el resultado de la entrada y el aviso al repetir un error. E23. Probar la lectura del resultado de la copia sin duplicar avisos. | Pendiente | E, T, P, R y E3–R7, E9 y P9, E10 y P10, E11 y P11, E13 y P13, E14 y P14, E15 y P15, E16 y P16, E17 y P17, E18 y P18, E19 y P19, E20 y P20, E21 y P21, E23 y P23 | E, E3, E4, E9, E10, E11, E13, E14, E15, E16, E17, E18, E19, E20, E21, E23 | Validar en D | Equipo iOS |
