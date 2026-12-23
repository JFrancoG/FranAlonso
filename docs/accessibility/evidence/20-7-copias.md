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

**D.** [PLU-25](https://linear.app/plusprojects/issue/PLU-25), equipo iOS. Tras estabilizar la ruta
y antes del primer candidato de uso real, repetir en iPad con Inspector, VoiceOver, Control por voz,
Control por botón, teclado completo, puntero, multitarea y preferencias de pantalla. Probar estados
vacío, ocupado, sin autorización y fallo de creación, foco al cambiar de ventana y confirmación
antes de sustituir. Sin cierre integral. Repetir con el proveedor y la custodia definitivos.
Probar asimismo el selector nativo al guardar, cancelar, abrir y denegar permisos.

| ID | Aplicabilidad | Justificación | Resultado | Método y artefacto | Dispositivo/iOS/configuración/fecha | Hallazgo y disposición | Revisor |
|---|---|---|---|---|---|---|---|
| 1.1.1 | Aplicable | Botones de disco y cierre con texto localizado. Indicador redundante oculto. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 1.2.1 | N/A | Sin audio o vídeo grabado. | — | Inspección del alcance | E | Sin función asociada | Equipo iOS |
| 1.2.2 | N/A | Sin vídeo pregrabado. | — | Inspección del alcance | E | Sin función asociada | Equipo iOS |
| 1.2.3 | N/A | Sin vídeo con información visual. | — | Inspección del alcance | E | Sin función asociada | Equipo iOS |
| 1.2.4 | N/A | Sin emisiones en directo. | — | Inspección del alcance | E | Sin función asociada | Equipo iOS |
| 1.2.5 | N/A | Sin vídeo pregrabado. | — | Inspección del alcance | E | Sin función asociada | Equipo iOS |
| 1.3.1 | Aplicable | Encabezados y parejas etiqueta-valor agrupadas. Revisar árbol y rotor. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 1.3.2 | Aplicable | Verificar orden de aviso, estado, hora, resumen, existencias y acciones. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 1.3.3 | Aplicable | Instrucciones y confirmación sin depender de posición, forma o color. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 1.3.4 | Aplicable | Previews vertical y horizontal. Probar giro con confirmación y vista dividida. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 1.3.5 | N/A | El panel no solicita datos. | — | Inspección del alcance | E | Sin función asociada | Equipo iOS |
| 1.4.1 | Aplicable | Error, estado y sustitución expresados por texto. Probar sin color. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 1.4.2 | N/A | Sin reproducción automática de audio. | — | Inspección del alcance | E | Sin función asociada | Equipo iOS |
| 1.4.3 | Aplicable | Diálogo retirado tras contraste insuficiente. | Falla inicial, corrección parcial verificada | P2, R2, P3, P4 y R5 | E, E3 | Repetir en D con barra y cristal | Equipo iOS |
| 1.4.4 | Aplicable | Comprobar hora, nombres largos y cantidades en AX 5 al desplazar. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 1.4.5 | N/A | Sin imágenes que sustituyan texto. | — | Inspección del alcance | E | Sin función asociada | Equipo iOS |
| 1.4.10 | Aplicable | Verificar desplazamiento vertical completo en ancho compacto y multitarea. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 1.4.11 | Aplicable | Revisar bordes, foco, icono de disco y cruz sobre sus fondos reales. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 1.4.12 | N/A | SwiftUI nativo sin marcado de espaciado modificable. Texto ampliado en 1.4.4. | — | Inspección del alcance | E | Sin función asociada | Equipo iOS |
| 1.4.13 | Condicional | Revisar información emergente sobre las herramientas. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 2.1.1 | Aplicable | Probar entrada desde barra, desplazamiento y todas las acciones por teclado. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 2.1.2 | Aplicable | Salir de la confirmación y del panel y recuperar el foco en Inventario. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 2.1.4 | N/A | Sin atajos propios de una letra. | — | Inspección del alcance | E | Sin función asociada | Equipo iOS |
| 2.2.1 | N/A | Sin límite por tiempo. El punto depende de la ventana y sesión de la app. | — | Inspección del alcance | E | Sin función asociada | Equipo iOS |
| 2.2.2 | Condicional | Indicador transitorio de trabajo. Verificar Reducir movimiento. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 2.3.1 | Aplicable | Sin destellos propios. Revisar transiciones del panel y confirmación. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 2.4.1 | Condicional | Probar rotor entre resultado y existencias con muchos productos. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 2.4.2 | Aplicable | Título del panel coincide con la herramienta de Inventario. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 2.4.3 | Aplicable | Verificar entrada y salida de Archivos, error, cancelación y retorno al botón correcto. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 2.4.4 | Aplicable | Distinguir consulta local, guardado externo, importación y los botones Volver por su nombre y contexto. | Pendiente | E, R y revisión manual | E | Validar en D | Equipo iOS |
| 2.4.5 | Condicional | Comprobar navegación y búsqueda del selector de archivos en carpetas extensas. | Pendiente | E3, R3 | E3 | Validar en D | Equipo iOS |
| 2.4.6 | Aplicable | Comprobar encabezados y diferencias entre volver a la copia y al mostrador. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 2.4.7 | Aplicable | Revisar foco de teclado en barra, acciones y confirmación. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 2.4.11 | Aplicable | Resultado desplazado al inicio. Verificar foco bajo las barras y al confirmar. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 2.5.1 | Aplicable | Acciones de un toque y botón para cerrar sin gesto. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 2.5.2 | Aplicable | Verificar cancelación al soltar fuera, incluida la confirmación. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 2.5.3 | Aplicable | Probar nombres de botones en ES y EN con Control por voz. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 2.5.4 | N/A | Sin activación por movimiento del dispositivo. | — | Inspección del alcance | E | Sin función asociada | Equipo iOS |
| 2.5.7 | N/A | Sin acciones que exijan arrastrar. | — | Inspección del alcance | E | Sin función asociada | Equipo iOS |
| 2.5.8 | Aplicable | Medidas R a R5. Cierre de 36 × 36 pt en el árbol. Verificar área efectiva en ambas orientaciones. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 3.1.1 | Aplicable | Catálogo ES/EN. Revisar pronunciación de la hora y de cantidades. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 3.1.2 | Condicional | Nombres del inventario conservados. Probar marcas en otro idioma. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 3.2.1 | Aplicable | El enfoque no crea, restaura ni confirma por sí solo. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 3.2.2 | Aplicable | Acciones explícitas. Revisar desplazamiento al cambiar el estado. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 3.2.3 | Aplicable | Acceso en Inventario y cierre estable. Comprobar desbordamiento de barra. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 3.2.4 | Aplicable | La confirmación reutiliza el nombre de la acción de actualizar. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 3.2.6 | N/A | Sin mecanismo de ayuda recurrente en el panel. | — | Inspección del alcance | E | Sin función asociada | Equipo iOS |
| 3.3.1 | Aplicable | Diferencia fallo al crear, guardar, abrir, usar la misma carpeta y sesión caducada. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 3.3.2 | Aplicable | Aviso sobre alcance temporal y consulta separada. Referencia común visible antes de elegir llave. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 3.3.3 | Aplicable | Revisar reintento con carpeta distinta, par correcto y espacio disponible. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 3.3.4 | Aplicable | Confirmación al sustituir, sin sobrescribir ficheros. Revisar aviso del secreto antes de guardar. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 3.3.7 | Aplicable | Repetir selección de llave tras fallo conserva la copia elegida. | Pendiente | E3, R3 | E3 | Validar en D | Equipo iOS |
| 3.3.8 | Aplicable | Llave en archivo, sin transcribir la referencia. Probar autenticación del proveedor y de la app. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 4.1.2 | Aplicable | Revisar nombres, rol y valor en la barra, la confirmación y los recuentos. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
| 4.1.3 | Aplicable | Escuchar inicio y resultado sin solapamiento, también en reintentos rápidos. | Pendiente | E, T, P, R y E3–R5 | E, E3 | Validar en D | Equipo iOS |
