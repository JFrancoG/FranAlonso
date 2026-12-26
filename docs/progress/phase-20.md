# Fase transversal 20 — Registro de planificación y entrega

## 2026-12-26 · 20.7 · Fran Práctica para iPad

[Propuesta, ejecución y paquete](20-7-demo-ipad.md) sobre 9ce7d14 y
[ADR 0037](../ADRs/0037-standalone-counter-practice.md) aceptado por el propietario.
PLU-112 y PLU-25 en curso. Sin cambio de estado ni distribución. Preparación de demo local parcial.

- Producto exclusivo de iPad, esquema FranPractica en Practice y configuración Debug-Develop.
  No hereda los argumentos del proyecto normal. Al abrir sin argumentos con la identidad correcta
  selecciona el mostrador en memoria. Una identidad errónea, configuración de Firebase o intento
  competidor impiden la práctica. La prueba comprueba cero llamadas al proveedor. La práctica
  conserva el acceso sintético y no habilita copias, numeración, Mail, emisión ni servicios live.
- PRE técnico y PRE del ajuste de firma favorables en solo lectura con huellas estables de 1309 y
  1316 rutas (`46287c3e5f7b4d71b29ffa962463fdba2693398f3291eb57bea701b5a49a4bbe` y
  `bba5c3eafc0203d68937a69b447716027d5bf2779b437c7a201b4b761f1fee1e`).
- Xcode MCP. RED `133724A6` 50/51, la identidad de práctica sin argumentos resolvía live.
  GREEN `4B4A404A` 87/87. RED `F541766A` 13/14 al faltar el proyecto y GREEN `9CC15DC4`
  188/188. Cinco revisiones ausentes de la caché nueva recuperadas de los checkouts locales del
  proyecto normal. Mismas 13 revisiones fijadas. Se activó la generación de símbolos de color.
- La firma manual no admitió el perfil gestionado por Xcode. Con autorización del propietario se usó
  firma automática solo en el producto de práctica y con destino genérico. Se separó InfoPlist.xcstrings
  tras detectar la actualización automática del nombre en el catálogo compartido. Se recuperó su
  contenido original y se verificó la huella conjunta de los tres cambios locales ajenos.
  RED `87CF4FA4` 14/15 para la nueva firma y la excepción de pertenencia de recursos.
- BuildProject 072038 arm64 y 072106 simulador correctos. Firma y perfil de desarrollo verificados
  en la copia local. Un aviso de metadatos AppIntents por build. Equipo y perfil privados fuera de Git.
  El iPad de Fran no aparece conectado. Falta comprobar su inclusión en el perfil, autorizar la
  instalación, probar el icono sin Mac y repetir el recorrido y las ayudas en ese iPad.
- Dos sesiones de simulador cerradas. Arranque sin argumentos, registro en efectivo de 15,50 €,
  cancelación y reapertura de Documento, guardado de solicitud y saldo de un envase.
  Al activar la demo instalada en otro proceso, dos envases y ninguna venta pendiente.
  [Evidencia de Documento](../accessibility/evidence/13-5-billing-selection-form.md).
  Cinco títulos corregidos. El contenido de Cancelar y Cerrar declara un mínimo de 44 puntos.
  El marco de barra sigue en 36. Los centros responden, los extremos y el foco real no se han medido.
  PLU-101 y PLU-91, Jesús y equipo iOS tras el feedback y la estabilización, antes del candidato real.
- GREEN de firma `AF1418D3` 189/189 en 13 suites y `286566BE` 3516/3516 en Develop, sin omisiones.
  Build para pruebas Develop 072710 y Production 072752 con dos avisos de metadatos AppIntents
  por esquema. El argumento y el identificador de práctica están ausentes del binario Debug-Production.
  Diagnósticos limpios en los nueve Swift tras repetir una consulta cancelada. Quince previews
  revisadas y cinco mediciones de contraste. 1140 textos ES/EN y paridad de permisos entre productos.
  Comprobados gobernanza, enlaces afectados, estilo Swift, bloqueo de paquetes y diferencias de Git.
- POST técnico y accesible favorables para demo parcial. Huella estable sobre 1316 rutas
  (`510bfe9088f54c8f64bee77801bcabaa19bde63b6045db4cb715e9b95d4312e4`).
  P3 de contraste en el [número del flujo integrado](../accessibility/evidence/13-12-sale-closure-workday.md).
  PRE incremental favorable con la misma huella. Se ajustó solo el color del valor en la vista compartida.
  Medición en Large de 3,88 a 19,78 a 1. La práctica no permite llegar a la numeración.
- Tras ese ajuste, diagnóstico limpio y cinco suites `88094B6B` con 53/53 pruebas. Builds de
  práctica arm64 073231 y simulador 073244 con un aviso AppIntents cada uno. Firma y perfil
  verificados de nuevo en el paquete final. La sesión anterior sigue siendo la evidencia de
  ejecución para el recorrido sin número, que no cambió. Tras cerrar el proyecto de práctica
  se pudo repetir la preview inicialmente bloqueada por el esquema.
- Segunda regresión Develop `B72F59F3` 3516/3516 sin omisiones. Builds para pruebas Develop
  073442 y Production 073516 correctos con dos avisos AppIntents por esquema. Tres previews
  de la hoja y tres del componente, con el número completo en las tres del componente.
  Matriz restante de PLU-110 pendiente para Jesús tras estabilizar el flujo y antes del candidato real.
- POST incremental de accesibilidad favorable para la demo. P3 corregido, sin hallazgos nuevos.
  Huella idéntica en las 1316 rutas antes y después de la revisión de solo lectura
  (`c664156bd8441e51e9278c46e630f707667ef81a1dcd21be4e6e7402efb10d01`).
  Último registro exclusivamente documental, Xcode N/A. Sin cierre de 20.7 ni de fase 20.

## 2026-12-26 · 20.7 · Práctica de mostrador

[Propuesta](20-7-practica-mostrador.md) sobre dbb9c06 y [guía](20-7-guia-fran.md).
PLU-112 y PLU-25 en curso. Entrega funcional local parcial sin distribución ni cierre integral.

- En Debug-Develop, usar solo `--franalonso-demo-counter-practice` en la ejecución de prueba.
  No heredar Jornada ni combinar demos. El acceso es sintético y la cabecera identifica la práctica.
  Inicio con dos envases, cuatro conceptos, sin fichas ni ventas. El catálogo del ensayo respeta la guía
  sin cambiar las demos de copias ni Jornada. La autoridad de práctica conserva el aislamiento de Mail
  y solo permite guardar solicitudes. Sin reserva, PDF, cobros externos, exportación ni servicios live.
- PRE técnico favorable, solo lectura con 1307 rutas estables
  (`aeccad39bbdbeceace26f6701f15246fa3444fe010b13358bc666537ab2dc913`).
  PRE accesible de fila y de textos favorables en las mismas 1307 rutas
  (`17c635a3384bc278d92c5f73548f4b9443f66091b40b7fcc8427c04542ff44f0` y
  `5b6d105734c829e4a936c136489dbf52afa0e7bb3fd608c8392580bcd7e8f3c6`).
- Xcode MCP, iPad mini A20 Pro simulado 27.2 y SDK 27.3. RED `B673E26A` 61/62, el argumento nuevo
  no abría la demo aislada. Tras corregir un `try` ausente en la prueba, GREEN `B0378F10` 64/64.
  Ampliación `2A78C2FD` 231/231. Se carga el catálogo real de la práctica, se traslada la categoría de
  servicios, se repite una entrada y se consume un envase. El descuento de línea y global se aplica
  y retira antes de pagar. Se cancela, reabre y repite el pago con la misma identidad. Tras preparar
  ambos documentos se reconstruye el estado en memoria con cinco movimientos, dos pagos por 70,70 €,
  dos solicitudes pendientes y dos envases. Ninguna ficha. Un lanzamiento nuevo inicia otra práctica.
- [Ensayo del simulador](20-7-calidad-candidato.md) y evidencia de
  [cabecera](../accessibility/evidence/08-8a-reusable-demo.md),
  [inventario](../accessibility/evidence/20-3-inventory.md) y
  [venta](../accessibility/evidence/20-7-pago.md). El equipo iOS retomará las ayudas, objetivos,
  foco, desplazamiento y anuncios tras el feedback y estabilización, antes del primer candidato real.
  Faltan el ensayo físico en el iPad de Fran y la recuperación operativa tras pérdida del dispositivo.
- PRE de contraste y de detalle favorables, con 1307 rutas estables en cada revisión
  (`170c9b7e417d85e45c4141abee0d53e44cf01b515354d3ced0b991d6c8d9f7f5` y
  `22d95fedec75a6418353c5cfe5b5792e9126245662d84bc66e4c13b549aa77f1`).
  Se elimina el nombre duplicado en Inventario si coincide con la única oferta. Nombres de acciones
  ES/EN para comprar productos, retirar líneas y consultar la solicitud. Se mantiene la confirmación
  destructiva. Tras revisar los reintentos, `63AC5921` 233/233 y `91A5C76B` 3500/3500.
  Un diagnóstico cancelado y dos reintentos de RenderPreview por `__designTimeSelection`.
  La comprobación de importes en Historial detectó otro título que omitía los productos y con
  contraste insuficiente. Se corrige en el detalle de ventas cerradas y anuladas.
- Con el ajuste del detalle, 272/272 en 21 suites de Develop (`E5471235`) y 3500/3500 en la
  regresión (`22C8181F`), sin omisiones. Compilaciones para pruebas de Develop `030556` y
  Production `030636` correctas. Dos avisos del extractor de AppIntents en cada una, sin avisos Swift.
  El argumento de práctica está en la biblioteca de depuración de Develop y ausente en la de Production
  del simulador. Sin ejecutar Production. Diagnósticos limpios en los 16 Swift tras repetir el cancelado.
  Revisadas 51 muestras finales en Large, XXX Large y AX 5. Cinco correcciones de contraste.
  Validación de 1140 textos en ES/EN, enlaces nuevos, gobernanza y diferencias correctas.
  La única sugerencia de estilo corresponde a una tupla UUID preexistente que se conserva.
- PLU-48, PLU-54, PLU-57, PLU-77, PLU-79, PLU-81, PLU-84 y PLU-91 mantienen la deuda de sus
  recorridos. Sin cambios en Linear. Se conservan aparte las modificaciones locales de proyecto,
  esquema y nombre de aplicación. Sin activación externa ni distribución.
- Entrega autorizada por bloques en la [PR 63 en borrador](https://github.com/JFrancoG/FranAlonso/pull/63).
  Práctica y pruebas en `0c50474`, inventario en `4cb99c9` y accesibilidad de venta en `ad3b55c`.
  La fase 20 y la subfase 20.7 siguen abiertas.
- POST técnico sin hallazgos y POST accesible sin bloqueos para esta demo parcial (ADR 0029).
  Revisiones independientes en paralelo, solo lectura, mismas 1307 rutas antes y después
  (`66da5e53595ec3cdd9e3f1acb4c45cfa56098d36ce845fa0a12d7b9395f087d5`).
  Verificadas las 51 capturas de 17 estados. Queda medir el área operable de Cerrar en Documento
  y el desplazamiento al total en AX 5. Restaurado el destino original y cerrado el espacio temporal.
  Registro de resultados exclusivamente documental, Xcode no aplica a esa anotación.

## 2026-12-26 · 20.3 · Reasignación obligatoria de servicios

[Propuesta](20-3-traslado-servicios.md) sobre e28d089. PRE independiente favorable, 1306 rutas estables
(`0ff10881a9426f0fcff256e8ed2ef566743ecd741fad2e8d64089f985063ff46`).
PLU-112 y PLU-25 en curso. Alcance local de demo, sin cierre ni cambios de estado.

- Una categoría con miembros requiere otra activa del mismo catálogo. El gestor revisa el grupo entero
  aunque haya un filtro y permite cambiar de destino o conservar la categoría. Tras confirmar, une los
  miembros con los del destino y da de baja el origen en el mismo guardado. Un fallo de escritura conserva
  la revisión. Un cambio de catálogo bloquea la confirmación y ofrece recargar. Sin migración, cambios
  de precios ni movimientos de inventario. [Práctica para Fran](20-7-guia-fran.md).
- Xcode MCP en iPad mini A20 Pro simulado 27.2, SDK 27.3. RED `646A5115` 14/15 por bloqueo de
  categorías de servicios ocupadas. GREEN `E39377BF` 18/18. RED `5FBC7769` 17/18 por confirmación
  repetida con destino obsoleto. GREEN `69DDD5C2` 18/18. Pruebas focales `00527159` 75/75 en siete
  suites. Servicio profesional, vínculo con artículo, inactivo, destino ocupado, búsqueda en Servicios
  y Cobrar, cancelación, fallos, nuevo contexto SwiftData y recuperación desde copia de demo en memoria.
  Regresión Develop `090CDD4A` 3490/3490 sin omisiones.
- [Matriz de categorías, H](../accessibility/evidence/20-3-categorias.md). Siete estados en Large,
  XXX Large y AX 5. La hoja de demo mostró que el regreso desplazaba la etiqueta del nombre.
  PRE de ajuste favorable en 1306 rutas estables
  (`966945d3cea79aaccb95b1dd2424295d9cfa71e16c68cefb1afc69ed433c517d`).
  Se quitó el anclaje superior al volver y se mantuvo el foco solicitado en la acción de revisión.
  El contador de miembros del destino pasó de 4,35 a 18,71 a 1 en la muestra clara Large.
  PLU-65 y PLU-54 en Backlog, PLU-79 en caja. El equipo iOS retomará las ayudas, foco, anuncios
  y mediciones tras el feedback y estabilización, antes del primer candidato de uso real.
- Segundo recorrido de demo con datos ficticios. Ambas cancelaciones conservan la selección y
  dejan visibles el rótulo y el botón de revisión. Al confirmar, el recuento del destino pasa de 0 a 2.
  Sesiones cerradas. Sin validación en el iPad físico ni con VoiceOver.
- Tras el ajuste, Develop `F6B53723` 75/75 y `9AE304C7` 3490/3490 sin omisiones.
  Compilaciones para pruebas de Develop `013119` y Production `013201` correctas. Dos avisos del
  extractor de AppIntents por registro, sin avisos Swift. Cuatro archivos Swift sin diagnósticos.
  Localización ES/EN 1138 entradas. Validadores de gobernanza y diferencias correctos.
  Se mantienen aparte los tres ajustes locales de proyecto, esquema y nombre de la app.
- POST técnico y de accesibilidad favorables para demo parcial. Revisión independiente de solo
  lectura con 1306 rutas estables
  (`bbb0eaf82a74dc2c2701e8a4a6b58163d0d635e0fd242749a56a7859f69363db`).
  Corregida la referencia del inicio vacío y la creación del destino en H. Ajuste exclusivamente
  documental, Xcode no aplica. POST incremental confirma el P3 corregido frente a las cuatro
  jerarquías con 1306 rutas estables
  (`3aff000123e1ed6e79246867729d48a8adcc9af6fcd725763570f34de72a4587`).
  Pendientes ensayo con Fran y validación integral de la fase.
- [PR 63 en borrador](https://github.com/JFrancoG/FranAlonso/pull/63). Reasignación y pruebas
  en `8962813`, contraste del contador y retorno en `1e4db1d`. Las pruebas de Xcode se hicieron
  con los tres ajustes locales indicados, excluidos de la entrega. Sin distribución ni activación live.

## 2026-12-26 · 20.4 · Descuentos revisables y desglose de pago

[Propuesta](20-4-descuentos-propuesta.md) sobre 452c1b2 y [respuestas de Fran](20-1-counter-workflow.md).
PLU-112 y PLU-25 en curso. PRE independiente favorable con 1304 rutas sin cambios
(`b98ba1d9599dcccc83c11faac8b26b6cf28ef950c6a61cc01ce1c8098f7176d8`).

- El editor común de línea y global calcula la propuesta con las reglas del borrador y SaleCalculator.
  Revisar no escribe. Volver conserva el texto y confirmar exige la misma venta, destino e identidad
  de revisión. Cero sigue siendo explícito. Retirar un descuento conserva el del otro ámbito.
  Un fallo de cálculo impide confirmar. Si falla la aceptación, el reintento conserva la orden revisada.
- La revisión de pago del mostrador muestra los porcentajes, importes por línea y suma descontada
  desde la venta y el cálculo aceptados. Sin cambios en precios, esquema, movimientos ni emisión.
  [Práctica para Fran](20-7-guia-fran.md). El ADR 0032 sigue siendo provisional. Falta que Fran
  confirme la acumulación y el tratamiento de promociones.
- Xcode MCP en iPad mini A20 Pro simulado 27.2, SDK 27.3. RED `4149FFAB`, dos de tres pruebas
  correctas y una que detecta escritura al pedir revisión. Compilación intermedia cancelada y
  `2FDB0393` descartado por no cargar el paquete de pruebas. Otro intento no produjo un resultado completo.
  GREEN `0B5E74B4` 223/223, Develop `E89B1FC9` 3486/3486. Tras ampliar el caso mixto,
  `B2213FA9` 224/224 en 16 suites. Con y sin descuento, corte y champú, cancelación, registro,
  repetición del pago, ticket y siguiente factura sin ficha. En la variante con descuentos,
  39,70 € → 38,15 € → 30,52 €, con IVA de 5,30 € y una sola salida del champú.
- Regresión Develop `8D3287DC` 3487/3487 sin omisiones. Compilaciones para pruebas de Production
  `004816` y Develop `004929` correctas. Dos avisos del extractor de AppIntents por registro,
  sin avisos Swift. Catorce archivos Swift sin diagnósticos. Localización ES/EN 1128 entradas,
  gobernanza y comprobación de diferencias correctas.
- [Editor](../accessibility/evidence/11-7-sale-line-discounts.md) y
  [pago](../accessibility/evidence/20-7-pago.md). Seis estados en Large, XXX Large y AX 5.
  PLU-81 y PLU-91 en Backlog. Equipo iOS tras el feedback y antes del primer candidato real.
  Faltan pruebas manuales en el iPad, ayudas técnicas, teclado, contraste y recorrido completo.
- POST independiente técnico y accesible en solo lectura operativa, 1305 rutas idénticas antes y después
  (`6076876df4c53a38e02c06defd52708859ee32fa5d3733946ccd907c45093853`).
  Tres P3 corregidos. Inicializador de PaymentReview en extensión, indicador de descuentos calculado
  una sola vez por revisión y progreso neutro para aplicar o retirar, con preview de retirada.
  Tras las correcciones, `1270A1C7` 224/224 y `FC2C4ECB` 3487/3487 sin omisiones.
  Diagnósticos limpios en los 14 Swift. Compilaciones para pruebas de Production `005644`
  y Develop `005554` correctas. Persisten dos avisos AppIntents por registro.
- Segunda revisión independiente, solo lectura, mismas 1305 rutas y huella
  (`68773951fa89a2244207e47e2d2348b3cb47bb667716720f2bb494fdeaf12593`).
  Ambos dictámenes favorables para demo. Los tres P3 quedan resueltos.
  Tras detectar riesgo de contraste en el progreso, se ajustó el rótulo y se repitió la terna
  de la retirada en espera. Siete estados cubiertos en tres tamaños. Ver mediciones y límites en la matriz.
- POST final de contraste favorable sin hallazgos, solo lectura y 1305 rutas idénticas
  (`ac2fc5373bba807a4538c2d4a234230d237c25fda289d2740aa8d4501a133535`).
  Develop `4C947D7C` 3487/3487 sin omisiones. Archivo ajustado sin diagnósticos.
  Builds de pruebas Develop `010018` y Production `010152` correctas con dos avisos AppIntents
  por registro. Sin prueba física. La fase sigue abierta.
- [PR 63 en borrador](https://github.com/JFrancoG/FranAlonso/pull/63). Respuestas de Fran
  en `b95d214`, editor en `513e222` y desglose de pago en `47c54d7`. Las pruebas de Xcode
  se hicieron en el entorno local con tres ajustes previos de configuración y nombre de la app
  que quedan fuera de estos commits. Sin distribución ni activación de servicios.

## 2026-12-26 · 20.1 · Categorías de servicios, descuentos y espera ante una avería

[Respuestas 1, 2 y 6](20-1-counter-workflow.md). Fran exige reasignar también los servicios antes de borrar
su categoría, usa porcentajes por línea y sobre el total y puede esperar hasta la llegada del primer cliente
si Jesús no está disponible. Pendientes la implementación para servicios y el ensayo de recuperación.
[Preguntas 3, 4 y 5](20-1-preguntas-para-fran.md) sobre acumulación, promociones y numeración.
Xcode N/A por actualización exclusivamente documental.

## 2026-12-25 · 20.3 local · Edición y eliminación de categorías

[Propuesta](20-3-gestion-propuesta.md) sobre 81cfda5 y [criterios de Fran](20-1-counter-workflow.md).
PLU-112 y PLU-25 siguen en curso. PRE independiente favorable, huella idéntica en 1302 rutas
(`251a23fec919d6ad42773b94272309842cbc4b670dab0a8f271ca3d51842c7da`).

- Se puede cambiar el nombre manteniendo el identificador, eliminar grupos vacíos y trasladar
  todos los productos a un destino elegido antes de eliminar el origen. Una categoría como máximo
  por elemento y ámbito. Revisión y cancelación sin escritura. Un único guardado incluye los
  productos inactivos y conserva los miembros del destino. No cambia stock, PVP ni documentos.
  Servicios ocupados protegidos hasta que Fran decida. [Ejercicio](20-7-guia-fran.md).
- Esquema 6 intacto. Baja local pendiente sin miembros, oculta del índice. Las copias lógicas de
  demo conservan la baja sin contarla como grupo activo. Una baja sola sigue ocupando el almacén.
  El lector admite la representación activa anterior. Una versión antigua que requiere
  `canonicalName` rechazará imágenes con bajas. No volver a ese lector tras la primera baja.
- Xcode MCP. Dos intentos sin ejecutar por clones ausentes en A16 y Air de 11 pulgadas.
  En iPad mini A20 Pro simulado 27.2, RED `647BA32B` con dos fallos de ocho al renombrar y
  leer bajas, `D018962E` por acciones aún ausentes. GREEN `73E21198` 11/11 y `6230286C`
  66/66 en siete suites, incluidas 15 pruebas de categorías. Tras los ajustes visuales,
  Develop `C0687D84` 3478/3478 sin omisiones. Once archivos Swift sin diagnósticos.
  Compilaciones para pruebas de Production `151223` y Develop `151303` correctas. Siguen dos
  avisos de extracción de AppIntents por registro. Localización ES/EN 1107 entradas, gobernanza
  y comprobación de diferencias correctas.
- [Matriz G](../accessibility/evidence/20-3-categorias.md). Editor, selección y revisión en Large,
  XXX Large y AX 5. Ensayo en simulador con cancelación y traslado de un champú, búsqueda
  por destino, saldo y precio conservados. Pendientes ayudas y matriz completa en dispositivo.
  Se mantienen los tres ajustes locales ajenos, la PR en borrador y la fase abierta.
- POST técnico y accesible independientes favorables para demo parcial. Huella idéntica en
  1303 rutas antes y después de ambas revisiones
  (`dac42f9152eb8d772d7ccd85765936c719e7afcd6d17b3a2233eeacb8ec065ba`).
  Estilo revisado en 11 Swift. Las dos firmas verticales señaladas reciben closures.
  Seguimiento del equipo iOS en PLU-54 y PLU-65 antes del candidato real.
  Sesión de interacción cerrada. Se restituyó Develop. El iPhone inicial dejó de figurar
  como destino disponible al cerrar el espacio temporal de Xcode MCP. Solo se usaron simuladores.

## 2026-12-25 · 20.7 local · Preparar otra copia antes del primer ajuste

[Propuesta](20-7-nuevos-destinos-propuesta.md) sobre ce22010. PLU-112 y PLU-25
en curso. PRE favorable para demo parcial, sin cambios por el revisor.
Huella idéntica antes y después en 1301 rutas
(`e8ad5f0f8bf3d2ac4a3119ebc6e3cddc68ad3a78065298e9bc7ec6e7dd3082d3`).

- Debug-Develop. Tras abrir el inventario separado por referencia, se pueden
  elegir destinos nuevos sin arriesgar un ajuste en memoria. Al confirmar
  se vuelve a verificar el origen y se crea una versión con llave nueva.
  La verificación de la pareja incluye reconstruir el almacén. El ciclo
  posterior usa los destinos nuevos. Si falla solo el comprobante se avisa
  por separado. Tras una interrupción puede quedar una copia sin llave.
  Conservación y subida reales pendientes. Sin sustituir el mostrador ni
  modificar caja o facturación.
- [Ensayo](20-6-ensayo-recuperacion.md) en cuatro procesos en iPadOS 27.2
  con directorios temporales del Mac. Pro M5 y mini A20 Pro. Traslado con
  directorios de solo lectura y dos reaperturas sin acceso al origen. De 9
  a 12 unidades sin repetir la entrada. Se retiró la sonda y se restituyó la
  huella del archivo de pruebas. [Guía](20-7-guia-fran.md) y
  [control](20-7-calidad-candidato.md) actualizados.
- Swift Testing con Xcode MCP. RED `22CE1B7C` por falta de la acción de
  traslado. GREEN `A0DEC65D` 124/124 y `7BF1FE46` 133/133, incluidos
  cambio de carpeta, revocación, interrupciones y comprobante en conflicto.
  Selección de once suites `51D05E89` 290/290. Tras adelantar las acciones de
  recuperación, regresión Develop `2F48F8AB`, 3468/3468 sin omisiones.
  Nueve archivos Swift sin diagnósticos. Compilaciones para pruebas de
  Production `135337` y Develop `135421` correctas. Dos avisos del extractor
  de AppIntents por registro. Localización ES/EN, 1093 entradas.
- POST iniciales independientes sin ediciones. Huella idéntica en 1301 rutas
  (`dbfa52e99a91ab0f13ac0ca68e9297984c12d9d106a3b309b916400d8f4d41b6`).
  P2 técnico. Reparar un comprobante podía escribir en una carpeta retirada.
  RED `B8565C59` con dos fallos de 134 al probar el conflicto, la reactivación
  y el guardado manual. Se comprueba la exclusión al elegir y al escribir,
  incluidos directorios anidados. GREEN `2C4E8A29` 291/291 en once suites.
  P3 accesible. Un comprobante en conflicto o desactivado se anunciaba como
  ausente. El título indica los archivos verificados y se aclara la exclusión
  de las carpetas anteriores en las dos vías.
- Repetidas las dos revisiones sobre las correcciones. P2 y P3 resueltos,
  sin nuevos hallazgos para demo parcial. Huella idéntica en 1301 rutas
  (`9827b92b90cf60117c9915580ce25cb9646646464ea82d29c2aaad640f5243f0`).
  Diez archivos Swift sin diagnósticos. Compilaciones finales para pruebas
  Production `140057` y Develop `140138` correctas, dos avisos AppIntents
  por registro. Regresión final Develop `C15B1E62` en mini A20 Pro,
  3469/3469 sin omisiones. Gobernanza, textos ES/EN y diff correctos.
- [Matriz de copias](../accessibility/evidence/20-7-copias.md) E23 y P23,
  seis estados en Large, XXX Large y AX 5. Verificación física con ayudas
  en PLU-25. Sin datos reales, proveedor activado, almacén persistente,
  custodia efectiva, entrega ni cierre. Se mantienen los tres cambios locales
  de configuración anteriores.

## 2026-12-25 · 20.7 local · Reanudar las tres carpetas por referencia

[Propuesta](20-7-referencia-propuesta.md) sobre 64f1d6e. PLU-112 y PLU-25
en curso. PRE técnico favorable sin ediciones. Huella idéntica de 1300 rutas
antes y después (`85a51775b34f91b5f421f039cda7ac141c9b901614a4a212d031b6045d687dc7`).

- Solo mostrador sintético Debug-Develop. Referencia externa opcional de ocho
  caracteres, llave, comprobante automático y copia en carpetas distintas.
  No se enumeran archivos. Se cotejan identidad de carpetas, titular, UUID,
  huellas y contenido. Relectura al confirmar, sin recrear un comprobante
  perdido. El inventario se abre aparte o se reanuda el mostrador si coincide.
  Se conserva la consulta manual y la facturación de la copia en lectura.
- [Ensayo](20-6-ensayo-recuperacion.md) con cuatro procesos, Pro M5 y mini A20 Pro
  simulados en iPadOS 27.2. Entrada de 3 y consumo de 1 en dos reaperturas.
  Última apertura con 11 unidades y tres versiones, sin reactivar la tercera
  carpeta ni duplicar movimientos. [Guía](20-7-guia-fran.md) y
  [control](20-7-calidad-candidato.md) actualizados.
- Swift Testing con Xcode MCP. RED `206B7B4A` por falta de la entrada de
  referencia. GREEN `E1F510F2`, 120/120. Selección de once suites `60954345`
  y `32C0B395`, 280/280 en ambas. La segunda incluye el foco de errores
  repetidos. Nueve archivos Swift sin diagnósticos. 1077 textos ES/EN.
  Compilaciones para pruebas Production `125928` y Develop `130026` correctas.
  Dos avisos del extractor de AppIntents por registro. Regresión completa
  Develop `0C1627B4` en mini A20 Pro, 3458/3458 sin omisiones.
- POST independientes favorables para demo parcial. Huella idéntica antes
  y después de ambas revisiones, 1300 rutas
  (`aafb53352f607e294a5ea5f09a01cdbc768ba4f8b15c6d6e144ecc5eb66f5d4f`).
  Sin hallazgos técnicos. Accesibilidad detectó dos primeros pasos con
  distinto significado. Se corrigieron los textos ES/EN de elección,
  orden por ruta y reinicio, sin modificar Swift ni la configuración.
  Repetida solo la revisión de accesibilidad, favorable sin nuevos hallazgos.
  Huella idéntica de 1300 rutas antes y después
  (`e9d7974bbd13ce960562d7d08e2e4ddb735d2c746e7e6846c26de3b5f250fd86`).
  Con los seis textos revisados, regresión Develop `EF06E43D`, 3458/3458,
  y Production para pruebas `130752` correcta con los dos avisos de AppIntents.
  Gobernanza, localización y diff limpios. Tres cambios de configuración
  anteriores conservados sin modificaciones.
- [Matriz de copias](../accessibility/evidence/20-7-copias.md) E22 y P22.
  La verificación física con ayudas sigue en PLU-25. Quedan la custodia
  operativa con Jesús, proveedor, comprobación independiente de vigencia,
  instalación limpia real y recuperación en otro iPad. Sin activación live,
  cambio de esquema, entrega, publicación ni cierre.

## 2026-12-25 · 20.7 local · Recibir mercancía después de recuperar una copia

[Propuesta](20-7-entrada-recuperada-propuesta.md) sobre 3671a8a de la PR 63.
PLU-112 y PLU-25 en curso. PRE técnico favorable sin ediciones. Huella idéntica
de 1299 rutas antes y después (`8a610f4da7ed13c9c57c5b6fbcaf2d8d3dd13dc2e7bb0deeb903014f92635b38`).

- Solo en Debug-Develop, con el inventario de práctica ya verificado. La
  entrada suma unidades enteras incluso si el saldo estaba a cero o en negativo.
  Revisa el nombre, las unidades y el saldo resultante antes de confirmar.
  Corregir conserva el borrador. Cambiarlo invalida la confirmación anterior.
  Se rechazan coincidencias ambiguas, saldo desactualizado y desbordamiento.
  La entrada usa el libro de movimientos y el ciclo de copias del destino
  aislado. Reintento y cambio de carpetas conservan una sola entrada.
- [Guía](20-7-guia-fran.md), [ensayo](20-6-ensayo-recuperacion.md) y
  [control](20-7-calidad-candidato.md). Pro M5 y mini A20 Pro simulados,
  cuatro procesos en iPadOS 27.2 y carpetas privadas temporales del Mac.
  Saldo 9, entrada de 3, reapertura con 12, consumo de 1 y reapertura con 11.
  Retirados la prueba temporal y sus archivos. Huella del fichero de tests
  restaurada. La prueba permanente cubre tres sesiones nuevas en memoria.
- Swift Testing con Xcode MCP. RED `1F6365AC`, faltaba el contrato de entrada.
  Primera pasada `13562637` con 111 correctas y una prueba añadida tras la
  compilación sin ejecutar. GREEN `256A9687`, 115/115 incluidas las interrupciones.
  Diagnósticos limpios en 6/6 archivos Swift. Compilaciones para pruebas de
  Production `121145` y Develop `121227` correctas. Dos avisos del extractor de
  AppIntents por registro. Selección de once suites `422418CD`, 272/272.
  Regresión Develop `75E8EEB5`, 3450/3450 sin omisiones. Localización ES/EN, 1058 entradas.
- [E21 y P21](../accessibility/evidence/20-7-copias.md). Se reforzó el contorno
  y el área de enfoque del campo, con revisión y corrección separadas.
  Xcode interrumpió algunos renders por ambigüedad en la instrumentación
  de previews. Se registran solo las muestras obtenidas e inspeccionadas.
  Mantener PLU-25 del equipo iOS hasta verificar la matriz y las ayudas
  tras estabilizar el recorrido y antes del primer candidato de uso real.
- Se preservan las respuestas de 20.1 y los tres cambios locales de configuración
  previos, presentes en el entorno de Xcode. Se resumió Progress para respetar
  su límite de 8192 bytes y retirar la pregunta ya resuelta sobre categorías.
- Primer POST en solo lectura sobre 1299 rutas sin cambios
  (`8319cf02efcfdc047a43789df2bec485643dd84d88e5045e23d1739cc2177637`).
  Técnico favorable. Accesibilidad detectó un P3. Si la escritura se
  rechazaba, se perdía la cantidad y se podía mostrar el saldo del ajuste
  anterior. RED `BAF60C9C`. Se mantiene el borrador del producto tras el
  rechazo, se oculta el resultado previo y se exige revisar de nuevo.
  GREEN `8A6CBB9E` 1/1. No se retiene el borrador al revocar la práctica.
  Probado con una salida anterior y rechazo seguido de reintento.
- Tras la corrección, 6/6 diagnósticos limpios, tres capturas adicionales
  de rechazo y 26 inspeccionadas en total. Production `121909` y Develop
  `121946` compilan para pruebas con los dos avisos conocidos por registro.
  Selección `2DD77D61` 273/273. Develop `0E1CD6F4` 3451/3451 sin omisiones.
  El ensayo de cuatro procesos es previo al cambio de rechazo. La regresión
  incluye la reapertura en otra sesión y las cuatro interrupciones.
  Segundos POST técnico y accesible favorables para demo parcial, P3
  corregido sin nuevos hallazgos. Huella idéntica en las 1299 rutas
  (`e4eadf469eaac42ff2567b0ec6adf9875ca49b04410b3b32e9f74c06c2106ffa`).
  Xcode N/A para esta anotación final exclusivamente documental.

Sin activación, entrega ni cierre. La prueba no acredita el último punto fiable,
un proveedor real, la instalación limpia ni la recuperación entre equipos físicos.
Siguen pendientes el procedimiento de custodia y la comprobación de identidad.
La caja de la copia sigue en consulta y el ajuste sin copia se pierde al salir.

## 2026-12-25 · 20.1 · Segunda ronda de respuestas de Fran

Registradas las [15 respuestas](20-1-counter-workflow.md) y revisados [cuestionario](20-1-preguntas-para-fran.md),
plan y spec 20. Fran confirma una categoría como máximo, reasignación de productos antes de eliminar,
flujo común de cobro, descuentos por línea y total, cambio de aplicación sin solapamiento y consulta
a la asesoría a su cargo. Pendientes regla de borrado para servicios, cálculo de descuentos, numeración
y contingencia si Jesús no está disponible. Ensayar dictado, envío y reconstrucción del día con datos ficticios.
Xcode N/A por actualización exclusivamente documental. Sin cambios de acceso, emisión ni custodia efectiva.

## 2026-12-24 · 20.1 · Respuestas de Fran y segunda ronda de preguntas

Jesús traslada las [respuestas](20-1-counter-workflow.md). Fran quiere crear, modificar y eliminar categorías
sin preferencias iniciales. Hará recuento y supone que distinguirá variantes por nombre. iPad y dictado en español.
Si falla el iPad llamará a Jesús y podría necesitar consultar una fórmula de la agenda. No tiene ubicación de copias.
Elige a Jesús para acceder a la copia y custodiar la clave. Falta concretar y probar el procedimiento.
[Cuestionario actualizado](20-1-preguntas-para-fran.md) con ejemplos y decisiones pendientes.
Validación Xcode N/A. Solo documentación, sin implementar cambios ni configurar accesos.

## 2026-12-24 · 20.7 local · Rescatar un ajuste con otras carpetas

[Propuesta](20-7-rescate-propuesta.md) sobre `e4947e8` de la PR 63. PLU-112
y PLU-25 en curso. PRE técnico independiente favorable, en solo lectura.
1297 rutas idénticas antes y después (`5e1cae45…d6e875e4`).

- Solo en el inventario aislado ya comprobado y con una unidad descontada
  cuya copia ha quedado en pausa. Tres selecciones independientes y una
  confirmación permiten cambiar los destinos de la misma práctica sin
  reiniciar el mostrador ni repetir la salida. Se puede cancelar la elección
  y conservar el intento anterior. Después de confirmar se mantienen los
  archivos y se usa la nueva ruta. Se vuelve a verificar la identidad de las
  carpetas. El ajuste sigue rescatable si el primer intento vuelve a fallar.
- [Guía](20-7-guia-fran.md), [ensayo](20-6-ensayo-recuperacion.md) y
  [control](20-7-calidad-candidato.md). Pro M5, mini A20 Pro y Pro M5 en
  procesos separados con iPadOS 27.2 simulado. Tras retirar la llave del
  destino anterior se verificaron la pareja nueva y el comprobante. Se
  reabrió el inventario con 8 unidades en lugar de las 9 de origen.
  Carpetas temporales del Mac y archivos de prueba retirados de circulación.
- Swift Testing con Xcode MCP. RED `AFE66864` por faltar la vía de rescate.
  Se reabrió el espacio de Xcode para reconocer el archivo nuevo. Los
  intentos en mini A17 Pro y A16 no ejecutaron pruebas por referencias de
  Xcode a clones ausentes. GREEN `6E2A5092` 113/113 en mini A20 Pro.
  Se añadieron escenarios de comprobante perdido, cancelación, respuesta
  tardía del selector y repetición de error. Diez suites `9CD0E9F3`
  190/190, Develop completo `D5B95A68` 3443/3443 sin omisiones.
  Diagnósticos limpios en 9/9 Swift. Builds para pruebas Develop `202731`
  y Production `202830` correctos en mini A20 Pro con dos avisos conocidos
  por registro del extractor de AppIntents. 1046 textos ES/EN.
- [Accesibilidad E20 y P20](../accessibility/evidence/20-7-copias.md). Se
  acercó la nueva selección al error y se adelantaron las opciones de la
  pausa. PLU-25 del equipo iOS retiene la matriz restante, el selector y
  las ayudas reales tras estabilizar el flujo y antes del primer candidato.
- POST inicial de solo lectura con huella idéntica en las 1298 rutas
  (`ccb0666f4ac58c2baf9767d1416df1c68adb75a2e82684cf4abdfa171a9ddae4`).
  El POST técnico detectó un P2 al elegir como nueva carpeta de llaves una
  descendiente de la carpeta de copias después de renombrarla. RED
  `C34C1F34`, 108/109. Ahora se contrastan también los identificadores de
  los directorios superiores accesibles, además de las rutas y la identidad
  directa. GREEN `4F7D6E9D` 1/1. No acredita ancestros ocultos por el proveedor.
  El POST accesible fue favorable con P3 por pedir otra vez un comprobante
  verificado. Se corrigió la ayuda y se inspeccionaron las seis muestras
  de los dos estados afectados. Diagnósticos 10/10 limpios. Xcode MCP en
  mini A20 Pro 27.2 simulado, `DA01ABBA` 191/191 y `8C5C9A0B` 3444/3444
  sin omisiones. Compilaciones para pruebas Develop `203708` y Production
  `203803` correctas con los mismos dos avisos por registro. 1047 textos.
  Se repitió el ensayo entre Pro y mini con tres procesos correctos.
  Segundos POST técnico y accesible favorables para demo parcial.
  P2 y P3 corregidos. Solo lectura, 1298 rutas idénticas antes y después
  (`d02efd2481c6a4fe98b0fc59be715c9ed4e4efc2392d07115b8c9343c34ab32f`).
  Xcode N/A para esta última anotación de revisión, solo documental.

Solo demo Debug-Develop con datos inventados. Si se perdió el inventario
abierto, esta ruta no reconstruye una llave ni recupera un ajuste sin copia.
Pendientes proveedor, custodia, conservación, titular, instalación limpia
real y dos iPad físicos. Sin activación, entrega Git ni cambios de Linear.
Los tres ajustes de proyecto, esquema e InfoPlist siguen fuera del alcance
y estaban presentes en las pruebas.

## 2026-12-24 · 20.7 · Inventario recuperado en el borrador

Actualización de la [PR 63](https://github.com/JFrancoG/FranAlonso/pull/63)
sobre `05d1f64`. El bloque `9d955db` permite continuar con el inventario
recuperado y verificar una copia nueva después del ajuste. Incluye la
regresión de recuperación, permisos y nombres repetidos. En `e30f428`
se incorporan la confirmación, el foco, los avisos, las vistas previas
y los textos de la interfaz en español e inglés.

Se reutilizan los resultados y las revisiones del apartado siguiente tras
comprobar la huella de las 1296 rutas del cierre local
(`2a1e8a351459f96e4cd6065a8045f3d722c38add1ab4ea50e9cd0014f16f2e03`).
Los tres ajustes previos de proyecto, esquema e InfoPlist estaban presentes
en las pruebas y quedan fuera de esta entrega. Cada bloque se comprueba por
separado con los validadores de gobernanza y localización. Xcode N/A para
la anotación documental. PLU-112, PLU-25 y la fase 20 siguen en curso.

## 2026-12-24 · 20.7 local · Continuar con el inventario en otra instalación de ensayo

[Propuesta](20-7-inventario-recuperado-propuesta.md) sobre `05d1f64` de la PR
63. PLU-112 y PLU-25 en curso. PRE técnico independiente favorable, solo
lectura, 1295 rutas idénticas antes y después (`fe82ccf1…0d50c0bb`).

- El comprobante y las dos carpetas dan acceso explícito a un inventario
  separado incluso si el contenido inicial es distinto. El mismo monitor de
  la ventana revalida el destino en memoria antes de permitir un ajuste.
  Terminar una unidad exige saldo positivo, nombre inequívoco y confirmación.
  Se guarda un movimiento en ese destino y se pide una copia inmediatamente.
  No se permite otro ajuste hasta verificar la pareja nueva. Reintentar no
  repite el movimiento. Salir detiene el ciclo y descarta la práctica.
- [Guía](20-7-guia-fran.md), [ensayo](20-6-ensayo-recuperacion.md) y
  [control](20-7-calidad-candidato.md). Air y mini simulados, tres procesos
  correctos. Apertura con saldos 2 y 9, ajuste, comprobante automático,
  nueva apertura con 2 y 8 y rechazo de la versión anterior para trabajar.
  Los archivos de prueba se retiraron. Sin desinstalar ni usar nube real.
- Xcode MCP, iPad mini A17 Pro 27.2 simulado para las pruebas permanentes.
  RED de compilación `ED01B817` por faltar la apertura y la regla de saldo.
  GREEN `21FD3CDB` 106/106. Se amplió la comprobación de permisos parciales,
  ciclo concurrente, resultado de confirmación y bloqueo de otra operación.
  Diez suites `B1A74EE8` 181/181. Diagnósticos limpios en 7/7 Swift.
  Builds para pruebas Develop `180001` y Production `180058` correctos,
  con dos avisos conocidos por registro del extractor de AppIntents.
  Develop completo `8F33EED9`, 3434/3434 sin omisiones. 1027 textos ES/EN.
- [Accesibilidad E19 y P19](../accessibility/evidence/20-7-copias.md). La
  primera captura de inventario se desplazaba a las copias al aparecer.
  Se corrigió el foco de entrada. Quedan la matriz completa y las ayudas
  reales a cargo de iOS en PLU-25 antes del primer candidato de uso real.
- POST técnico y accesible favorables para demo parcial, en solo lectura.
  1296 rutas sin cambios antes y después
  (`d811e1528a2564791e166ef8cea6df04a0fd81d6e8c8d3bc2f5f3ab7639aa663`).
  Se corrige el P3 técnico de rendimiento. Se indexan los homónimos una vez
  al abrir, dado que en la práctica solo varían cantidades. La escritura
  sigue cotejando de nuevo el saldo y el nombre en el almacén reconstruido.
  Sin cambios de presentación visible, foco, textos ni estados. Se conserva
  P19 y se repite solo la revisión técnica.
  RED `8032825B` por faltar el índice. GREEN `0FF50286` 181/181.
  Diagnósticos limpios en 7/7. Develop `180454` y Production `180550` para
  pruebas con los mismos dos avisos por registro. Xcode no pudo abrir el
  primer resultado completo por estar incompleto. Repetición Develop
  `B416DC6E` 3434/3434 sin omisiones.
  Segundo POST técnico favorable sin hallazgos, en solo lectura.
  1296 rutas idénticas antes y después
  (`7c0abbfaed16b999f17be6e7a83a59804ceaf3e49bae9b8d4ef1469a8d8033d2`).
  Xcode N/A para esta última anotación de revisión, solo documental.

Solo Debug-Develop con datos inventados. Llave de práctica sin cifrar,
carpetas elegidas de nuevo tras cerrar la app, sin copia en segundo plano
ni recuperación de caja. Pendientes custodia con Fran, proveedor, titular,
persistencia, prueba en instalación limpia real y en otro dispositivo físico.
Sin cambios live, de Linear ni entrega. Los cambios anteriores de proyecto,
esquema e InfoPlist se mantienen fuera del alcance, presentes en las pruebas.

## 2026-12-24 · 20.7 · Reanudación de copias en el borrador

Actualización de la [PR 63](https://github.com/JFrancoG/FranAlonso/pull/63)
sobre `65d06cf`. En `a7db9b4` se verifica la pareja antes de reanudar y se
cancela el intento pendiente al consultar una versión posterior. Incluye
las pruebas de regresión. En `0a576ef` se incorporan la acción de reanudar,
los avisos de la consulta, las vistas previas y los textos ES/EN.

Se reutilizan los resultados de Xcode MCP y las revisiones del apartado
siguiente tras cotejar las 1294 rutas del cierre local
(`49f370fabcbf0c3d1ded7873f3a0e3cc26d99c52aa06764be44cf774c414feaf`).
Los ajustes locales de proyecto, esquema e InfoPlist estaban presentes en
las pruebas y quedan fuera de la PR. Se comprueban gobernanza y catálogos
en una copia aislada de cada bloque. Xcode N/A para esta anotación documental.
PLU-112 y PLU-25 siguen en curso. La 20.7 y la fase 20 permanecen abiertas.

## 2026-12-24 · 20.7 local · Reanudar las copias con una versión comprobada

[Propuesta](20-7-reanudar-propuesta.md) sobre `65d06cf` de la PR 63. Demo
parcial con datos sintéticos, PLU-112 y PLU-25 en curso. PRE técnico
independiente favorable, solo lectura, mismas 1294 rutas antes y después
(`176c55ae…ead577c`).

- La consulta con comprobante y ambas carpetas permite reanudar las copias
  de forma explícita cuando coinciden los datos completos. No basta que
  coincida el saldo. Nunca se activa al arrancar. La primera comprobación y
  sus reintentos solo leen las selecciones. Se verifica de nuevo el acceso,
  el contenido y la reconstrucción en memoria. Tras aceptar la pareja, solo
  un cambio posterior genera una nueva. Se vuelven a activar los comprobantes
  por separado. [Guía](20-7-guia-fran.md), [ensayo en tres procesos](20-6-ensayo-recuperacion.md)
  y [control](20-7-calidad-candidato.md).
- Xcode MCP en iPad mini A17 Pro 27.2 simulado, salvo los dos procesos de
  origen del traslado en Air M4. RED de compilación `EE2DF629` por faltar
  la opción de reanudar. GREEN `3DAEEA76` 89/89. Con sustitución de carpetas,
  cambios de archivos, revocación y límites de permisos, `A9E6BE89` 171/171.
  Tras adelantar el aviso de diferencia, corregir la preview de fallo y cubrir
  los movimientos compensados, `EDD189FB` 172/172 en diez suites.
- Diagnósticos limpios en 8/8 Swift. Builds para pruebas Develop `142421`
  y Production `142500` con dos avisos conocidos por registro del extractor
  de AppIntents. Develop completo `FEBC4441`, 3425/3425 sin omisiones.
  ES/EN 998 entradas. De siete candidatos de estilo, seis anteriores y
  una firma nueva en vertical por su parámetro de tipo función.
- [E18 y P18](../accessibility/evidence/20-7-copias.md). El equipo iOS retomará
  PLU-25 al estabilizar el flujo con Fran y antes del candidato real. Faltan
  Inspector, ayudas, foco, teclado y pruebas físicas. Pendientes custodia,
  proveedor, titular real, última versión fiable y recuperación operativa.
  Sin Release ni activación. Proyecto, esquema e InfoPlist locales ajenos
  presentes durante las pruebas y fuera del cambio.

Primer POST en solo lectura operacional, 1294 rutas idénticas antes y después
(`55e2b79c…fdceacb`). Accesibilidad favorable para demo. Hallazgo técnico P2.
Si se abría una copia posterior mientras se esperaba la descarga o se había
pausado la reanudación, aún se podía reintentar la versión anterior.

- RED `77A0A883`, 91/93. Se reprodujeron ambos casos y el control con un
  ciclo ya confirmado pasó. Se cancela solo el intento pendiente al recibir
  la consulta posterior, sin esperar al cierre de la pantalla. Se explica
  que las copias han quedado desactivadas. GREEN `B448B0D3`, 175/175.
- Diagnósticos limpios en 9/9 Swift. Builds para pruebas Develop `143108`
  y Production `143148` con los mismos dos avisos por registro. Develop
  completo `B680D426`, 3428/3428 sin omisiones. 999 entradas ES/EN.
  Ocho candidatos de estilo, seis anteriores y dos firmas con funciones.

POST incrementales técnico y accesible favorables para demo parcial.
P2 corregido, sin hallazgos adicionales. Se comprobaron las siete muestras
adicionales de P18. Los 55 criterios conservan aplicabilidad y resultado.
Solo lectura operacional, 1294 rutas idénticas antes y después
(`e8b92082e5518996eb0d452b255fd47a8a0921b5e6439260fd31573e21e05719`).
Gobernanza, enlaces, localizaciones y espacios comprobados. Xcode N/A para
esta anotación documental. La 20.7 y la fase 20 permanecen abiertas.

## 2026-12-24 · 20.7 · Subida y búsqueda de llave en el borrador

Actualización de la [PR 63](https://github.com/JFrancoG/FranAlonso/pull/63)
sobre `f10513e`. En `3c35a72` se informa de la subida del comprobante
automático. En `bc4212f` se permite localizar la llave por carpeta a partir
del comprobante. Cada bloque incorpora sus textos, controles y pruebas.

Se reutilizan las validaciones de Xcode MCP y los dictámenes del apartado
siguiente tras cotejar las 1293 rutas del cierre local
(`61747fe08feec51d2b5eab864d5bbca8ed89d4f369445824bb74150c41d7fe09`).
Los ajustes locales de proyecto, esquema e InfoPlist estaban presentes en
las pruebas y quedan fuera de la PR. Se comprueban gobernanza y catálogos
en una copia aislada de cada bloque. Xcode N/A para la anotación documental.
PLU-112 y PLU-25 siguen en curso. La 20.7 y la fase 20 permanecen abiertas.

## 2026-12-24 · 20.7 local · Subida del comprobante y carpeta de llaves

[Propuesta](20-7-carpeta-llaves-propuesta.md) sobre `f10513e` de la PR 63.
Demo parcial con datos sintéticos. PLU-112 y PLU-25 en curso. PRE técnico
independiente favorable, solo lectura, 1293 rutas idénticas antes y después
(`3ce1fca4…d4bf464`).

- El comprobante automático informa de su propia subida tras releer el archivo.
  El aviso se aplaza durante la consulta y no se repite por cada comprobación.
  En el paso dos se mantiene la elección por archivo. Si se elige carpeta,
  solo se busca el nombre derivado del comprobante, sin listar otras llaves.
  Al abrir la copia se comprueban de nuevo la carpeta, la llave y el comprobante.
  Se conservan la autenticación y la reconstrucción aislada para consulta.
  [Guía](20-7-guia-fran.md), [ensayo Air y mini](20-6-ensayo-recuperacion.md)
  y [control](20-7-calidad-candidato.md).
- Xcode MCP en iPad mini A17 Pro 27.2 simulado, salvo origen del traslado.
  RED de compilación `8B07ECC7` por faltar el cambio de modalidad y la señal
  de subida del comprobante. GREEN `A6794560` 82/82 y `13E06E3D` 162/162.
  Se incluyen sustitución de carpeta con la misma llave, cambio de contenido,
  reintento, descarga, conflicto, renombrado, retirada y revocación.
- Tras retirar las sondas, diagnósticos sin incidencias en 9/9 Swift.
  Builds para pruebas Develop `140124` y Production `140222` con dos avisos
  conocidos del extractor de AppIntents por registro. Diez suites `D228FD8D`,
  162/162. Develop completo `FFB6BFE8`, 3415/3415 sin omisiones.
  ES/EN 993 entradas. De seis candidatos de estilo, cinco anteriores y una
  firma vertical nueva con tupla opcional de identidad y URL.
- [E17 y P17](../accessibility/evidence/20-7-copias.md). La captura interactiva
  tras el alta permite ver el aviso entero en AX 5. El equipo iOS retomará
  PLU-25 al estabilizar el flujo con Fran y antes del candidato real. Faltan
  Inspector, ayudas, foco, teclado y pruebas físicas. Pendientes custodia,
  proveedor, titular real y restauración operativa. Sin Release ni activación.
  Proyecto, esquema e InfoPlist locales ajenos presentes durante las pruebas
  y fuera del cambio.

POST técnico y de accesibilidad independientes favorables para demo parcial,
sin hallazgos nuevos. Solo lectura operacional, 1293 rutas idénticas antes y
después (`484fea8ce251aba1767892a54dc3b3c35308c25fe1b97ca9e3aa74303e572e41`).
Se revisaron las 59 capturas de P17, incluidas las ocho intermedias. Se mantienen
los resultados y la aplicabilidad de los 55 criterios conforme a ADR 0029.
Gobernanza, catálogos, enlaces y espacios comprobados. Xcode N/A para esta
anotación documental. La 20.7 y la fase 20 permanecen abiertas.

## 2026-12-24 · 20.7 · Comprobantes automáticos en el borrador

Actualización de la [PR 63](https://github.com/JFrancoG/FranAlonso/pull/63)
sobre `50a28c8`. En `d0ab01b` se automatiza el guardado del comprobante
por versión sin interrumpir una copia en curso. En `786989a` se incorporan
los controles, el foco y los avisos que distinguen una pausa de comprobantes
de una pausa de copias. Ambos bloques incluyen sus pruebas.

Se reutilizan los resultados de Xcode MCP y las revisiones del apartado siguiente
tras cotejar las 1292 rutas del cierre local
(`360a685d56d98830517c4b63fc0fdb9fd7a72a1c785c07bb8447ae4d503b4f33`).
Los ajustes locales de proyecto, esquema e InfoPlist estaban presentes durante
las pruebas y quedan fuera de la PR. Se comprueban gobernanza y catálogos
en una copia aislada de cada bloque. Xcode N/A para esta anotación documental.
PLU-112 y PLU-25 continúan en curso. La 20.7 y la fase 20 permanecen abiertas.

## 2026-12-24 · 20.7 local · Comprobantes automáticos por ventana

[Propuesta](20-7-comprobantes-automaticos-propuesta.md) sobre `50a28c8` de la PR 63.
Avance de demo con datos sintéticos, PLU-112 y PLU-25 en curso. PRE técnico
independiente favorable, solo lectura, 1292 rutas idénticas antes y después
(`42783f56…d4e121e`).

- Tercera carpeta opcional para el punto actual y los siguientes del ciclo.
  Se comprueban identidad y separación de directorios, escritura sin reemplazar
  y relectura de Check-DEMO. Ante fallo se suspende solo el complemento hasta
  que se vuelva a elegir carpeta. No se cubren retroactivamente los intervalos
  sin comprobantes. Se conserva el guardado puntual. [Guía](20-7-guia-fran.md),
  [control](20-7-calidad-candidato.md) y [dos versiones en el mini con el Air
  desconectado](20-6-ensayo-recuperacion.md).
- Xcode MCP en iPad mini A17 Pro 27.2 simulado, salvo origen del traslado.
  RED de compilación `217935D7` por faltar la selección. GREEN `7EC89B2C`
  71/71 y `FAC5414C` 150/150. RED de comportamiento `D2B523BC` 77/78.
  La cancelación de la relectura por el proveedor detenía las copias.
  Se distingue del cierre del monitor. Ahora mantiene las copias activas y
  al elegir de nuevo la carpeta comprueba el archivo escrito sin duplicarlo.
  GREEN `022BC279` 153/153. Después de ajustar el foco y cubrir la autorización
  al resolver la carpeta, 153/153 en diez suites (`217B2A52`).
- Develop completo `B3BB69A1` 3406/3406 sin omisiones. Diagnósticos limpios
  en 10/10 Swift tras reintentar el de pruebas. Builds para pruebas Develop
  `133043` y Production `133140` con dos avisos conocidos por registro del
  extractor de AppIntents. Catálogos ES/EN 981 entradas. Ocho candidatos de
  formato anteriores.
- [E16 y P16](../accessibility/evidence/20-7-copias.md). El equipo iOS retomará
  PLU-25 al estabilizar el flujo con Fran y antes del candidato real. Faltan
  Inspector, ayudas, foco, teclado y pruebas físicas. Pendientes custodia,
  proveedor, titular real y restauración operativa. Sin Release ni activación.
  Proyecto, esquema e InfoPlist locales ajenos fuera del cambio.
- Primer POST sobre 1292 rutas idénticas antes y después (`12e6062b…00d4af1`).
  Accesibilidad favorable para demo según ADR 0029, 55 criterios sin cambios
  de aplicabilidad ni resultado. Comprobar además si al fallar el alta coinciden
  la lectura del encabezado y el anuncio del mostrador. POST técnico con un P2.
  Al terminar de elegir la carpeta durante una escritura, el cambio de identificador
  del monitor podía cancelar la tarea de copia antes de guardar su llave.
- RED `D23A10DC` 78/80 con la operación suspendida, tanto si terminaba bien
  como si fallaba. Se conserva la tarea en vuelo y solo se despierta el monitor
  si estaba en espera. GREEN `12DDB6FE` 155/155 con los dos casos. Diagnósticos
  limpios en 10/10 Swift. Sin cambios en controles, localización, avisos ni foco.
  Builds para pruebas Develop `133633` y Production `133715` con los mismos
  dos avisos de AppIntents por registro. Develop completo `D8ABF2BF` 3408/3408
  sin fallos ni omisiones.

POST técnico incremental favorable para demo. P2 corregido, sin hallazgos
adicionales. Solo lectura operacional, 1292 rutas idénticas antes y después
(`de65df3c2cfae402895a52e0ebb6170cb9b06138ccb0bd1e065dc905839bb770`).
Se conserva el dictamen accesible al no cambiar la interfaz ni los avisos.
Gobernanza, enlaces, localizaciones y espacios comprobados. Xcode N/A para
esta anotación documental. La 20.7 y la fase 20 permanecen abiertas.

## 2026-12-24 · 20.7 · Comprobante y restauración en el borrador

Actualización de la [PR 63](https://github.com/JFrancoG/FranAlonso/pull/63)
sobre `8e1c74d`. El guardado del comprobante de una pareja automática se
incorpora en `1af8087` y la consulta de la versión esperada en `92a271f`.
Cada bloque incluye sus pruebas, controles accesibles y textos ES/EN.

Se reutilizan las validaciones de Xcode MCP y las revisiones del apartado
siguiente tras cotejar las 1291 rutas del cierre local
(`af82e9c437c660b0af33c23e37aa02912a28a43752966a94c61c5b367f5040fc`).
Los ajustes locales de proyecto, esquema e InfoPlist estaban presentes durante
las pruebas y quedan fuera de la PR. Se comprueban gobernanza y catálogos
en una copia aislada de cada bloque. Xcode N/A para la anotación documental.
Siguen abiertas 20.7 y la fase 20. PLU-112 y PLU-25 continúan en curso.

## 2026-12-24 · 20.7 local · Comprobante de una copia automática

[Propuesta](20-7-comprobante-propuesta.md) sobre `8e1c74d` de la PR 63.
Avance de demo con datos sintéticos. PLU-112 y PLU-25 en curso, sin cambiar
estados ni entrega. PRE técnico independiente favorable, solo lectura y
1291 rutas idénticas antes y después (`3f42d9dc…f8145c3`).

- El ciclo conserva el identificador de la pareja reconstruida. A petición,
  guarda en una tercera carpeta un comprobante acotado y lo relee. La fecha
  y referencia se refieren al punto elegido. Si ya hay otro al volver del
  selector se exige volver al panel. El comprobante se renueva manualmente.
- La vía opcional exige comprobante independiente, llave y carpeta o archivo.
  Verifica el identificador completo y la huella de la copia cifrada antes
  de la reconstrucción en memoria. Si cambia un archivo previo se reinicia
  sin pasar a la consulta normal. No demuestra vigencia global ni detecta
  sustitución conjunta. [Ensayo Air y mini](20-6-ensayo-recuperacion.md),
  [guía](20-7-guia-fran.md) y [control de entrega](20-7-calidad-candidato.md).
- Xcode MCP en iPad mini A17 Pro 27.2 simulado, salvo el origen del traslado.
  RED de compilación `93A3D317` por faltar las intenciones y pasos nuevos.
  GREEN `F4374ADE` 61/61, después `5BCFA22F` 143/143. Ampliado a 145/145
  en diez suites (`22036ED5`), incluido el reintento tras una descarga con
  comprobante perdido o en conflicto. Diagnósticos limpios en 10/10 Swift.
  Develop completo `7AEF8F9E` 3398/3398. Builds para pruebas Develop `124325`
  y Production `124405` con dos avisos conocidos por registro de extracción de
  metadatos de AppIntents sin dependencia del framework.
  Catálogos ES/EN 970 entradas. Cinco candidatos de formato anteriores.
- [E15 y P15](../accessibility/evidence/20-7-copias.md). 44 muestras vigentes.
  Ajuste de guardado para ver la acción completa en AX 5. PLU-25 queda a cargo
  de iOS al estabilizar el flujo con Fran y antes del candidato real. Faltan
  Inspector, ayudas, foco, teclado y pruebas físicas. Pendientes custodia,
  proveedor, titular real y restauración operativa. Sin Release ni activación.
  Proyecto, esquema e InfoPlist locales ajenos fuera del cambio.

POST técnico y de accesibilidad independientes favorables para demo parcial,
sin hallazgos. Solo lectura operacional, 1291 rutas idénticas antes y después
(`9a24f0442ab1a09af1e1f45c0caada86bb185bbcc64e6f7a8d3ffb7036a3e6f3`).
Los 55 criterios mantienen aplicabilidad y resultado. Gobernanza, enlaces,
catálogos y espacios comprobados. Xcode N/A para esta anotación documental.
Siguen abiertas la subfase 20.7 y la fase 20.

## 2026-12-24 · 20.7 · Estado de la llave y consulta por archivo en el borrador

Actualización de la [PR 63](https://github.com/JFrancoG/FranAlonso/pull/63)
sobre `6d366f0`. En `ad26338` se muestran por separado las señales de subida de
la copia y la llave de ensayo. En `3284bee` se permite elegir una copia renombrada
desde la búsqueda por llave. La [guía](20-7-guia-fran.md) y el
[ensayo](20-6-ensayo-recuperacion.md) detallan la comprobación en otro dispositivo.

Se reutilizan los resultados de Xcode MCP y las revisiones del registro siguiente
tras cotejar las 1290 rutas del cierre local
(`3fbcfdbe91fe56f343ae104e60540b47b8ac00f0369e16f6a9af544395ec0f53`).
Se validan gobernanza y catálogos sobre una copia aislada de cada bloque. Los
ajustes locales de proyecto, esquema e InfoPlist quedan fuera de la PR. Xcode N/A
para esta anotación documental. PLU-112 y PLU-25 siguen en curso según Linear.
La 20.7 y la fase 20 permanecen abiertas.

## 2026-12-24 · 20.7 local · Copia y llave por separado y consulta por archivo

[PLU-112](https://linear.app/plusprojects/issue/PLU-112) y
[PLU-25](https://linear.app/plusprojects/issue/PLU-25) en curso según Linear.
[Propuesta](20-7-llave-externa-propuesta.md) sobre `6d366f0` de la PR 63.
PRE independiente favorable. Huella idéntica en las 1290 rutas antes y después
`6ad3fa0f5c688c086b91b54144e02c2b9e0cff571ab307ecf1eac25196a37e67`.
Proyecto, esquema e InfoPlist locales presentes durante la validación y sin editar.

- Debug-Develop. Se leen metadatos de la llave dentro de su segunda lectura
  coordinada. En cada verificación se actualizan por separado las señales de la
  copia y de la llave sin otras escrituras. Con la llave elegida se puede cambiar
  entre carpeta y archivo conservando los controles de sesión, acceso y contenido.
  No se enumeran archivos ni se usa el nombre para autenticar la selección.
- Swift Testing con Xcode MCP. RED `014C9AFB`, dos fallos entre 49 casos. No se
  consultaba la señal de la llave ni se podía abrir un archivo renombrado desde
  la búsqueda. GREEN `B60030DA` 59/59 con cancelación, sustitución, revocación y
  cambio de modalidad durante una descarga. Después se amplió la prueba de
  avisos para retirar la señal de subida de la llave tras recibirla.
- [Ensayo entre simuladores](20-6-ensayo-recuperacion.md) con estados de iCloud
  y autorización inyectados. 53/53 con sonda temporal en Air M4 de 13 pulgadas
  (`15C3BAD9`) y 53/53 en mini A17 Pro (`D51C2C72`), ambos con 27.2.
  Se conservó una pareja, se cambió el nombre de la copia en el Mac y se abrió
  desde la consulta por llave y archivo. Destino sin cambios. Sonda retirada,
  huella del test restituida y archivos sintéticos eliminados.
- Xcode MCP en mini A17 Pro 27.2 simulado, 10/10 Swift sin diagnósticos.
  Builds para pruebas Develop `115922` y Production `120019` correctas. En cada
  registro solo los dos avisos conocidos del extractor de AppIntents sin dependencia.
  Diez suites `2B56E7DB` 134/134 y Develop completo `5DD375C9` 3387/3387.
  Ajustado el texto ES para ver Detener completo en AX 5. Con el catálogo final,
  nuevos builds Develop `120718` y Production `120817` con los mismos dos avisos
  por registro, 134/134 (`143B1B38`) y 3387/3387 (`A2EEC944`).
  947 entradas ES/EN. Estilo auditado con cinco candidatos multilínea preexistentes.
- [Guía](20-7-guia-fran.md) y [control de entrega](20-7-calidad-candidato.md) actualizados.
  [E14 y P14](../accessibility/evidence/20-7-copias.md) cubren la separación de señales,
  aviso conjunto y cambio de modalidad. Equipo iOS en PLU-25 al estabilizar con Fran
  y antes del candidato real. Pendientes Inspector, ayudas, foco, anuncios y dispositivo.

POST técnico y de accesibilidad independientes favorables para demo parcial,
sin hallazgos. Solo lectura operacional, 1290 rutas con la misma huella antes
y después de las revisiones
`f7bf15507f6ce5b895822ecc099c2646b1812a1c8299f81582c5e15214105b4f`.
45 previews vigentes y 55 criterios con el resultado previo. En AX 5 se ven
las dos señales y las acciones Comprobar y Detener. La ayuda y el comprobante
pueden requerir desplazamiento. Gobernanza, catálogos y diff comprobados.
Xcode N/A para esta anotación documental.

20.7 y fase 20 abiertas. La llave de ensayo se guarda en claro y requiere protección
separada. La app no inicia subidas. Las señales no acreditan custodia ni acceso desde
otro iPad. Sin activación, entrega ni cambios en Linear. Quedan la decisión de custodia
con Fran, permisos reales, titular verificado y recuperación operativa.

## 2026-12-24 · 20.7 · Relectura en el borrador

Actualización de la [PR 63](https://github.com/JFrancoG/FranAlonso/pull/63)
sobre `0c1e26c`. En `6c0d4d2` la comprobación automática detecta si cambia la
llave al leer la copia y permite verificar la pareja pendiente sin duplicarla.
En `3be7e06` ambas vías de consulta vuelven a comprobar la primera selección
y guían al usuario hasta el archivo que debe elegir de nuevo.

Se reutilizan Xcode MCP y las revisiones del registro siguiente tras cotejar las
1289 rutas del cierre local (`21496b4e0802e8db5d80003a1f83ae2c3b820175b6037c3aef95becbc0756447`).
Los ajustes locales de proyecto, esquema e InfoPlist quedan fuera de la PR.
Gobernanza y catálogos se validan en una copia aislada de cada bloque.
Xcode N/A para esta anotación documental. PLU-112 y PLU-25 siguen en curso
según consulta en Linear. La 20.7 y la fase 20 continúan abiertas.

## 2026-12-24 · 20.7 local · Relectura al reunir la copia y la llave

[PLU-112](https://linear.app/plusprojects/issue/PLU-112) y
[PLU-25](https://linear.app/plusprojects/issue/PLU-25) en curso según consulta.
[Propuesta](20-7-relectura-propuesta.md) sobre `0c1e26c` de la PR 63.
PRE independiente favorable. Huella idéntica en las 1289 rutas antes y después
`06a75ff8b4dc47a98049e37c409e360986cf1846aa55856d2aa28564d7435f62`.
Se mantienen los cambios previos del proyecto, esquema e InfoPlist sin editarlos.

- Solo demo Debug-Develop. Se vuelve a leer el primer archivo tras el segundo,
  incluso al reintentar en la carpeta. Entre pasos quedan URL efímera y huella
  SHA-256, además del identificador si se busca por llave. Sin conservar la llave
  abierta ni la copia en el selector. Si cambia o falta el primer archivo se pide
  elegirlo de nuevo y se descarta la referencia. Si falla solo el segundo se
  conserva el paso. La automática comprueba la llave antes y después de leer
  la copia, valida la carpeta y mantiene el último comprobante ante cambios.
  Comprobaciones puntuales, sin exclusividad entre proveedores.
- Swift Testing con Xcode MCP. RED `E17F3D96` con seis casos válidos de consulta,
  retirada, sustitución y reintento con descarga o conflicto. El séptimo usaba
  una captura fija y no llegaba a escribir la segunda pareja. Corregido el doble,
  RED `D2D3C163` con la lectura automática anterior ante bytes distintos de la
  misma llave y punto. GREEN `43D861EB` 129/129 en diez suites con dos casos
  adicionales de revocación durante la relectura, con y sin conflicto.
- [Traslado](20-6-ensayo-recuperacion.md) con archivos privados del Mac.
  48/48 con sonda temporal en Air M4 de 13 pulgadas (`2F24EF1E`) y 48/48
  en mini A17 Pro (`BC0FFEEF`), ambos simulados con 27.2. En las dos vías,
  bloqueo al retirar el primer archivo y consulta tras reelegir, sin cambiar
  el inventario del receptor. Sonda retirada, huella del test restituida
  y archivos sintéticos eliminados antes de la validación del código final.
- Xcode MCP en mini A17 Pro 27.2 simulado, 8/8 Swift sin diagnósticos.
  Builds para pruebas Develop `112209` y Production `112302` correctas. En cada
  registro solo los dos avisos conocidos de extracción de metadatos de AppIntents
  sin dependencia. Develop completo `08FC84EC` 3382/3382. Estilo auditado en ocho
  Swift, cuatro candidatos multilínea preexistentes. 938 entradas ES/EN.
- [Guía de Fran](20-7-guia-fran.md) y [control de entrega](20-7-calidad-candidato.md)
  actualizados. [E13 y P13](../accessibility/evidence/20-7-copias.md) distinguen
  el archivo que requiere atención. Se prioriza el foco del aviso al cambiar
  de paso. Equipo iOS en PLU-25 tras estabilizar con Fran y antes del candidato
  real. Pendientes Inspector, ayudas, foco, anuncios y dispositivo.

POST independientes en solo lectura operacional, 1289 rutas con huella idéntica
antes y después de cada revisión. Accesibilidad favorable para demo parcial,
27 previews y 55 criterios con el resultado previo. En el primer POST técnico,
P3 por formato de la firma de `recheck`. Huella de ambos dictámenes
`699c8156246e9bfe52fa82998684e5aa8642ce873d733be2721a85fa24391766`.

Solo se ajustaron los saltos de línea de esa firma en Data. Se reprodujo
la huella anterior invirtiendo el formato en memoria. Xcode MCP sin diagnósticos
en el archivo, 129/129 (`383C6CC4`), builds de pruebas Develop `112834` y
Production `112932` correctas con los mismos dos avisos por registro.
P3 resuelto y POST técnico incremental favorable para demo parcial sobre
`546fd1e097c6b448c22a2fb99abe86f627adc0e7857df07a6a4e9e950c1c139f`.
Se conserva la evidencia anterior de UI y suite completa. Gobernanza, catálogos
y diff comprobados. Xcode N/A para esta anotación documental.

20.7 y fase 20 abiertas. La consulta en memoria no activa el mostrador restaurado.
Sin proveedor real ni copias en segundo plano. Pendientes custodia con Fran, titular
verificado, acceso independiente y recuperación operativa en otro iPad. Sin activación,
publicación ni cambios en Linear.

## 2026-12-24 · 20.7 · Cotejo de pagos en el borrador

Actualización de la [PR 63](https://github.com/JFrancoG/FranAlonso/pull/63)
sobre `280b1cd`. En `80a319c` las consultas local y externa distinguen los pagos
de las solicitudes de documento. En `1f3dbb4` la copia automática incorpora al
comprobante los recuentos de la reconstrucción verificada. Si falla el siguiente
intento, conserva las cifras del último éxito. La [guía](20-7-guia-fran.md)
y el [ensayo](20-6-ensayo-recuperacion.md) explican cómo cotejarlas en otro iPad.

Se reutilizan los resultados de Xcode y las auditorías del registro siguiente.
Se comprobaron las huellas de las 1288 rutas del dictamen y del cierre local.
Los ajustes locales de nombre y lanzamiento presentes en Xcode quedan fuera de
la PR. Se verifican gobernanza y localización en una copia aislada de cada bloque.
Xcode N/A para esta anotación documental. La 20.7, PLU-112 y PLU-25 siguen abiertas.

## 2026-12-24 · 20.7 local · Pagos y solicitudes de la copia verificada

[PLU-112](https://linear.app/plusprojects/issue/PLU-112) y
[PLU-25](https://linear.app/plusprojects/issue/PLU-25) en curso, cotejados con Linear.
[Propuesta](20-7-cotejo-propuesta.md) sobre `280b1cd` de la PR 63. PRE independiente
favorable en 1287 rutas, huella idéntica antes y después
`ecaaf66385f1014f1421011ba8c4a49c8aa829019cb6ecd3a535b3cbc8d355a6`.
Proyecto, esquema e InfoPlist locales presentes durante la validación y sin editar.

- Debug-Develop. Se distingue cada venta pagada sin cerrar con o sin solicitud
  y cada entrega pendiente según le falte número, PDF o acuse. Una venta anulada
  conserva su pago registrado. No se infieren ingresos ni el estado de un servicio.
  La automática recoge solo cifras del ensayo de reconstrucción tras cotejar de
  nuevo el origen. En pausa se mantiene el último comprobante. Mismo desglose al
  consultar la copia temporal y al abrir archivos en un destino aislado.
- Swift Testing con Xcode MCP. RED por ausencia del desglose en
  `GetBuildLog/977A08C3-D8C2-4918-88F0-4967A56D821C.txt`. Se completaron tres
  claves del catálogo y se sustituyó una captura mutable de ensayo por el fallo
  en la tercera reconstrucción. GREEN 57/57 en
  `RunSomeTests/6A82D9B2-5F0B-4C18-99AB-936C4481FF03.txt`. Para el resumen
  vacío y la venta anulada, RED por falta de isEmpty en
  `GetBuildLog/AF811E5A-559B-4440-8EF2-69F6DED9C45F.txt` y GREEN 58/58 en
  `RunSomeTests/5C974860-72EC-445F-A56F-3AEF911792AE.txt`.
- [Cotejo entre simuladores 27.2](20-6-ensayo-recuperacion.md) con dos parejas
  creadas en carpetas privadas del Mac, respuesta de subida perdida en un doble
  y dos vías de consulta. 4/4 con la sonda en cada destino. Air M4
  `B7954F46-3480-4215-9EA8-734348DD110F.txt` y mini A17 Pro
  `9F8992FA-CB59-4A08-9549-7B2A7ECE43A4.txt`. Sonda retirada por hash y
  archivos de prueba eliminados. Posteriormente se compactó la vista sin pagos.
- Ocho Swift sin diagnósticos en mini simulado 27.2. Compilación para pruebas
  Develop y Production en `20261224-105506` y `20261224-105600`. Dos avisos del
  extractor de AppIntents por registro, sin avisos Swift ni Clang.
  120/120 en `RunSomeTests/EDD2E5D6-B6AF-4C65-A97E-11199932781E.txt`.
  Develop 3373/3373 en `RunAllTests/11B4483F-883E-4F78-857A-5869614EEA21.txt`.
- [Guía de Fran](20-7-guia-fran.md), [matriz E12 y P12](../accessibility/evidence/20-7-copias.md)
  y [calidad](20-7-calidad-candidato.md). 20 muestras vigentes. 931 entradas ES/EN.
  La 20.7 sigue abierta. Pendientes ayudas y recorrido físico, titular, custodia,
  proveedor, vigencia de la versión, restauración operativa y Release. Sin cambios
  de formato ni esquema, sin activar servicios ni reanudar operaciones.

POST independientes técnico y de accesibilidad favorables para la demo parcial,
sin hallazgos. Huella idéntica en las 1288 rutas antes y después de las revisiones,
`eef50fb7fc53c459ac63f8d5d0d913cc80f26551f7312f0b98e996557a643350`.
Gobernanza, enlaces, localización y diff correctos. Xcode N/A para esta anotación
documental. PLU-25 sigue a cargo del equipo iOS al estabilizar el flujo con Fran
y antes del primer candidato de uso real.

## 2026-12-24 · 20.7 · Carpetas separadas y conflictos en el borrador

Actualización de la [PR 63](https://github.com/JFrancoG/FranAlonso/pull/63)
sobre `4e5c5e1`. En `176ddf5` la exportación manual rechaza carpetas anidadas
y comprueba de nuevo la carpeta de la copia antes de guardar la llave. En
`185134f` la automatización espera una descarga activa durante un máximo de
dos comprobaciones adicionales y distingue un conflicto en la copia o la llave.
El receptor conserva la consulta aislada. Se actualizan [la guía](20-7-guia-fran.md)
y [la evidencia de accesibilidad](../accessibility/evidence/20-7-copias.md).

Se reutilizan las pruebas y dictámenes del registro local siguiente.
El árbol de 1286 rutas coincidía con el cierre documentado antes de separar los commits.
Los cambios locales de nombre y lanzamiento presentes en Xcode quedan fuera de la PR.
Gobernanza y localización se validan en una copia aislada de cada bloque. Xcode N/A
para el registro documental. PLU-112, PLU-25 y la 20.7 siguen abiertos.

## 2026-12-24 · 20.7 local · Espera de descarga y conflicto de versiones

[PLU-112](https://linear.app/plusprojects/issue/PLU-112) y
[PLU-25](https://linear.app/plusprojects/issue/PLU-25) en curso, cotejados con Linear.
[Propuesta](20-7-espera-propuesta.md) sobre `4e5c5e1`. PRE independiente favorable,
1286 rutas antes y después, SHA-256
`3fd67d5688b020c575e76b1516e038934d4ea09f0dd38c63c5ab3e62e0e38d4d`.
Proyecto, esquema e InfoPlist locales presentes durante las pruebas y sin editar.

- Debug-Develop. Se permiten dos comprobaciones adicionales en primer plano ante
  una descarga iCloud activa sin fallo y con ausencia explícita de conflicto.
  La espera sobrevive a reanudaciones sin renovar el límite. Se conserva la última
  verificación. Si se detecta conflicto al iniciar o terminar la lectura, se frena
  la automatización y se bloquea la consulta afectada. La exportación manual
  comprueba también subcarpetas y vuelve a verificar la carpeta inicial.
- Swift Testing con Xcode MCP. RED 6 de 42 en
  `RunSomeTests/6D50C31B-60B6-4595-B9CF-1B2D901EA1F3.txt`, GREEN 42/42 en
  `3F9C8FE3-C3CF-44FA-9171-3950FF73AC0C.txt` y 45/45 al ampliar controles en
  `9464A5AF-C14C-444F-BB1B-77E9C7169C5D.txt`.
- [Ensayo entre simuladores](20-6-ensayo-recuperacion.md). El filtro individual
  no reconoció la sonda nueva. Se separaron dos lecturas que podían lanzar error
  en una macro y se ejecutó la suite con la sonda, 39/39 en cada destino.
  Air M4 `4C813C6D-1BA5-449C-A069-33EAC0296864.txt` y mini A17 Pro
  `70146C08-AE71-4BA3-95E3-7BC4AE30B2A6.txt`. Restaurado el fichero de pruebas
  por hash y retirados los datos temporales de las dos carpetas del Mac.
- Candidato local en mini 27.2. Diez Swift sin diagnósticos. Build para pruebas
  Develop y Production, registros `20261224-103004` y `20261224-103100`.
  Dos avisos conocidos por registro de appintentsmetadataprocessor por ausencia
  de AppIntents, sin avisos Swift ni Clang. 118/118 en
  `RunSomeTests/D4159CE5-5D76-47CB-A31F-E62D45285621.txt`.
  Develop 3371/3371 en `RunAllTests/2548F5D1-E0E8-4250-9E81-19B51A5B9D75.txt`.
- [Guía](20-7-guia-fran.md), [matriz E11 y P11](../accessibility/evidence/20-7-copias.md)
  y [calidad](20-7-calidad-candidato.md). 19 muestras vigentes, 918 entradas ES/EN.
  La 20.7 sigue abierta. Pendientes ayudas y recorrido físico en el iPad de Fran,
  custodia, proveedor externo real, vigencia, restauración operativa y Release.
  Sin cambio de estado en Linear, Git remoto ni activación.

POST independientes en 1286 rutas, huellas idénticas antes y después de cada revisión.
Accesibilidad favorable para la demo y un hallazgo técnico de formato en cuatro
`if` sobre `a0c8ecffebd4b4f4ee830ad90ca8d01f52042f3ef92faaa7baf624affa66d073`.
Tras ajustar solo saltos y sangría, POST técnico favorable sobre
`bd88f40525abd5d16d5831ea5f98d92890b51c03cafd667f3956a645cb8cdb5a`.
Sin cambio de interfaz ni comportamiento. Se conservan P11 y el dictamen accesible.
Repetidos los diez diagnósticos sin incidencias y las dos compilaciones para pruebas
(`20261224-103425` y `20261224-103516`, mismos dos avisos por registro).
118/118 en `RunSomeTests/C143E578-BD6A-4683-B20B-927FC2653CF8.txt` y
3371/3371 en `RunAllTests/DE379B31-9819-4692-9C3B-5EC9ED4D521D.txt`.
Gobernanza, enlaces, localización y diff correctos. Xcode N/A para esta anotación documental.

## 2026-12-24 · 20.7 · Reconstrucción y aviso de copia anterior en el borrador

Actualización de la [PR 63](https://github.com/JFrancoG/FranAlonso/pull/63) sobre
`1da8022`. El commit `603a328` prueba la reconstrucción en memoria antes de confirmar
una pareja automática y adelanta las acciones de comprobación y parada. El commit
`2dfc1ea` avisa al consultar una copia anterior y facilita volver a elegir el archivo
tras un error. Cada bloque incorpora sus pruebas. El tercero reúne la [guía](20-7-guia-fran.md),
el [ensayo](20-6-ensayo-recuperacion.md) y la [matriz](../accessibility/evidence/20-7-copias.md).

Se reprodujo la huella de las 1285 rutas de la revisión independiente al descontar
el registro del dictamen y, tras los dos commits funcionales, sus entradas del historial
de cambios. Se reutilizan las validaciones locales de Xcode que figuran a continuación,
incluidas 109 pruebas específicas y 3362 de regresión. La ejecución local incluía los
tres ajustes de nombre y lanzamiento de la demo que quedan fuera de la PR. Se comprueban
gobernanza, localización y diff en cada bloque. Xcode N/A para el registro documental.
PLU-112, PLU-25, la 20.7 y la fase 20 siguen abiertos. Sin distribución ni activación real.

## 2026-12-24 · 20.7 local · Reconstrucción automática y consulta anterior

[PLU-112](https://linear.app/plusprojects/issue/PLU-112) y
[PLU-25](https://linear.app/plusprojects/issue/PLU-25) en curso. Ampliación local sobre
`1da8022` de la PR 63. [Propuesta](20-7-reconstruccion-automatica-propuesta.md),
[ensayo de dos versiones](20-6-ensayo-recuperacion.md), [guía](20-7-guia-fran.md) y
[matriz de copias](../accessibility/evidence/20-7-copias.md). La validación incorpora
los tres cambios locales de proyecto, esquema e InfoPlist, sin editarlos.

- PRE técnico independiente favorable, 1285 rutas idénticas antes y después,
  `0c0989530505e77aeff85cbe18966d22698a40cbbcae1802cbde2a41a7d3f4d9`.
- En Debug-Develop, antes de confirmar una pareja nueva o pendiente se reconstruye
  el archivo reabierto en un destino SwiftData vacío en memoria, igual que en el
  receptor. Se verifica la igualdad completa tras guardar y releer y se vuelve
  a comprobar el origen. Una reconstrucción fallida conserva el último comprobante
  correcto y la pareja pendiente. Un ciclo sin cambios relee y autentica los archivos
  sin repetir la reconstrucción. Se mantienen los límites de la demo en primer plano.
- En la consulta externa se avisa en el encabezado si ya se vio en esa ventana una
  fecha posterior. Se conserva solo la mayor fecha de consulta correcta, en memoria.
  Ambas vías admiten versiones anteriores. Sin índice global ni selección por fecha.
- Swift Testing con Xcode MCP. RED por aceptación sin reconstruir y por revocación en
  `RunSomeTests/9D926917-EAB4-41E7-8FDA-CAC4AC648D4D.txt`. GREEN 28/28 con los dos
  cierres de facturación en `RunSomeTests/35AB9397-6CDF-43A1-B261-77E6311A6A8F.txt`.
  RED por estados de antigüedad y pausa ausentes en
  `GetBuildLog/6DEB6B64-E08E-4661-87D9-F3210179BD75.txt`. GREEN 75/75 en
  `RunSomeTests/33487557-BF48-4E80-BE4E-190DDA8E52AE.txt`.
- La primera compilación del ensayo temporal rechazó una captura mutable. El estado
  de prueba pasó a un objeto aislado al actor principal. Origen 1/1 en Air M4,
  receptor 1/1 en dos ejecuciones en mini A17 Pro, ambos simulados con 27.2.
  Dos versiones con ticket y factura, dos órdenes de selección y vuelta a la posterior.
  Retirada verificada por huella del archivo de tests y ausencia de la carpeta de ensayo.
- E10 y P10, 39 vistas previas vigentes. En AX 5 se ven Comprobar y Detener
  antes de las fechas. Tras un error se adelanta la elección de archivo. Mensajes
  de conflicto, descarga y reconstrucción diferenciados. Se conservan las comprobaciones
  pendientes de PLU-25 para el equipo iOS tras estabilizar los flujos y antes del
  primer candidato de uso real, incluidas ayudas, foco, barra, contraste y multitarea.

Xcode MCP, Swift 6 estricto, iPad mini A17 Pro 27.2 simulado. Nueve archivos Swift
sin diagnósticos. Compilación para pruebas en Develop y Production con
`BuildProject-Log-20261224-095939.txt` y `BuildProject-Log-20261224-100031.txt`.
Sin avisos Swift. En cada registro aparecen los dos avisos conocidos por omitir
la extracción de AppIntents al no enlazar ese framework. Diez suites específicas
109/109 en `RunSomeTests/EF5EE64E-101C-4CCD-BC83-21144C9E188F.txt` y regresión
Develop 3362/3362 sin omisiones en `RunAllTests/144F420F-E61F-4F08-8B2B-F7345C04B2C4.txt`.
915 entradas ES/EN. Gobernanza, enlaces, diff y rutas sensibles revisados.
Xcode N/A para el registro documental posterior, sin cambios de código ni configuración.

Siguen abiertas la 20.7 y la fase 20. Falta la decisión de custodia con Fran,
proveedor y conservación, comprobar la versión fiable y el titular en destino,
dos dispositivos físicos y la recuperación para seguir trabajando. La llave
sintética de ensayo se guarda sin cifrar. Consulta aislada, sin servicios reales,
emisión, distribución ni publicación de este avance.

POST independientes técnico y de accesibilidad favorables al avance de demo,
sin hallazgos. Huella idéntica antes y después en las 1285 rutas,
`c4140e141d89728267f7481d586a418db2a2e167ac39f4fa0bd88f815c187da8`.
Los tres candidatos de estilo son previos al cambio. Solo se añade después este
registro documental. La revisión de las 39 capturas mantiene pendiente la validación
integral en PLU-25.

## 2026-12-24 · 20.7 · Reintentos en el borrador

Actualización de la [PR 63](https://github.com/JFrancoG/FranAlonso/pull/63) sobre
`48329b9`. El bloque `ac6826a` verifica la pareja pendiente en origen. El bloque
`e5f4763` permite reintentar en la carpeta elegida en destino y distingue en ES/EN
la descarga de un conflicto. Cada bloque incluye sus pruebas. El tercero reúne la
[guía](20-7-guia-fran.md), el [ensayo](20-6-ensayo-recuperacion.md) y las evidencias.

Se reprodujo la huella de las 1284 rutas del POST incremental al descontar el
registro documental de ese dictamen. Se reutilizan las validaciones locales de
Xcode descritas a continuación, incluidas 104 pruebas específicas y 3357 de
regresión. Quedan fuera del envío los tres cambios locales de nombre y lanzamiento
de la demo presentes en esa ejecución. Gobernanza, localización y diff por bloque.
Xcode N/A para esta actualización documental y el historial de cambios.

La PR sigue en borrador. PLU-112 y PLU-25 permanecen en curso. Siguen abiertas
la 20.7 y la fase 20. Sin distribución ni activación de servicios.

## 2026-12-23 y 24 · 20.7 local · Reintento de verificación y consulta

[PLU-112](https://linear.app/plusprojects/issue/PLU-112) y
[PLU-25](https://linear.app/plusprojects/issue/PLU-25) en curso. Avance local de demo
sobre `48329b9` de la PR 63. [Propuesta](20-7-reintento-de-pareja-propuesta.md),
[ensayo](20-6-ensayo-recuperacion.md), [guía](20-7-guia-fran.md) y
[matriz](../accessibility/evidence/20-7-copias.md). Se mantienen sin editar tres cambios
locales de proyecto, esquema e InfoPlist que intervienen en la validación.

- PRE técnico independiente favorable, 1284 rutas idénticas antes y después,
  `5ed7adb10c69da4257495473ccdc306960fa5ea5cd427ce0cbe4a2f3c0cfcda8`.
  Se incluyó la vuelta al saldo inicial con una copia pendiente sustituida.
- En la misma ventana de Debug-Develop, tras escribir ambos archivos se retienen
  en memoria identificador, huella y comprobante provisional. Se comprueba la última
  pareja verificada y luego la pendiente, incluso al volver al inventario anterior.
  Un fallo conserva el comprobante válido. Si el origen coincide y la reapertura
  completa tiene éxito se aprovecha la pareja existente. Si varía, se comprueba
  si sirve la anterior antes de generar otra. No se eliminan archivos ni se completan
  escrituras parciales. Detener descarta el seguimiento de la pareja pendiente.
- En la consulta por llave se muestra una pista provisional de ocho caracteres. Tras
  un fallo de descarga al consultar la carpeta, se puede reintentar sin selector.
  Solo durante ese paso se reutiliza la URL en memoria, con nuevo acceso acotado y
  todas las comprobaciones. Se puede corregir la carpeta o cancelar.
- Swift Testing con Xcode MCP 27.3. RED por duplicados y sustitución en
  `RunSomeTests/5FB858CA-3C09-4256-8FAE-F2A18E876D1D.txt`. Tras corregirlos, RED
  por falta de referencia de la llave renombrada en
  `RunSomeTests/ACD09A99-8F3E-4DBE-9314-205887CC8D3C.txt`. GREEN 23/23 en
  `RunSomeTests/B6F02D5A-CA8D-4A94-9A63-A9A59C551A3B.txt`. Prueba temporal de
  dos versiones sobre el Mac con bloqueo de descarga inyectado. 1/1 en cada extremo,
  origen Air M4 y destino mini A17 Pro simulados, 27.2. Retirada verificada.
- E9 y P9. Once previews finales, incluida la corrección del orden tras un error
  de carpeta en AX 5. El equipo iOS retomará PLU-25 tras estabilizar el flujo y
  antes del primer candidato de uso real. Pendientes ayudas, foco, barra, áreas
  táctiles, desplazamiento y contraste integral en iPad físico.
- 20.7 y la fase 20 siguen abiertas. La automatización requiere primer plano.
  Llave de práctica sin cifrar y reconstrucción aislada para consulta. Faltan
  custodia acordada con Fran, proveedor, conservación, titular verificado, versión
  fiable y restauración operativa con el origen desconectado en dos iPad físicos.
  Sin publicación, activación de servicios ni datos reales.

Xcode MCP 27.3, Swift 6 estricto, iPad mini A17 Pro 27.2 simulado. Diagnósticos limpios
en los seis Swift. 103/103 pruebas específicas de diez suites en
`RunSomeTests/FC3F9117-A101-458A-9055-37839344E28F.txt`.
Compilación para pruebas correcta con Develop y Production en
`BuildProject-Log-20261223-235813.txt` y `BuildProject-Log-20261223-235907.txt`.
Sin avisos Swift. En cada registro figuran dos avisos conocidos por omitir la extracción
de metadatos de AppIntents al no enlazar ese framework. Regresión completa Develop
3356/3356, sin omisiones en `RunAllTests/A291A495-22C2-4855-846E-6C058E595B3D.txt`.
912 entradas ES/EN. Gobernanza, enlaces y diff revisados. Xcode N/A para las notas
posteriores a las pruebas, sin cambios de código ni configuración.

POST técnico inicial favorable para demo. POST de accesibilidad con dos hallazgos.
Ambas revisiones independientes, 1284 rutas idénticas antes y después,
`00416e5e272d6f12bd64d13f74cef7db2bc07cdedf5801704a4c98a925a16a2b`.
El mensaje ES/EN distingue esperar la descarga de detenerse y conservar las versiones
ante conflicto. Al elegir se limpia el error previo salvo si permite recuperar la
carpeta al cancelar. RED al repetir un fallo del selector en
`RunSomeTests/71BF4CD2-D6E9-466C-8435-2FE060AB2901.txt`.
GREEN 104/104 específicas en `RunSomeTests/DC474542-81B4-4EE0-A1DB-6F6EEF8130DA.txt`
y 3357/3357 Develop en `RunAllTests/D3C672A4-B716-4841-9ED5-741394534C0F.txt`.
Mismo mini, sin omisiones. Seis diagnósticos de archivo limpios. Compilaciones
para pruebas de ambos esquemas en `BuildProject-Log-20261224-000345.txt` y
`BuildProject-Log-20261224-000438.txt`, mismos dos avisos de AppIntents por registro.
Repetidas ocho previews de error. Se conserva el ensayo de traslado, sin cambios de
escritura, autorización, lectura ni reconstrucción desde el primer POST.

POST incrementales técnico y de accesibilidad favorables al avance de demo,
P2 de instrucciones y P3 de foco corregidos. Verificación antes y después en
1284 rutas con huella idéntica
`597ff7d88af875c21cdd4337355aeea551f1b4d8d7973d549a420997537e9232`.
Solo se añade después este registro documental. La comprobación de foco es de
estado observable. Falta escuchar la locución y probar el flujo físico en PLU-25.

## 2026-12-23 · 20.7 · Comprobación inmediata en el borrador

Actualización autorizada de la [PR 63](https://github.com/JFrancoG/FranAlonso/pull/63)
sobre `1a708dc` en cuatro bloques. Comprobación inmediata y estabilidad de la copia
en `851dcc4`, control de la versión local de iCloud en `4edcde6`, controles accesibles
y mensajes ES/EN en `32e3fcf`. El último bloque reúne la guía y las evidencias.
PLU-112 y PLU-25 siguen en curso. La 20.7 y la fase 20 permanecen abiertas.

Se reprodujo la huella de las 1283 rutas del POST incremental al descontar dos
actualizaciones documentales posteriores. Se conservan las pruebas locales de Xcode
registradas abajo, incluidas las 3352 pruebas de regresión y las 99 repetidas tras
el ajuste de formato. Quedan fuera del envío los tres cambios locales de nombre de
la app y de lanzamiento de la demo que intervinieron en esa validación. En cada
bloque se comprueban por separado la gobernanza, la localización y el diff.
Xcode N/A para el registro documental y CHANGELOG. Sin distribución ni activación real.

## 2026-12-23 · 20.7 local · Comprobación inmediata y versión local de iCloud

[PLU-112](https://linear.app/plusprojects/issue/PLU-112) y
[PLU-25](https://linear.app/plusprojects/issue/PLU-25) en curso.
[Propuesta](20-7-comprobacion-inmediata-propuesta.md), [ensayo](20-6-ensayo-recuperacion.md),
[guía](20-7-guia-fran.md) y [accesibilidad](../accessibility/evidence/20-7-copias.md).
Rama de la PR 63, sobre `1a708dc`. Se conservan los tres cambios locales del proyecto,
esquema e InfoPlist. La validación incorpora esa configuración. Sin publicación ni activación real.

- PRE técnico independiente favorable, 1282 rutas idénticas antes y después,
  `85312c30b162585b49eecfc40580ebdb65e4aa76253c0dffac03cd383230decd`.
- En Debug-Develop, Comprobar cambios ahora despierta la tarea de escena sobre los
  dos destinos elegidos. Sin solapar escrituras ni duplicar archivos sin cambios.
  Se coteja de nuevo el origen después de abrir la pareja recién escrita. Si ha
  cambiado se pausa el ciclo y no se actualiza la verificación. Puede quedar una
  pareja sin confirmar. No se borra ni se selecciona automáticamente. Al reintentar
  se vuelve a leer el origen. Hora de creación y última comprobación local separadas.
- Lectura coordinada de la copia y la llave en la verificación y en ambas vías de
  consulta. Antes y después de leer los bytes se comprueba la descarga. Si se identifica
  un archivo de iCloud se exige el estado actual conocido por ese dispositivo y que no
  haya conflicto. Un indicio de error, descarga en curso o versión antigua impide continuar.
  La ausencia de señales en otros proveedores no acredita su estado remoto.
- Swift Testing con Xcode MCP 27.3. RED por falta de `checkNow` y de las señales de descarga en
  `GetBuildLog/A1AE4B52-47CB-4BCB-B069-D4B32BD349BE.txt`. Se sustituyó una variable
  capturada por la sesión de prueba real al comprobar la revocación. GREEN 19/19 en
  `RunSomeTests/FCF0A80F-A63B-46EF-9F20-B414E7DF1655.txt`. La prueba temporal adicional
  entre iPad Air M4 e iPad mini A17 Pro simulados pasó 1/1 en cada extremo. Se restauró
  la fuente de tests por huella y se retiraron los archivos sintéticos.
- E8 y P8, 22 muestras vigentes. En R10, iPad A16 simulado, se comprobó sin cambios
  a los seis segundos y se conservó la misma pareja. Se corrigieron la posición del aviso con AX 5
  y la presentación inicial de la comprobación en curso. El equipo iOS retomará
  Inspector, ayudas, foco y contraste pendientes en PLU-25 al estabilizar la ruta,
  antes del primer candidato de uso real.
- 20.7 y la fase siguen abiertas. La automatización requiere una ventana activa,
  la llave sintética se guarda en claro y la reconstrucción es de consulta. No se ha
  usado iCloud real. Pendientes proveedor, custodia, conservación, titular verificado,
  versión de confianza y reanudación operativa con el origen desconectado en dos iPad físicos.

Xcode MCP 27.3, mini A17 Pro 27.2 simulado, Swift 6 estricto. Diagnósticos limpios
en los diez Swift tras repetir la consulta de CounterTransferFiles. Compilación para
pruebas correcta en Develop `BuildProject-Log-20261223-223953.txt` y Production
`BuildProject-Log-20261223-224052.txt`. Dos avisos del extractor de metadatos de
AppIntents por registro. Selección de 99/99 en `RunSomeTests/0CD61C4B-6D66-473B-8EFB-CF81FDDB336A.txt`.
Regresión completa Develop **3352/3352** sin omisiones en
`RunAllTests/E1AB298C-51BA-492E-BA30-BB867ADB50FB.txt`.
Gobernanza, 908 textos ES/EN, claves únicas, enlaces y espacios correctos.
Cuatro candidatos multilínea de estilo, tres históricos y la firma de comprobación
con reloj inyectado de tipo función.

POST técnico y de accesibilidad favorables para el avance parcial de la demo.
Huella idéntica en las 1283 rutas antes y después,
`41edc16b333773fe7a8b7ba6a81affc7093d0b64fa8e7360739fc901723de390`.
Corregido un P3 de formato del condicional de descarga en CounterBackupScreen.
La comprobación inversa en memoria reproduce la huella del archivo previo al
cambiar solo espacios y saltos de línea. Se conservan la regresión y las vistas
por identidad de comportamiento y presentación. POST técnico incremental favorable
con huella de las 1283 rutas idéntica antes y después,
`4df50ffa53515fbf90193febb03911dd492a97ac3a705ff9416446f9252a905b`.
Diagnóstico final del archivo limpio y selección repetida en Develop, 99/99 en
`RunSomeTests/6C26FEB1-A929-4A9C-9BD4-2B3FFF9E0381.txt`. Cerrada la sesión de
interacción y el espacio temporal de Xcode MCP. El destino original del servicio
no figuraba entre los disponibles al cerrar. Solo se ejecutó en simuladores.

## 2026-12-23 · 20.7 · Subida y recuperación por llave en el borrador

Actualización autorizada de la [PR 63](https://github.com/JFrancoG/FranAlonso/pull/63)
sobre `54830d3`. Cuatro bloques con sus entradas de CHANGELOG. El motor consulta el
estado de subida en `b302fa5`, la búsqueda por llave y carpeta se incorpora en
`c58c3c3` y los avisos accesibles en `d36a0f5`. El último bloque recoge la guía,
las pruebas y los límites del ensayo. PLU-112 y PLU-25 siguen en curso.

La huella del POST de E7 coincide en 1281 rutas al descontar la nota de los dos
dictámenes. Se reutilizan las compilaciones para pruebas, los diagnósticos,
las 3346 pruebas Develop y las 32 capturas vigentes del ensayo local. Quedan fuera
del envío los cambios locales de nombre de la app y lanzamiento de demo que
intervinieron en Xcode. La revisión de los bloques aislados cubre gobernanza y
localización. Xcode N/A para el registro documental y CHANGELOG.
Siguen abiertos 20.7 y la fase 20, sin distribución ni activación real.

## 2026-12-23 · 20.7 local · Salida de la copia y consulta por llave

Ampliación de [PLU-112](https://linear.app/plusprojects/issue/PLU-112) en
`codex/plu-112-phase-20-counter` sobre `54830d3`. [Propuesta](20-7-verificacion-externa-propuesta.md)
y [guía de práctica](20-7-guia-fran.md). Solo mostrador de prueba autenticado en Debug-Develop.
Se mantienen sin tocar los tres cambios locales del proyecto, esquema y catálogo de InfoPlist.
La configuración local interviene en la validación. PR 63 sin actualizar en este avance.

- PRE técnico independiente favorable, lectura coordinada de la señal del archivo cifrado,
  comprobación completa de la pareja y rechazo de sustituciones. Huella idéntica en
  1280 rutas antes y después,
  `61e457667ff81241d1e86d2841ca08cddd83aeda62962b025d6477d55ef205fb`.
- El ciclo de 30 segundos vuelve a consultar los metadatos de subida sin duplicar la pareja.
  Distingue señal desconocida, pendiente, incidencia y presencia indicada por iCloud.
  La verificación de este iPad y la disponibilidad en otro equipo son comprobaciones distintas.
  Ningún estado acredita vigencia o custodia. La lectura de metadatos no activa un proveedor.
- Con una llave de ensayo de confianza y la carpeta de copias se busca un nombre concreto,
  sin enumerar el contenido ni elegir por fecha. El prefijo identifica un candidato. La
  apertura requiere el punto completo y el titular de la sesión. Restauración aislada
  de consulta. Si el archivo cambió de nombre se mantiene la selección manual de dos archivos.
- Swift Testing con Xcode MCP 27.3. RED por ausencia de señales y de búsqueda por llave en
  `GetBuildLog/47C7BCA2-E96C-456F-A5AA-DA4B404444DB.txt`. GREEN 12/12 en
  `RunSomeTests/E2C1CEC8-884F-4914-A117-D85B68CE8958.txt`. Incluye señales contradictorias,
  cambio sin duplicación, archivo sustituido con el nombre esperado, enlace, carpeta errónea,
  llave renombrada, reintento, cierre y cambio de sesión. El validador detectó el inventario
  de textos pendiente. Se agregaron las 13 entradas y se ajustaron dos traducciones ES/EN.
- [Escritura automática fuera del simulador y lectura desde otro](20-6-ensayo-recuperacion.md).
  Origen iPad Air M4 de 13 pulgadas 27.2, 2/2 en `RunSomeTests/0ACFBB8A-7964-4C41-A9ED-C6A6FCEA4692.txt`.
  Receptor iPad mini A17 Pro 27.2, 1/1 en `RunSomeTests/86DE5BFE-EF1E-41E9-866B-7E7B2B9FD366.txt`.
  Ruta del Mac y control de comparación exclusivos del ensayo. Retirados junto con la
  instrumentación. En el código permanente las dos interrupciones de subida de factura
  comprueban también la reconstrucción íntegra por llave y carpeta y el rechazo de otro titular.
  Selección de 92/92 en `RunSomeTests/05117F3A-5326-4608-A8C0-6399728B50F9.txt`.
- [Accesibilidad de copias](../accessibility/evidence/20-7-copias.md), E6 y P6, 32 renders,
  R8 y R9 en el A16 y otros 26 renders P7 tras los ajustes.
  El equipo iOS retomará [PLU-25](https://linear.app/plusprojects/issue/PLU-25) al estabilizar
  la ruta y antes del primer candidato real. Pendientes Inspector, ayudas, foco y anuncios.
  No se ha usado iCloud real. Faltan proveedor, custodia, conservación, titular verificado,
  último punto fiable y recuperación operativa tras pérdida física. 20.7 y la fase siguen abiertas.

R8 en iPad A16 simulado. Lectura local sin confirmación de subida, carpeta equivocada,
reintento con la misma llave, revisión y retorno a las existencias 8 y 2. Se retiraron
los archivos de ensayo. El selector recuerda la última carpeta. Se añadió una indicación
para volver atrás. El pie fijo ocultaba parte de Configurar al entrar. Tras reducir el
espaciado inicial, R9 mostró 28 pt libres entre Configurar y el cierre. Sin cambios en
los tamaños de los botones. Repetir con ayudas en dispositivo físico.

Xcode MCP 27.3 en iPad mini A17 Pro 27.2 simulado. Diagnósticos limpios en los 12
Swift modificados, dos consultas repetidas al no devolver datos. Compilación para
pruebas Develop `BuildProject-Log-20261223-213517.txt` y Production
`BuildProject-Log-20261223-213555.txt`. Dos avisos del extractor de metadatos de
AppIntents por registro. Regresión Develop **3345/3345** sin omisiones,
`RunAllTests/9BEBE097-E7B3-43F0-93EE-8798DA0A8D37.txt`. Gobernanza, 904 textos
ES/EN, claves únicas, enlaces y espacios correctos. Las dos firmas multilínea breves
identificadas en la revisión de estilo ya existían y contienen tipos función.

Primer POST técnico favorable. El POST de accesibilidad detectó que un cambio de
estado de subida durante el trabajo manual podía quedarse sin anunciar. Huella idéntica
antes y después de ambas revisiones y del PRE incremental técnico favorable en 1281 rutas,
`f6b3957b04b3806f0274234bc62f7b33274b865b61abe76665b3ef5b9f1fd617`.

E7. Se conserva el último estado vigente en la hoja y se pide la lectura una sola vez
al liberar el foco manual, con [prioridad baja](https://developer.apple.com/documentation/foundation/attributescopes/accessibilityattributes/accessibilityspeechannouncementpriority).
RED por falta de `takeUploadAnnouncement` en `GetBuildLog/DA15C5A3-5544-4D17-B71E-5C33E705BB0F.txt`.
GREEN 13/13 en `RunSomeTests/14FB7FF5-E44B-449E-94D0-4384AF9FAA94.txt`. Se conservan
los renders y medidas de P7 y R9 por no cambiar la composición visual ni los textos.
El ensayo de escucha en el dispositivo de destino sigue pendiente.

Tras E7, diagnósticos limpios de los 12 Swift, incluida la repetición de la consulta
de recuperación. Mismo mini simulado y Xcode MCP. Compilación para pruebas correcta
en Develop `BuildProject-Log-20261223-214300.txt` y Production
`BuildProject-Log-20261223-214334.txt`, dos avisos de extracción de metadatos de
AppIntents por registro. Regresión final Develop **3346/3346** sin omisiones en
`RunAllTests/DF9E7D0C-1C2C-4A24-82F2-FB5C0F645512.txt`.

Ambos POST incrementales de E7 favorables para el avance parcial de la demo, sin
hallazgos nuevos. Se comprobó la misma huella antes y después en 1281 rutas,
`27e6327a512924ca09f133ada6a983b56010ca1761e4dd375c74086e5035fd84`.
Se revisaron las 32 capturas vigentes, 26 de P7 y las seis de `b1` y `b16`.
En AX 5 hace falta desplazar para llegar al estado de subida y al reintento.
La omisión queda corregida en la lógica. Sigue pendiente escuchar los anuncios
en PLU-25 y repetir el contraste en dispositivo. El registro de estos dictámenes
es exclusivamente documental, sin impacto en la validación de Xcode.

## 2026-12-23 · Actualización del borrador de 20.7

Jesús autoriza agrupar los cambios, hacer push a la rama existente y actualizar la
[PR 63](https://github.com/JFrancoG/FranAlonso/pull/63) en borrador. Cuatro bloques sobre
`c1fde6c` para el motor de copias, los controles y avisos accesibles, la prueba de
liberación de SwiftData y el registro del ensayo. [PLU-112](https://linear.app/plusprojects/issue/PLU-112)
y [PLU-25](https://linear.app/plusprojects/issue/PLU-25) siguen en curso.

Se conserva la configuración de la rama para el nombre por entorno y los argumentos de
demo. Quedan fuera tres cambios locales de proyecto, esquema Develop y catálogo de InfoPlist.
La huella de las 1279 rutas coincide con el POST de E5 al descontar la nota posterior
de esa revisión. Se reutilizan las compilaciones, 3341 pruebas y 38 renders del ensayo
local registrado a continuación. No se atribuye una ejecución aislada de Xcode a los
commits publicados. Para el registro y CHANGELOG adicionales, Xcode N/A por ser documentación.
Sin cierre de fase, distribución ni activación real.

## 2026-12-23 · 20.7 local · Copias periódicas y ensayo A16 a mini

Continuación de [PLU-112](https://linear.app/plusprojects/issue/PLU-112) en
`codex/plu-112-phase-20-counter` sobre `c1fde6c`. [Propuesta](20-7-automaticas-propuesta.md)
y [guía de prueba](20-7-guia-fran.md). Solo Debug-Develop y mostrador con datos sintéticos.
PR 63 en borrador sin actualizar. Se conservan sin cambios locales adicionales el proyecto,
el esquema Develop y el catálogo de InfoPlist. La validación incluye esa configuración local.

- PRE técnico independiente favorable condicionado a identidad y separación de directorios,
  serialización y comprobación de la pareja completa. Huella idéntica antes y después en
  1276 rutas, `013939d1ca1fe70d0c59c6c3aaba90f927618b77851e13e8100569cd5662e025`.
- Elección explícita de dos destinos por ventana. Se comprueba al activar, volver al primer
  plano y cada 30 segundos tras la comprobación anterior. Se vuelve a leer la última pareja
  y se coteja su contenido. Si no hay cambios se conserva. Si cambia, se cifra con una llave
  nueva, se escribe sin sustituir y se relee antes de mostrar la referencia y hora. Pausa ante
  error con aviso y reintento. Detener revoca el ciclo y descarta las rutas. No revierte una
  escritura iniciada. Pueden quedar archivos sueltos. Sin rotación ni borrado automáticos.
- Swift Testing con Xcode MCP. RED por capacidad ausente en la compilación de descubrimiento
  `4C6F8346-2FC7-42D0-8DB7-C5BC85D6D7CD.txt`. Tras implementar, 81/82 en
  `99AE21E3-BE93-4F33-B64A-3D346784863F.txt`. Comparar componentes de ruta corrigió
  el caso de las carpetas anidadas. 85/85 en `4F98DD1F-437C-4ADE-B3EF-E11974B08A46.txt`.
  La prueba de Detener mostró una escritura tardía, 7/8 en
  `0A7CABD4-9E95-4464-A1AA-5EB39B021C45.txt`. Revocación explícita de la operación.
  Un resultado incompleto de Xcode se descarta. En mini, 86/86 en
  `88E6AE41-9BAA-468E-AED2-BCC932967D65.txt`. Se añadió después el retorno desde Histórico
  al aviso de pausa sin perder el punto de la ventana.
- [Ensayo de recuperación](20-6-ensayo-recuperacion.md). Dos versiones automáticas
  consultadas por la interfaz de otro simulador tras transporte manual por el Mac, sin
  sustituir su almacén. Retirados los archivos de prueba. En Swift Testing se comprobó
  por separado la igualdad de las capturas manual y automática en los dos cortes de facturación.
- Primera compilación de pruebas en Air M4 de 13 pulgadas 27.2 en Develop y Production,
  logs `BuildProject-Log-20261223-202024.txt` y `BuildProject-Log-20261223-202446.txt`.
  87/87 en `RunSomeTests/BA6191B3-72F1-4DF9-8D29-BAF28128C0D8.txt`. Primera regresión
  3339/3340, `RunAllTests/00B3F5DA-F519-4641-A3F4-E53312825EBA.txt`. Falló
  `DiskStoreLifetimeTests.waitsForTheOwnerToReleaseBeforeReopening` por retención al
  vencer el plazo. Dos repeticiones devolvieron paquetes de resultados incompletos.
  No se atribuye la causa a la carga del equipo ni se cuentan como pruebas pasadas.
- PRE incremental técnico favorable en 1279 rutas con huella idéntica antes y después,
  `bf1d90551a5353f88aeb383b7c9a30ce72c8532ec956902a8b4c292bbb33a1b7`.
  En ese caso de prueba el propietario ya no depende de que se programe otra tarea para
  soltar el contenedor. [Inicio inmediato](https://github.com/swiftlang/swift-evolution/blob/main/proposals/0472-task-start-synchronously-on-caller-context.md)
  de la espera, referencia viva antes de soltar y nula al salir de la espera y al terminar.
  Sin cambios en la app, la sonda o su límite de dos segundos.
- Xcode MCP 27.3, iPad mini A17 Pro simulado, 27.2. Diagnóstico de los 13
  Swift del cambio sin incidencias. Compilación para pruebas Develop
  `BuildProject-Log-20261223-203259.txt` y Production `BuildProject-Log-20261223-203359.txt`.
  Dos avisos del extractor de metadatos de AppIntents por registro. Selección de 92/92
  en `RunSomeTests/4706F2AE-95AF-46C3-9733-65DF8AA8E899.txt`. Regresión Develop
  **3340/3340** sin omisiones, `RunAllTests/7CE437B2-4CAA-41BE-A1DA-5B87B5877BF8.txt`.
  Validador de 891 textos ES/EN, JSON sin claves duplicadas, gobernanza y espacios correctos.
- [Copias P5, R6 y R7](../accessibility/evidence/20-7-copias.md) y
  [barra y aviso de pausa](../accessibility/evidence/20-2-counter-entry.md). El equipo iOS
  retomará [PLU-25](https://linear.app/plusprojects/issue/PLU-25) al estabilizar la ruta y
  antes del primer candidato de uso real. Pendientes las ayudas en iPad físico, el foco de
  retorno, las áreas de la barra y el recorrido completo. 20.7 y la fase siguen abiertas.
- Pendientes también proveedor, conservación, custodia acordada con Fran, verificación del
  titular, último punto fiable y recuperación operativa. Sin Release ni activación real.

Primer POST técnico y accesible favorables para el avance parcial. Dos revisores
independientes en solo lectura, 1279 rutas con huella idéntica antes y después,
`88e4bf6bc53515be3be3fb32356d2cb382363262b8bfacdbd6356a196c784108`.
Se revisaron 38 renders y las jerarquías del ensayo. El POST técnico pidió expandir
tres bloques de prueba. Se aclaró en la guía el cotejo de parejas manuales de versiones
anteriores que no compartían el identificador de archivo con el punto protegido.

El POST accesible detectó la omisión de un anuncio si la copia fallaba durante una
transferencia manual o confirmación. PRE incremental favorable sobre la misma huella,
sin variación tras la revisión. [Anuncio de accesibilidad](https://developer.apple.com/documentation/accessibility/accessibilitynotification/announcement).
Se mantiene el foco de la acción manual y se anuncia al terminar o al salir de la hoja.
Cada pausa tiene identidad propia, incluso si el reintento falla en el mismo ciclo de UI.
RED por ausencia de `backupPause` en `GetBuildLog/46104BDA-8D8D-4886-9D32-11164CAE8627.txt`.
GREEN 8/8 en `RunSomeTests/B37CDC54-DD8E-4E56-B6C5-82500180861D.txt`. Véase E5.
Se reutiliza la evidencia visual de ambos flujos, sin cambios de aspecto ni texto.

Tras E5, diagnóstico limpio de los 13 Swift en Xcode MCP 27.3. iPad mini A17 Pro
27.2 simulado, compilaciones para pruebas de Develop y Production
`BuildProject-Log-20261223-204208.txt` y `BuildProject-Log-20261223-204250.txt`.
Dos avisos de AppIntents por registro. Se interrumpió la primera regresión al superar
el minuto un caso de SalesHistoryConcurrencyTests, sin completar la suite
`RunAllTests/5DB1E241-D989-4548-8F9E-44585F3E7241.txt`. No se cambió Histórico ni el
plazo. No se reprodujo al repetir el grupo con copias automáticas y liberación de
SwiftData, 37/37 en `RunSomeTests/E28EBA48-78CC-4573-9691-7E4C84992F98.txt`.
Vigilar la intermitencia en el candidato. Suite Develop **3341/3341** sin omisiones,
`RunAllTests/9E1E259B-210F-468E-95A3-AF4EE1DC2995.txt`.

POST incremental técnico y accesible favorables para demo local parcial, sin nuevos
hallazgos. Corregidos el estilo señalado y la omisión estática de 4.1.3. Comprobar
la escucha y el retorno del foco en PLU-25. Dos revisores independientes de solo lectura.
Huella idéntica antes y después en 1279 rutas,
`263efb29ead997bae1bb42bada24e3eeb28fee39e3c972e4b73ded377cf45b64`.
Este registro posterior es solo documental. Xcode adicional N/A, sin cambios de código
ni configuración tras la revisión. Sin publicación ni cambio de estado.

## 2026-12-23 · Preparación de la PR en borrador de 20.1–20.7

Jesús autoriza crear rama, agrupar commits, hacer push y abrir la PR en borrador.
Base `main` en `4552837`. Rama `codex/plu-112-phase-20-counter`. Avance parcial de
[PLU-112](https://linear.app/plusprojects/issue/PLU-112) y trabajo transversal de fase 20.
PLU-112 y PLU-25 seguían en curso al consultar Linear. No se cierra ninguna fase.

- Validación del conjunto en un directorio aislado. Se excluyeron los cambios locales que
  imponían Fran DEV también en Production y lanzaban Jornada por defecto. Se conservan
  los permisos localizados del dictado. La prueba usa la configuración privada local ignorada
  por Git. En el primer intento Xcode no pudo resolver cinco revisiones. Se reutilizaron los
  paquetes locales tras comprobar las revisiones fijadas, sin cambiar `Package.resolved`.
- Xcode MCP 27.3, iPad Air de 13 pulgadas M4 simulado, 27.2. Compilación para pruebas
  Develop `BuildProject-Log-20261223-191754.txt` y Production `BuildProject-Log-20261223-191944.txt`.
  Los Info.plist de los productos indican Fran DEV y Fran Alonso respectivamente. Dos avisos
  de extracción de metadatos de AppIntents en cada log. Regresión Develop **3333/3333**
  sin omisiones, `RunAllTests/A9D0AA8D-4E3D-49CF-BA32-899D2A2C59CA.txt`. Se valida el conjunto
  final. No se atribuye una compilación independiente a cada commit.
- Auditoría técnica de integración y estilo sobre 163 Swift sin bloqueo para borrador.
  El revisor trabajó en solo lectura, con huella idéntica antes y después sobre 1275 archivos
  `eed589415d2181f66f7a75ca3c2cf061fe634e199973ca22c0a8159100fccea3`.
  Se conservan las revisiones de accesibilidad y las previews por flujo documentadas abajo.
  Sin cambios en Swift ni en las vistas durante el empaquetado. Gobernanza, 870 textos ES/EN
  y comprobación de espacios correctas. Xcode adicional N/A para el registro y CHANGELOG.
- El equipo iOS retomará [PLU-25](https://linear.app/plusprojects/issue/PLU-25) al estabilizar
  los flujos y antes del primer candidato real. Mantener los límites de las matrices, incluido
  el [selector de archivos](../accessibility/evidence/20-7-copias.md). Faltan Release, comprobación
  en iPad físico, custodia, recuperación operativa, emisión real y respuestas de Fran. Sin
  autorización de integración en main, distribución ni activación de servicios.

## 2026-12-19 · 20.7 · Traslado por archivos y categorías sin grupos fijos

Jesús comunica que Fran descarta todas las categorías fijas. Ya se admiten grupos creados por
el usuario. El cambio de 20.3 es de alcance y documentación, sin migración ni eliminación.
Se actualizan spec 20, ficha, [preguntas](20-1-preguntas-para-fran.md) y plan. Quedan la
pertenencia múltiple, nombres iniciales, renombrado y archivo. No decidirlos por analogía.

- Main 4552837, 210 entradas locales previas. Linear PLU-112 y PLU-25 In Progress, solo lectura.
  [Propuesta](20-7-traslado-propuesta.md), [ensayo](20-6-ensayo-recuperacion.md),
  [guía](20-7-guia-fran.md#ensaya-el-traslado-a-otro-ipad-con-jesús) y
  [matriz](../accessibility/evidence/20-7-copias.md). PRE independiente favorable a separar los
  dos destinos y probar cancelación, cambio de sesión y reintento. Incorporado antes del código.
  Huella idéntica en 1271 archivos `526b2aec68ed36ea5d07f16806e65835313f11ee4be110cb34b748dbebb04a9a`.
- Solo Debug-Develop con `--franalonso-demo-counter`. Archivos de ensayo persistentes, exportación
  manual del punto local y elección independiente de la llave de prueba en claro. No usar con datos
  de negocio. La app carece de credenciales de producción para estas operaciones. Importación
  para consulta aislada sin reasignar titular, modificar la base activa ni emitir documentos.
  Las dos partes juntas permiten recuperar datos. El operador debe mantener la llave en otro lugar.
  No se presupone que una copia guardada esté fuera del iPad, sea auténtica por su nombre ni sea
  el último punto. Custodia real, conservación y recuperación operativa siguen pendientes.
- Swift Testing con Xcode MCP 27.3. Develop, iPad Air de 13 pulgadas M4 simulado, 27.2.
  RunSomeTests base 112/112 `88CCD658-FC6D-492E-ABC2-7CDA123BC8F2.txt`. RED de tres casos de
  flujo `6EE36010-3A76-40BF-B77A-6EA6FACC0ABF.txt`. GREEN 115/115
  `9209B18A-B4E1-4372-B7C3-40357580FFFC.txt`. Con archivos inválidos, cambio de titular, enlaces,
  límites y no sobrescritura, 117/117 `A733BE26-846F-4808-AA96-9BB43C0CD5C8.txt`.
- Con instrumentación temporal mediante Swift Testing, Air 2/2 `93A33984-2F0B-4980-BFA0-4009CCF93274.txt`.
  Traslado por archivos del caso con subida no disponible al iPad mini A17 Pro 27.2 simulado, 1/1
  `31DC729C-0E29-4FAF-B640-3816E523F348.txt`. Misma máquina, contenedores independientes. Los
  archivos y el control temporal se eliminaron antes de la selección de 117. Sin pruebas físicas.
- La prueba de renombrado reprodujo la aceptación de una misma carpeta tras cambiar el nombre,
  5/6 `81AE217D-443F-4140-8F76-8482CA3B8E92.txt`. Tras comparar ruta canónica, volumen y número
  de archivo, y ajustar espaciado y solicitudes de foco, 129/129
  `709AC2B5-D6F9-433F-9759-B02F19C20AC7.txt`. La elección de proveedores independientes sigue
  siendo manual. Selector local en iPad A16 27.2 simulado, R3 y R4 en la matriz.
- El selector y el argumento de demo permanecen fuera del binario Debug-Production comprobado.
  Tras dos peticiones de diagnóstico canceladas por Xcode se repitieron los archivos afectados.
- Sin diagnósticos en los 13 Swift afectados. Compilación para pruebas Develop
  `BuildProject-Log-20261219-023658.txt` y Production `BuildProject-Log-20261219-023739.txt` con dos
  avisos del extractor de AppIntents por registro. Regresión Develop **3332/3332**, sin omisiones,
  `RunAllTests/6568879E-6FE4-4131-86E0-F0D76539EAB7.txt`. Gobernanza, 869 textos ES/EN,
  claves JSON sin duplicados y git diff --check correctos. Pendientes Release y pruebas físicas.
- Primer POST sobre 1275 archivos sin variación antes y después,
  `0228930027aafd91b2aea98bcc2d8da13560d7ac0cf4a6d084e895c3c065a73e`.
  Técnico P2 por reutilizar la llave entre exportaciones de un mismo punto y P3 por el
  adaptador vacío. UI favorable con P3 de identificación en Archivos. Reproducido con
  carpetas invertidas y cancelación, RED 6/7 `6AFCCC1C-6EB0-4CBB-B206-6AAE54EFD1CE.txt`.
  Llave independiente por exportación, mismo par en el reintento de la segunda parte.
  El adaptador posee la referencia de ambos nombres. Se ofrece para elegir la llave
  y se verifica la pareja independientemente del nombre. GREEN 130/130
  `C8A473B3-4DA4-44E0-890B-DB90305AC5CD.txt`. Previews P4 y guía actualizada.
- Después de la corrección, R5 acredita la coincidencia del texto agrupado con los dos nombres
  en Archivos y la consulta de 8 y 2 unidades. Solo simulador, carpetas locales retiradas.
  [Próximo ensayo con dos iPad](20-6-ensayo-recuperacion.md#próximo-ensayo-fuera-del-dispositivo--pendiente).
  Tras repetir las peticiones canceladas de AppShellScreen y CounterRecoveryTests, los 13 Swift
  sin diagnósticos. Compilación para pruebas en Air M4 27.2 simulado, Develop
  `BuildProject-Log-20261219-025038.txt`, Production `BuildProject-Log-20261219-025120.txt`,
  dos avisos de extracción AppIntents en cada una. La búsqueda en ejecutable y dylib de depuración
  encuentra el argumento de demo, panel y adaptador de archivos solo en Develop.
  Regresión final Develop **3333/3333**, sin omisiones,
  `RunAllTests/B29DD2F7-C24A-4E0F-A0EC-276E7F95F7D0.txt`.
  Gobernanza, 870 textos ES/EN, claves únicas, enlaces y git diff --check correctos.
- Segundo POST técnico y de accesibilidad favorables al avance funcional parcial de demo.
  Resueltos P2 de separación y P3 de responsabilidad del adaptador y de referencia visible.
  Huella idéntica antes y después en los 1275 archivos
  `7b16214f28593c22154df1b5473df3f9e86612edcdfbff494430926b09bf2834`.
  Tras el dictamen solo se registra el resultado y se alinea la mención a grupos en la fila 20.1
  de la spec con 20.3. Xcode N/A en ese ajuste documental.
  PLU-25 sigue con el equipo iOS. Tras estabilizar el flujo y antes del primer candidato real,
  comprobar en físico las ayudas, la lectura de la referencia, el foco y el área efectiva del
  cierre de 36 × 36 pt en el árbol. Pendientes el proveedor y la custodia acordados, vigencia
  y recuperación operativa. Sin entrega ni cierre de 20.7 o de la fase 20.

## 2026-12-18 · 20.7 · Crear, sustituir y consultar una copia en la app

Continuación local parcial en main 4552837. Conservadas las 204 entradas previas. Linear en
lectura, PLU-112 y PLU-25 en curso. Sin cambio de estado, activación, entrega ni cierre.
[Propuesta](20-7-integracion-copias-propuesta.md), [ensayo](20-6-ensayo-recuperacion.md),
[práctica](20-7-guia-fran.md#prueba-la-copia-temporal-con-jesús) y
[55 criterios de accesibilidad](../accessibility/evidence/20-7-copias.md). Jesús es un posible
custodio pendiente de acuerdo con Fran. No se asignó ni se guardó una clave real.

- PRE independiente. Se corrigió el riesgo de escrituras intercaladas exigiendo dos lecturas
  independientes antes y después de cifrar. Dictamen favorable a esa versión y huella idéntica
  en 1262 archivos `87305d62a983816c2e1dc0f0d01b166e88d5f1e439bfbec29fe045fa558342d0`.
- Solo Debug-Develop con `--franalonso-demo-counter`, sesión de ejemplo y cuatro secciones.
  En Inventario se puede crear un punto lógico cifrado por ventana, consultar fecha y alcance,
  cancelar o confirmar su sustitución y restaurar para consulta en memoria. Comprobar la identidad
  y revisión de acceso incluso tras salir y volver con el mismo usuario. El servicio rechaza
  escrituras divergentes y datos fuera de perfil. Se comparan todas las filas reconstruidas antes
  de devolver el resumen. No se sustituye el almacén activo ni se relanzan operaciones.
  El traslado de archivos entre simuladores sigue siendo un ensayo técnico independiente.
- Swift Testing con Xcode MCP 27.3 en iPad Air M4 de 13 pulgadas 27.2 simulado, Develop.
  RunSomeTests base 137/137 `0F02E737-677E-4BD9-857E-A0EB5E0E8A5F.txt`. RED de siete
  casos `CDF6C320-5DBE-49FA-81BE-D3C2FDB8654A.txt` y de ocho al incluir las dos interrupciones
  de facturación `FB5B90A1-6988-45A8-99DD-8514BA5BCC2D.txt`. GREEN 147/147
  `4CBAB75D-42E4-4593-AB84-D90DE28C2A1D.txt`. Nueva comprobación de formatos incompatibles,
  cancelación tardía y destino con cambios sin guardar. Falló esta última en
  `71829256-3957-41AB-89B5-B9AB18D0682E.txt`. Tras rechazar cambios en el contexto principal,
  150/150 `A5F02998-EEB9-4CF1-9104-6DBBCB029AC6.txt`. En ambos casos de facturación
  la lectura lógica coincide con el origen, incluidos dos pagos, dos PDF y un documento pendiente.
- En la app simulada la copia conservó 8 champús tras pasar a 9 en Inventario. Tras sustituirla
  recuperó 9. Barras, diálogo, límites y artefactos en la matriz. Previews locales en
  `FranAlonso-20.7-copias`. Quedan ayudas, Inspector y pruebas en el iPad de 9.ª generación.
- Diagnóstico limpio de 15 archivos Swift. Compilación para pruebas de ambos esquemas,
  Develop `BuildProject-Log-20261218-181552.txt` y Production `BuildProject-Log-20261218-181902.txt`.
  El argumento de demo aparece solo en el binario Debug-Develop del simulador.
  Dos avisos del extractor de AppIntents por registro. Regresión Develop **3326/3326** sin omisiones
  `RunAllTests/C34CFD33-A953-435C-9C51-973FCA66CC21.txt`. Pasan gobernanza, 845 textos
  y git diff --check. Pendientes Release, custodia, copia duradera y recuperación en otro iPad físico.
- Primer POST técnico favorable. POST accesible pidió corregir la duplicación de dos claves
  de pestaña, la clasificación de las acciones en 2.4.4 y el contraste de la advertencia y la
  acción del diálogo. Huella idéntica en 1270 archivos
  `3654955e70cfb9a10a820f80e3eb34ce39c0c563b4ce139663d84bbb74111669`.
  Se conservaron intactos los textos preexistentes y se añadieron solo 30 claves. El validador
  ordinario no detectó las repeticiones. Verificación adicional con object_pairs_hook en los
  tres catálogos y el inventario sin duplicados. Sustituida la alerta por un paso en el panel
  con Cancelar primero. Medidas y repetición táctil en P2 y R2 de la matriz.
- Tras la corrección de presentación y catálogo, diagnóstico del Swift afectado y builds para pruebas
  Develop `BuildProject-Log-20261218-182307.txt` y Production `BuildProject-Log-20261218-182700.txt`
  con los mismos avisos de AppIntents. Develop en el Air simulado 150/150
  `RunSomeTests/A93599DD-56F2-4DC0-900D-18E2A68CB47A.txt` y 3326/3326 sin omisiones
  `RunAllTests/3AA64763-4F28-4B2A-BC79-742B102347AC.txt`.
- Segundo POST accesible favorable para el avance local parcial. Confirmados los contrastes
  del panel, 30 claves sin duplicados y 55 criterios. Huella idéntica en 1270 archivos
  `a097266eef3bd044b40fd95806655e34369697e419a3fe13be78c10958331f4a`.
  La corrección afectó solo a la presentación, catálogo y evidencia. Se mantiene el dictamen
  técnico. En PLU-25 el equipo iOS retomará las ayudas al estabilizar la ruta antes del primer
  candidato real, en particular el retorno de foco desde el panel. Sin cierre de 20.7.

## 2026-12-18 · 20.7 · Copia protegida entre simuladores y error de apertura

Continuación local de Jesús en main 4552837, 201 entradas previas conservadas. Sin cierre de fase,
activación live, cambio de estado, commit ni distribución. Linear en lectura. PLU-112 y PLU-25
en curso. [Propuesta](20-7-copia-protegida-propuesta.md), [ensayo](20-6-ensayo-recuperacion.md)
y [matriz de entrada](../accessibility/evidence/20-2-counter-entry.md). La custodia de la clave se
decidirá con Fran. Se añadió la pregunta al guion sin enviarla. Sin datos reales ni cambios en el
vínculo de la instalación. PRE favorable con huella idéntica en 1259 archivos
`acea1a34e398d8e40dbcdd8cb17192c4831e203cda819459568cf1b73f868d40`.

- Xcode MCP 27.3, Swift Testing en Develop. Registros locales de RunSomeTests.
  Base 53/53 `C1609C7E-0E85-4B52-9A38-90C26F315F04.txt`. RED ocho fallos del sobre,
  reintento y textos `5A776E68-D5B0-4B6E-A6BE-B3C0E940E942.txt`.
  GREEN 58/58 `EEFB5903-DEEC-4CC8-8C54-2C69325A104F.txt`. Tras corregir una expresión de
  la macro de prueba, RED de cuatro casos del traslado `9B7552FF-B265-4D93-B97A-79D51B339419.txt`.
  GREEN 60/60 `8F42D8C3-643F-46F6-933A-A64EA0189ECC.txt`.
- El filtro de la prueba parametrizada seleccionó solo la respuesta perdida. Tras refrescar
  el inventario se seleccionó explícitamente la interrupción antes de subir. Exportación
  1/1 en iPad Air M4 de 13 pulgadas `6958DE14-C8C2-4DBE-8430-5C7A50B0F3E5.txt`.
  El Air de 11 pulgadas no arrancó al faltar el clon que pidió Xcode. Importación y conciliación
  1/1 con iPad mini A17 Pro `7F128CE1-B2CF-4176-9343-0C7DD956D490.txt`. Simuladores 27.2 en
  un mismo Mac. Solo datos sintéticos. Se retiró la instrumentación de traspaso entre modelos,
  la copia y el control con la clave temporal. Sin limpieza de clones ni de cachés de Xcode.
- Nueve previews de apertura y nuevo fallo. Medición puntual y limitaciones en la matriz. Pendientes
  Inspector, ayudas y teclado en iPad real. No se provocó pérdida en equipos de usuario.
- Sin diagnósticos en los ocho Swift afectados. Compilación para pruebas Develop y Production,
  `BuildProject-Log-20261218-165027.txt` y `BuildProject-Log-20261218-165145.txt`,
  cero errores y dos avisos de metadatos de AppIntents por registro. Tras retirar la instrumentación,
  Develop **3313/3313** en iPad Air M4 de 13 pulgadas 27.2 simulado, sin omisiones,
  `RunAllTests/092D00D7-FD9A-4587-BEB2-BCB911F05442.txt`. Gobernanza, 815 textos y git diff --check
  correctos. Pendientes Release y ensayo de pérdida del dispositivo con el mecanismo autorizado.
- POST técnico y accesible favorables para el avance local parcial. Sin hallazgos nuevos. Auditoría
  de estilo en los ocho Swift, contraste puntual reproducido y revisión de las 55 filas de entrada.
  Comprobar un único anuncio por reintento con varias ventanas en la validación física de PLU-25.
  Huella idéntica antes y después en 1261 archivos
  `7bc0cdfba869083e5822c047354f5b242736b70ca4a55e053d49681e8dcf71bf`.

## 2026-12-18 · 20.7 · Arranque, recuperación del catálogo y búsqueda

Jesús pide continuar la deuda accesible y la recuperación mientras Fran contesta. [Propuesta](20-7-busqueda-recuperacion-propuesta.md)
y [ensayo](20-6-ensayo-recuperacion.md). Base main 4552837, 199 cambios previos conservados. Linear
en lectura. PLU-112 en curso y PLU-54, 65 y 79 en Backlog. Sin cierre, cambio de estado, distribución,
servicio remoto ni intervención sobre datos reales. PRE de estándares favorable, huellas idénticas
en 1257 archivos `d5f9a11975e90903ab293a2e452b7502393c1a5f691637a05e48d628dd46dc62`.

- Xcode MCP 27.3, Swift Testing en iPad Air M4 de 13 pulgadas 27.2 simulado, Develop.
  Partida 44/44 `RunSomeTests/47E93111-4040-4C62-9D11-FFE63DFB1C9F.txt`. RED 7 fallos
  `RunSomeTests/B9C760F8-A0EC-40D5-ADAA-CEE07719D375.txt` con los cuatro supuestos de principal
  vacío o ausente con restos, reintento con original retenido y textos ES/EN todavía ausentes.
  GREEN 116/116 en `RunSomeTests/AC77046C-2672-45BA-8004-FB9AFDACA5ED.txt`.
- ModelContainerFactory aplica la comprobación en disco antes de abrir. No crea ni migra si reconoce
  esas señales de pérdida. El reintento del arranque sigue siendo manual. Si faltan todos los archivos
  no hay prueba de que existiera un almacén. La recuperación de categorías se comprueba junto a stock,
  pagos, documentos, pendientes y acceso. Un segundo destino comprueba que la corrupción provocada
  en la primera copia no altera el origen. Falta asegurar custodia, restauración y titular en otro iPad.
- [Búsqueda en Inventario, Servicios y Caja](../accessibility/evidence/20-3-categorias.md).
  Rótulo persistente, edición nativa, acciones de foco y borrado. Se reutilizan las consultas y filtros
  de los ViewModels. [Guía de práctica](20-7-guia-fran.md) ampliada. Al pasar a cero coincidencias
  en el simulador, la primera implementación perdía el foco con el campo dentro de safeAreaInset.
  Se separó la barra del contenido variable en las tres pantallas con un VStack estable.
- Xcode MCP sin diagnósticos en los nueve Swift afectados. Compilación para pruebas en los dos
  esquemas, registros Develop `BuildProject-Log-20261218-161602.txt` y Production
  `BuildProject-Log-20261218-161649.txt`. Sin errores ni incidencias en el filtro estructurado.
  Dos avisos ya conocidos de extracción de metadatos de AppIntents en cada registro completo.
- POST independientes de estándares y de accesibilidad favorables al avance parcial. Sin hallazgos
  nuevos. Huellas idénticas antes y después en 1258 archivos
  `62bee3279aba6456870e121ae182878633f813ccd6c3e8ee19e6f71243b4b2c5`.
  Revisión de las 15 muestras finales y contraste puntual de los rótulos entre 19,01 y 21 a 1.
  Pendiente la validación con ayudas y en dispositivo de PLU-54, 65 y 79 conforme a ADR 0029.
- El primer intento completo `RunAllTests/369DFD40-4B28-4DD5-A3D9-1ED212915D07.txt` quedó
  incompleto al pedir Xcode un clon del iPad A16 que ya no existía. No cuenta como regresión.
  Repetición posterior al ajuste de foco, Develop en iPad Air M4 de 13 pulgadas 27.2 simulado,
  **3306/3306** sin omisiones en `RunAllTests/C7366E2D-AF26-4516-B474-68D7F0BB363F.txt`.
  Gobernanza, 814 textos y git diff --check correctos. Pendientes Release y validación física.
- Prueba adicional del selector desde Jornada. La lupa no activaba la edición inicial en dos aperturas.
  [C3 y cuatro capturas nuevas](../accessibility/evidence/20-3-categorias.md). En esa hoja el propio
  campo de 540 × 44 pt ocupa la zona del botón. Se comprobó el primer toque en el centro y en el lugar
  anterior de la lupa al reabrir. Entra la consulta entera, se borra sin perder el foco y se filtra al
  pulsar Intro. Se retira ⌘F en la hoja. PLU-79 queda pendiente de teclado externo y ayudas en equipo real.
  Ambas sesiones de esta comprobación se cerraron, sin ventas ni cambios guardados.
- PRE del ajuste de Caja y repetición del POST de accesibilidad favorables sin hallazgos nuevos.
  Huellas idénticas antes y después en cada revisión, 1258 archivos.
  PRE `544cace6a412abf74a05fd4b5c8b312b106ff8df7a8ef87daf202904ad24ebd5`.
  POST `da804023e88cb6f627255f91e038f37cae7c3b42a7d5a572841a4c0583aa8128`.
  Los nueve archivos Swift siguen sin diagnósticos. Compilaciones finales para pruebas
  `BuildProject-Log-20261218-163155.txt` y `BuildProject-Log-20261218-163234.txt` en Develop
  y Production respectivamente, con los mismos avisos de AppIntents. Regresión final Develop
  tras el ajuste en el mismo iPad Air simulado, **3306/3306** sin omisiones en
  `RunAllTests/0FC538ED-3852-4AFD-A168-5C5D3DBEC8E4.txt`.

## 2026-12-18 · 20.3 · Categorías del catálogo

Jesús confirma el iPad de 9.ª generación y consultará con Fran si, por ejemplo, un servicio puede
pertenecer a «Color» y «Tratamientos». La captura anterior acreditaba 27.2.1 en noviembre, sin
suponer la versión instalada hoy. El A13 queda fuera de Apple Intelligence. [Fuentes y ensayo
manual](20-1-counter-workflow.md), [preguntas](20-1-preguntas-para-fran.md) y
[práctica](20-7-guia-fran.md) revisadas. No se presupone el dictado del teclado.

- [Propuesta](20-3-categorias-propuesta.md) y [matriz](../accessibility/evidence/20-3-categorias.md).
  Base main 4552837 con 183 cambios anteriores. Linear consultado en lectura, PLU-112 en curso y sin
  ítem propio de 20.3. Sin cambio de estado, distribución, acceso real ni cierre de subfase.
- Alta de grupos por ámbito, selección, revisión, retirada y búsqueda manual en ambos listados
  y al elegir servicio en caja. Si el elemento ya tiene grupo, retirarlo y guardar antes de reasignarlo.
  No hay categorías fijas ni de inicio. Pendientes decisión de pertenencia múltiple, nombres,
  protecciones, renombrar y archivar. No se heredan grupos por vínculo comercial. Sin cambios de
  precios, saldos ni facturación. En local, sin sincronización. Antes de activar motores, incluir
  los grupos en los ensayos de copia/recuperación y definir conflicto y reintento.
- PRE independiente de solo lectura favorable, 1244 archivos idénticos antes y después,
  `88589cb47bf71733330d2a1fd8d8e457f5610299052c8b05803690290d629393`.
  Swift Testing Develop en iPad A16 27.2 simulado por Xcode MCP. Partida 57/57
  `RunSomeTests/989CA720-CFB9-4464-B3C9-71496A4E21CB.txt`. Primera prueba roja por esquema ausente
  `GetBuildLog/6DB7891B-70FB-48D9-9B83-3D624C8F44E4.txt`. Puerta antes de adoptar v6 con 23/23
  `RunSomeTests/D9D8CB88-376E-4B6C-8BC4-95B3F1E30F3C.txt`. Orígenes 1 a 5, doble reapertura,
  datos históricos, rechazo del desconocido y almacén con solo categorías.
- Rojo al exigir v6 como esquema por defecto `RunSomeTests/C1D0BFAC-9DEA-4BA0-9512-86B57DA93A66.txt`.
  Tras reabrir el workspace para incluir la suite nueva, 60/60. Un nombre vacío por decodificación
  eludía la validación en `RunSomeTests/49693A3F-EB98-4976-8ECD-69EADC33629C.txt`.
  Corregido. 62/62 en `RunSomeTests/D68DEB08-CD64-43A3-A416-5925BF798715.txt`, incluidas
  selección y filtros de caja, alta vacía, duplicados, fallos, edición concurrente y cambios ajenos.
- Primer POST técnico y accesible, huella idéntica antes y después en 1254 archivos
  `d5576bc3a834a2a0ad4c7d3ca9d4a359ac3877ab7db714e5593ad3e43c1a7c68`. P2 por acoplamiento del
  ViewModel, lectura fallida confundida con búsqueda vacía, contraste y rótulo. P3 por falta de
  aviso al filtrar una categoría sin coincidencias. Se trasladó la composición a App/Composition,
  se conserva la búsqueda por nombre al fallar, aparece reintento en las tres listas y se añadieron
  etiquetas persistentes, encabezados primarios y anuncio. Prueba roja en
  `BuildProject-Log-20261218-131726.txt`. Develop compila para pruebas tras la corrección,
  `BuildProject-Log-20261218-131848.txt`, con dos avisos AppIntents en el registro bruto.
  Validación de gobernanza y 812 textos sin errores.
- Segundo POST estático, huella idéntica en 1256 archivos
  `dd2466a0ec5d02c8728239ac1b1b7e7eb844181843806e5708ce7e02e5069dcc`. Sin hallazgos técnicos.
  P3 de accesibilidad por instruir a reabrir una categoría inexistente en caso de conflicto al
  crearla. Cambiado en ES/EN para informar de que los cambios no se guardaron y recomendar
  cancelar, revisar y reintentar en ambos modos.
- RunAllTests/C59BFB11-DF8B-4824-BB93-12D78A7E7FBB.txt no ejecutó pruebas al referenciar
  Xcode un clon retirado. Repetición en iPad Air M4 de 13 pulgadas simulado con iPadOS 27.2,
  **3299/3299** en `RunAllTests/5487556F-5916-4444-BBC7-4C48D20726FB.txt`, sin omisiones.
  Las seis pruebas de CatalogueCategoryTests pasaron, incluida la recuperación del índice.
- El estilo primario jerárquico no cambió el contraste del encabezado de sección. Se aplicó
  TextPrimary y se acortó la pista a «Nombre o grupo» para evitar el recorte de la barra.
  Repetición final en el mismo iPad Air simulado, **3299/3299** en
  `RunAllTests/70EAF035-3D5E-45E1-BE78-D689C8AB043F.txt`. Build para pruebas Develop y
  Production en iPad A16 27.2 simulado, `BuildProject-Log-20261218-133227.txt` y
  `BuildProject-Log-20261218-133340.txt`. Filtrado sin incidencias, dos avisos de extracción
  de AppIntents por registro bruto. Sin añadir el framework ni silenciar los avisos.
  XcodeRefreshCodeIssuesInFile sin diagnósticos en 32 archivos Swift tras repetir una solicitud
  cancelada de la suite nueva. Gobernanza, 812 textos y git diff --check correctos. Destino inicial
  restaurado, sesiones de simulador y workspace de la verificación cerrados.
- POST accesible repetido, huella idéntica en 1256 archivos
  `672536f655bb994cf33d020880cccfd59c051b832eb249dfcdbf674452501063`. Favorable parcial.
  24 muestras en la matriz. En Jornada sintética se conservó la selección al reabrir y al descartar,
  con listas separadas por ámbito. Corregidos rótulos y conflicto. P3 de contraste de la pista
  nativa de búsqueda abierto en PLU-54, 65 y 79, junto a pruebas físicas, foco, anuncios y áreas
  táctiles efectivas. Recuperar antes de un candidato real. Sin cierre de 20.3, 20.7 ni distribución.

## 2026-12-17 · 20.7 · Inventario, catálogo y facturación

El propietario pide avanzar en accesibilidad y traslada las dos respuestas de Fran. En
[20.1](20-1-counter-workflow.md) se registra que el consumo compartido se descuenta una vez al
agotar el envase. El saldo incluye el que está abierto. El ajuste manual de una unidad ya lo permite.
Una venta vinculada sigue descontando al pagar. Fran quiere crear categorías. Requisito actualizado
en [20.3](../specs/20_stock_first_roadmap.md) y el [plan](20-plan-entrega-fran.md), sin implementar
todavía el editor. [Pregunta pendiente](20-1-preguntas-para-fran.md) sobre grupos iniciales o
permanentes, sin imponer ninguno. [Práctica revisada](20-7-guia-fran.md).

### Ejecución y límites

- [Propuesta](20-7-formularios-propuesta.md), [matriz de los tres recorridos](../accessibility/evidence/20-7-formularios.md)
  y [candidato](20-7-calidad-candidato.md). Base main 4552837, trabajo anterior conservado. Linear en
  lectura con 108 tareas, PLU-112 en curso y sin tarea propia de 20.7. PLU-54, 57, 65, 67 y 101 abiertas.
  Sin cambios de estado, entrega Git, activación, distribución ni inicio de 20.8.
- Las altas se distinguían solo por el contenido del formulario a tamaño accesible. Ahora la barra
  compacta conserva el título completo al crear y editar. El campo comercial mantiene el nombre visible
  y usa un ejemplo corto. Cuatro selectores en filas con nombres y marca nativa. Los encabezados se
  duplicaban en la primera iteración. Se ocultó la segunda etiqueta visual. El consejo de consumo se ve
  al seleccionar Salida. Los avisos de vínculo y destinatario anticipan cambios ya existentes.
  No se modifica la persistencia, la numeración, el stock ni la transición al cambiar de tipo.
  El primer ensayo táctil en Jornada detectó un desplazamiento de 52 pt, suficiente para invertir
  la selección al repetir una pulsación. Se estabilizó la explicación de los cambios en el servicio
  y el documento durante la edición. Se conserva la excepción de recuperación sin edición.
  La segunda sesión confirmó que dos toques en la misma coordenada mantienen Profesional y Factura.
  Filas de 548 × 74 pt en las opciones inspeccionadas. Sin guardado, pago ni emisión en estas sesiones.
  Se usó exclusivamente la demo de Jornada. El flujo normal completo sigue pendiente.
- Xcode MCP 27.3. iPad Air M4 de 11 pulgadas e iPhone 17e simulados con 27.2. TDD de caracterización
  antes de los cambios visuales. RunSomeTests/33F8E9DD-3E93-4B5A-973D-DEEC8200B58F.txt
  con 265/265 en 15 suites y AF431F40-65F6-4FD2-BE99-A197CAA7FAD1.txt con 52/52 en tres suites
  tras añadir los dos casos de ajuste y factura. El inventario con las tres ayudas nuevas falló antes
  de incorporarlas al catálogo. Tras añadir también el ejemplo breve del nombre, 782 entradas ES/EN.
- 72 previews incluyendo las variantes de partida y las correcciones. Contraste parcial de la marca
  de selección en las cuatro combinaciones. Casos y referencias de las dos sesiones en la matriz.
- Tras estabilizar las filas, 381/381 en 23 suites, RunSomeTests/41868977-DABF-4F45-A873-0ED4A594E3A7.txt.
  Suite completa Develop 3291/3291 sin omisiones, RunAllTests/FB72E4EC-35EE-4982-A456-8CA1E14E21A3.txt.
  Compilación para pruebas en Develop y Production, BuildProject-Log-20261217-233412.txt
  y BuildProject-Log-20261217-233518.txt. GetBuildLog filtrado sin incidencias. Cada registro bruto
  conserva los dos avisos del extractor de AppIntents. Sin suprimir diagnósticos ni añadir dependencias.
  Siete Swift sin candidatos de formato ni líneas de más de 120 columnas. Gobernanza, localización
  y git diff --check correctos.
- Pendientes Inspector, ayudas de acceso, foco, anuncios, teclado, ventanas y dispositivo de destino.
  Ningún ensayo de esta continuación utiliza datos del salón, inicia Production ni acredita Release.

### Revisiones de formularios

PRE técnico independiente favorable, de solo lectura. Huella idéntica antes y después sobre 1242 rutas
versionadas y nuevas no ignoradas. SHA-256 `ee6a7e86bb14147beacaad3d87dd72e140b9b26a6749902dac5a4362781f6d64`.
PRE técnico incremental favorable para la estabilización de filas, 1243 rutas idénticas antes y después.
SHA-256 `ae04078bf92baf38dddb04921623e1702d2e571f5f4ef7c5a10827728a136804`.

Los POST técnico y de accesibilidad fueron independientes, de solo lectura y favorables sin hallazgos
para QA local parcial. Revisión técnica de los 19 archivos respecto a la base de esta continuación.
La revisión de accesibilidad contrastó 38 capturas de la serie de 72, los cuatro textos ES/EN, los
55 criterios y las jerarquías con toques repetidos. Huella idéntica de 1243 rutas antes y después
de ambas revisiones, SHA-256 `504522b760a07ae7d9c0876f1ed847b941f553d47159e8ef8e13905e0afb1e99`.
Registro añadido tras verificar las huellas. Se restauró el destino inicial de Xcode y se cerró
la sesión de trabajo. Sin cierre funcional ni integral.

## 2026-12-17 · Continuación de 20.7 · Cantidad y pruebas de reapertura

Jesús pide reducir deuda técnica y de accesibilidad mientras responde Fran. [Propuesta](20-7-deuda-propuesta.md)
y [matriz de cantidad](../accessibility/evidence/20-7-cantidad.md). La [lista de aceptación](20-7-calidad-candidato.md)
sigue abierta. Linear en lectura, 108 issues, PLU-112 en curso y sin tarea específica de 20.7. Base 4552837
con trabajo local anterior preservado. Sin activación, entrega Git, cambio de estado ni inicio de 20.8.

### Cambios observados

- En la demo sintética de Jornada, la altura solicitada en el contenedor del Stepper no hacía operables
  los extremos de los botones de 47 × 32 pt. Tampoco los mejoraba el tamaño grande. La etiqueta repetía
  la cantidad. Ahora el texto expone nombre, valor y ajuste. Más y menos tienen su propia acción localizada.
  En el iPad simulado se observaron 68 × 58 pt y respuesta en dos puntos opuestos por botón separados
  44 pt en cada eje. El giro conservó la cantidad y se recuperó la unidad inicial sin iniciar la venta.
- El mismo control se usa al revisar conceptos dictados. El ViewModel aplica cada paso a la cantidad
  vigente de su posición entre 1 y 99. El límite superior no se aplica al borrador manual. No hay
  guardado por voz. La barra compacta evita recortes en el selector y en Revisar conceptos con texto
  muy grande. Se conservaron los títulos originales. Pendiente comprobar todo el flujo en el iPad de Fran.
- Diez suites de pruebas de almacén reutilizan DiskStoreLifetime en 28 puntos adicionales. Las comprobaciones
  inmediatas y las esperas por número de cesiones pasan a exigir la liberación antes de seguir, con
  cancelación y límite de dos segundos. Se mantienen los controles sobre actores, escritores, motores,
  registros y bytes. No se repiten operaciones ni se serializan suites. El cambio no toca SwiftData de la app.
- Gobernanza detectaba trece enlaces a archivos locales ausentes. Se conservaron los nombres de las
  [seis capturas](../accessibility/evidence/08-3-client-screens.md), [cinco PDF](13-8-billing-pdf-evidence.md)
  y [dos informes](phase-16.md) con sus resultados y referencias a los recorridos o tests reproducibles.
  No se recuperaron los originales ni se reemplazaron las observaciones históricas con pruebas actuales.
  El validador permanece intacto.

### Evidencia

Xcode MCP 27.3. iPad Air M4 de 11 pulgadas e iPhone 17e simulados con 27.2. App y pruebas con destino
mínimo 27.0, Swift 6 estricto. Resúmenes temporales en ActionArtifacts/default. La instalación de ensayo
solo usó Debug-Develop y Jornada aislada. Sin permisos, credenciales reales, terminal, envío de correo
ni arranque de Production.

- Antes del cambio, 125/125 en 20 suites (RunSomeTests/27F42493-0316-4822-BEF7-C3160C59B3B4.txt).
  Caracterización 41/41 con cancelación y retención tras reutilizar la sonda (011EECAE-1C60-4EF1-8B53-1B42259EEC7D.txt).
- La prueba de pasos de dictado no compiló inicialmente por la ausencia de canDecreaseQuantity en
  CheckoutDictationTests:103. El inventario también detectó etiquetas ausentes antes de añadirlas.
  Se ajustaron la preview y las acciones opcionales para resolver la inferencia de tipos. Tras implementar,
  202/202 en 25 suites (87697357-7D02-48D0-AF24-7D1246CE4981.txt). Después se corrigieron los títulos.
- Las muestras están en la matriz enlazada, con variantes Large, XXX Large y AX 5. Contraste parcial
  de los símbolos en cuatro configuraciones. Quedan Inspector, ayudas, foco, anuncios y dispositivo real.
  El muestreo de Cerrar en el detalle de pago cubre una parte de su altura efectiva.

- Regresión antes del refuerzo de cancelación, 300/300 en 28 suites, incluidas las pruebas actuales de composición de PDF,
  extracción y revisión de borradores (RunSomeTests/E9CAB9D2-93EC-4E1B-BD27-5302BD45C0C1.txt).
  Dos suites completas consecutivas en Develop, 3288/3288 cada una sin omisiones.
  RunAllTests/E687B304-0BBD-4EC2-B0CA-71373ECC5A70.txt y AB4E8BA5-CDCE-452D-BB1C-35629458D769.txt.
- Compilación para pruebas en Develop y Production, BuildProject-Log-20261217-223614.txt
  y BuildProject-Log-20261217-223743.txt. Diagnóstico filtrado sin errores ni avisos. Persisten
  dos avisos del extractor de AppIntents en cada log bruto. No se ocultaron ni se añadió un framework.
- Localización ES/EN, 778 entradas válidas, gobernanza y git diff --check correctos. Estilo en 18 Swift.
  Cuatro candidatos de formato por cierres o parámetro funcional y dos firmas largas de test anteriores
  sin modificar. Sin nuevos excesos.

### Revisiones de esta continuación

Los PRE técnicos fueron favorables y de solo lectura. Huellas SHA-256 idénticas antes y después de cada revisión.

| Propuesta | Rutas | SHA-256 |
|---|---:|---|
| Cantidad y reapertura | 1239 | bd4b3b2d51d12336332832d0ededf8a42843db28dcb4b56db98c66b7512842c0 |
| Revisión de conceptos | 1239 | b5a64f7824578f5abceb602c2faeb72f7c269e9114da6655ed657f77f539ee54 |
| Títulos | 1240 | f0fd687257c45ef0e32d5a25f0ffbfa65cb8191f26e4549e727c450f7f54f073 |

El POST técnico y el POST de accesibilidad fueron favorables para QA local parcial. Los revisores
independientes trabajaron en modo operativo de solo lectura sobre los 28 archivos respecto a la base
local de esta continuación. La huella de las 1241 rutas versionadas o nuevas no ignoradas fue idéntica
antes y después de ambas revisiones y del PRE técnico incremental de cancelación, también favorable.
SHA-256 `9c9732ed3f12257d53fd8370650ce5047acaee8761ef1aaa1a0f6dced7ef48e1`.

- Accesibilidad sin hallazgos nuevos. Revisión de las 56 muestras de Xcode, jerarquías de Jornada
  y 55 criterios. Siguen pendientes las verificaciones de dispositivo y ayudas de la matriz.
- Técnica sin bloqueos. Se detectó que el test de cancelación no aislaba la interrupción durante
  la espera. Se conservó ese caso y se añadió otro solo en DiskStoreLifetimeTests. La referencia
  aún era nula antes de cancelar con la tarea ordinaria, 4/5 en RunSomeTests/F6320816-7FE8-4526-92BA-6A42F4911ECC.txt.
  Con el inicio inmediato la referencia ya está asignada al cancelar y se comprueba CancellationError,
  5/5 en RunSomeTests/813C79CE-7FFE-4A2B-A1A1-6D426BCC1F58.txt. Sin cambios en la sonda ni en la app.
- Una ejecución posterior no devolvió resultados utilizables. Xcode MCP indicó paquete incompleto,
  de causa desconocida. Se descarta. Las dos ejecuciones siguientes en Develop dieron 3289/3289
  cada una sin omisiones, RunAllTests/B05EAC51-7154-4E1F-B77D-59730C6D9A46.txt
  y B4B118E8-71DD-4BA0-A202-D0563EEE43FB.txt.
- Compilación para pruebas repetida en Develop y Production tras añadir el caso,
  BuildProject-Log-20261217-224206.txt y BuildProject-Log-20261217-224407.txt.
  GetBuildLog filtrado sin incidencias y dos avisos del extractor de AppIntents en cada log bruto.

POST técnico incremental favorable sin hallazgos. El revisor comprobó el nuevo caso de cancelación,
las pruebas y ambas compilaciones. Misma huella antes y después en las 1241 rutas, con este registro
añadido después de la comprobación. SHA-256 `56c7f93f3149fd5d086da506c6481deaf3c6880ca9143b83ae36c2116a456f1d`.
No se repite la auditoría de accesibilidad al no haber cambiado la interfaz. La validación sigue
siendo local y parcial. No se cierra 20.7 ni se acepta un candidato.

## 2026-12-17 · 20.7 en desarrollo local parcial

[Propuesta](20-7-calidad-propuesta.md), [inventario y plan de validación](20-7-calidad-candidato.md),
[guía para Fran](20-7-guia-fran.md) y [matriz de pago](../accessibility/evidence/20-7-pago.md).
Jesús pide avanzar mientras Fran responde. Linear en lectura, PLU-112 en curso y sin tarea específica de
20.7 entre las 108 consultadas. Base main 4552837 con trabajo local previo. Sin cambio de versión, esquema,
argumentos del propietario, servicios, estado de Linear, entrega Git, inicio de 20.8 ni activación real.

### Corrección y pruebas

El recorte de PLU-91 se reprodujo en iPhone 17e 27.2 en AX 5. El método sin elegir y el título de detalle
se cortaban. El selector opcional muestra las alternativas en filas y el detalle
integrado usa la barra compacta a tamaño accesible. El borrador integrado usa el rótulo breve para dejar sitio a ambas acciones.
La pantalla del mostrador conserva Venta. Se añade una muestra de venta sin método. El modelo, los cálculos,
la confirmación y las escrituras no cambian.

Xcode MCP 27.3 con destino iPad Air M4 de 11 pulgadas 27.2. Artefactos temporales en ActionArtifacts/default.

- Antes de modificar presentación, 21/21 de CounterCheckoutTests y CounterCandidateTests con retirada de
  selección y bloqueo en revisión, textos de tres permisos en ambos idiomas, Crashlytics y ocho argumentos
  de prueba con identidad de Production en el resolver de Develop. RunSomeTests/0B79F71C-BC11-4D77-BCE4-F71CA351A98B.txt.
- Tras los cambios, RunSomeTests/760D3616-8736-4F36-9D43-FE699633EFEA.txt con 219/219 en 24 suites.
  RunAllTests/9D26688E-C90F-41D2-8CFE-B325F3A8163B.txt con 3285/3285 en Develop, sin omisiones.
  Las siete suites de migración suman 18 resultados, cinco de BillingDocumentsSchemaMigrationTests.
- BuildProject para pruebas con Develop y Production. Registros BuildProject-Log-20261217-215140.txt
  y BuildProject-Log-20261217-215243.txt. GetBuildLog filtrado sin errores ni avisos. Cada log bruto tiene
  dos avisos del extractor de metadatos por ausencia de AppIntents.framework. No se suprimen ni se añade
  una dependencia sin uso. Ambos productos de simulador mantienen 1.0.0 (1). Se inspeccionaron permisos,
  recogida de fallos y marcadores de prueba en los paquetes. Sin arrancar Production. La rama sin fixtures
  compila, sin evidencia de ejecución de esa rama en esta sesión. Pendiente verificar Release.
- 39 muestras de preview conservadas fuera de Git, siete del estado anterior y 32 tras la corrección.
  Incluyen iPhone vertical e iPad en ambas orientaciones, ES/EN, claro y oscuro, Large, XXX Large y AX 5.
  El [registro](../accessibility/evidence/20-7-pago.md) separa las observaciones de los ensayos pendientes.
- Localización 774 entradas sin errores. Política de formato en seis Swift, sin líneas de más de 120 columnas.
  Tres candidatos de formato anteriores en el segundo escenario de migración sin modificar, por cierres
  y parámetro funcional. Cero nuevos. git diff --check limpio. Gobernanza conserva los 13 enlaces temporales ausentes
  de partida, misma salida SHA-256 eaccb406a6fb5b3ebadd3fb13be574868082f3ac4209da8a5845f6d89c74f977.

### Prueba de migración intermitente

La primera suite completa pasó 3285/3285 (0E6B7E2C-357D-4BEC-A92C-EA5DF05EC7FB). La segunda, tras
ampliar el cambio del selector, obtuvo 3283/3285 (95134E87-D819-4B2B-A546-35BD7B3422DB).
En BillingDocumentsSchemaMigrationTests, versiones 1 y 2, la línea 97 aún observaba un ModelContainer
al salir del bloque tras leer la entrega. Se reprodujo el mismo tipo de fallo de 20.6. Se desconoce la
causa interna. No falló una comparación de datos. Se mantuvieron las cuatro versiones y las comprobaciones
de contenido y bytes. La prueba parametrizada reutiliza el directorio aislado y DiskStoreLifetime de 20.6
en sus tres fronteras. Solo continúa tras observar la referencia débil nula. Una retención persistente
falla al agotar dos segundos. No hay reintento de la operación ni cambios de esquema o de código de migración.
Las pruebas de control del propio helper están incluidas en la selección. Tras el ajuste, la otra ejecución
completa también pasó 3285/3285 (7930A4C0-A929-4D6F-80A1-5C497474AFB2.txt). Esto no garantiza ausencia de intermitencias futuras.

### Ensayo de la parte compartida en Jornada

DeviceInteraction con Debug-Develop y exclusivamente el argumento de Jornada. Cabecera de demostración
verificada. Inicio simulado en memoria, sin aceptar permisos ni registrar cobros. La demo conserva
cinco pestañas. No valida la navegación normal, el dictado, el terminal, la emisión ni la recuperación.
Artefactos temporales de DeviceInteractionSynthesize con sufijos -hierarchy.txt y -screenshot.png.

- En la primera iteración, Fran QA Demo-21_42_33_964, 21_42_39_692, 21_42_44_140, 21_42_53_871,
  21_42_59_109, 21_43_03_676, 21_43_12_355 y 21_43_17_158 documentan elección, giro y retirada.
  El menú del sistema exponía opciones contiguas de 38 pt y un selector de 34,5 pt dentro de la fila.
  Se revisó la propuesta para mantener la misma selección por filas en todos los tamaños.
- Con el selector definitivo, filas de 548 × 74 pt y dos puntos de activación por opción separados
  verticalmente 44 pt. Seleccionar, girar con tarjeta y retirar la elección dejó el botón inactivo y
  la venta pendiente tras cerrar. [Tiempos de las capturas](../accessibility/evidence/20-7-pago.md).
  Falta verificar el área efectiva de Cerrar y las ayudas en el dispositivo físico.

### Revisión independiente de 20.7

PRE técnico favorable a la propuesta parcial, sin hallazgos. Huella idéntica antes y después en 1234 rutas
versionadas o nuevas no ignoradas, SHA-256 75c2e945b1bbae4b7aab42d5e2ecfba9e5d8832cc7acbe2dd2fc592cf48bf194.
PRE incremental favorable para retirar el menú con opciones de 38 pt. Huella idéntica en 1238 rutas
antes y después, SHA-256 1a5678fc0bb621a464646c8b0898b9c6388d6b0d2fe243911bcb8879f4fd4f27.
PRE incremental favorable para el ajuste de 18.1, misma huella en las 1238 rutas antes y después,
SHA-256 a6ff3eb52229904dc49fa414804ce8ae6546845a4478e3295178742b7f5204a2.

Primer POST técnico y de accesibilidad en lectura sobre 1238 rutas, SHA-256 idéntico antes y después
a8e96a1f9c444e3fa1ae24de23bd9b34dd5f4da36f056d7621fa7037f7ebc53b. El revisor técnico señaló que
cerrar la venta invalida el reintento de la orden de pago. La guía separa reintentar sin cerrar ni cambiar
de método de consultar el estado tras interrumpir y conciliar antes de repetir. Al reabrir tras cancelar
la revisión inicial indica volver a elegir Efectivo. La revisión de accesibilidad detectó que el antiguo
marcador no explicaba la opción sin método. Se sustituyó por Sin método de pago y No payment method
selected en el catálogo, manteniendo el valor opcional y el resto de la presentación. Se repitieron
las 16 previews afectadas y la interacción de selección y retirada.

La selección tras los cambios de texto obtuvo 218/219 (07584892-05B6-4B18-BDF3-CB4777E7B49D.txt).
En CounterEntryTests:59, la expectativa inmediata de liberación todavía veía el primer contenedor.
El PRE incremental fue favorable para usar DiskStoreLifetime en esa comprobación, misma huella en las
1238 rutas antes y después, SHA-256 0a0fa4d0a6ff4bc825bbf06458764811d88d4dca1fa36bd5c3e0b026b06dcba5.
La reapertura exige ahora observar la liberación antes de seguir, con el mismo límite de dos segundos.
No cambia la comprobación de cuenta ajena o pérdida de filas. Queda vigilar otros tests históricos que
dependan del instante de liberación. Formato final en siete Swift sin candidatos nuevos.

Validación tras las dos correcciones de revisión. Xcode MCP, Develop, 219/219 en RunSomeTests/9506EBDF-21DA-44DC-BC18-6676A493683D.txt
y 3285/3285 en RunAllTests/3CC75976-D3CF-4A02-94BE-548C86A77AC8.txt. Compilación para pruebas en ambos esquemas,
BuildProject-Log-20261217-220004.txt y BuildProject-Log-20261217-220112.txt. Sin diagnósticos estructurados,
los mismos dos avisos de AppIntents por registro bruto y las mismas comprobaciones de paquetes.

Ambos POST incrementales favorables para QA local parcial. El revisor técnico confirmó la corrección
del orden de recuperación de la guía y el ajuste de CounterEntryTests. La revisión de accesibilidad
confirmó el nuevo rótulo, las 16 muestras repetidas y la retirada del método en el simulador.
Huella idéntica antes y después en 1238 rutas, SHA-256
d0298557f7505373a34e255f385b13319cae5fc929711013b4ea6ddc733207bd. Este registro se añade después.
Sin hallazgos nuevos. Siguen abiertos PLU-91, la validación física, Release, los avisos y los demás
pendientes del inventario. No hay cierre funcional ni integral, distribución ni autorización de uso real.

## 2026-12-17 · 20.6 en desarrollo local parcial

Jesús pide continuar mientras Fran responde. [Propuesta](20-6-recuperacion-propuesta.md) y
[ensayo de recuperación](20-6-ensayo-recuperacion.md). Linear consultado, PLU-112 en curso y sin tarea
específica 20.6 localizada entre las 108 del proyecto. Sin cambios de estado ni entrega Git. Solo tests
y documentación. Sin modificación de la app, servicios, esquema, dependencias, distribución ni inicio de 20.7.

### Qué se recuperó

- El ensayo en disco conserva catálogo, pagos, existencias, operaciones pendientes y PDF originales en la
  jornada de 20.1. Termina con dos unidades, 70,70 € en dos cobros sin ficha y dos documentos de series
  diferentes. La copia se toma tras el segundo cierre con la subida de factura pendiente. Se simulan un
  fallo anterior a la aceptación y una pérdida de respuesta posterior. El motor reanuda explícitamente
  la misma solicitud en el destino. Un render por familia, dos objetos en el almacenamiento simulado.
- La identidad ajena y la ausencia de vínculo impiden abrir los datos en el ensayo. Con vínculo simulado
  correcto se leen. Una versión desconocida del registro conserva los bytes. La prueba impide crear un
  almacén de sustitución si la ruta falta. Pendiente comprobar pérdida de archivos y cierre forzado reales.
- Falta decidir con Fran el último cambio que debe recuperarse, quién puede hacerlo y cómo continuar.
  Pendientes diseño de copia protegida y verificación de su procedencia y titular, prueba en otro dispositivo,
  reanudación tras cierre desde la app y validación de los servicios reales autorizados. No se ha tocado
  el Keychain real. La prueba con directorios temporales no habilita restauración en la app.

### Validación de 20.6

PRE técnico independiente favorable, huella idéntica en los 1227 archivos versionados y nuevos no ignorados,
`abd45401aaa703b2c71c810605e23cbb757d55b6ee7ad996df56c9688d7e8908`.
Se reprodujeron cuatro fallos de liberación inmediata en cinco resultados. La prueba exige ahora referencia
débil nula antes de reabrir, con cesión cooperativa cancelable y máximo de dos segundos. Si se sigue
reteniendo el contenedor se lanza un error. Se conservan las comprobaciones de contenido e idempotencia.
No se conoce la causa interna de la retención momentánea ni se presupone que desaparecer la referencia
equivalga a terminar el proceso.

Xcode MCP 27.3, Swift 6 estricto, target de app 27.0, iPad Air M4 de 11 pulgadas simulado con 27.2.
Se actualizaron los listados de tests al reconocer Xcode los archivos nuevos y se separaron dos llamadas
asíncronas de sus macros de comparación para compilar la prueba de jornada. Seis resultados nuevos en total.

| Acción | Alcance | Pasan | Resumen local |
|---|---|---|---|
| RunSomeTests | Referencia previa, fallan stock 118 y cierre 27 y 55 | 1/5 | `BBD6AE94-C83B-40CC-83D1-93EF501AB8F4.txt` |
| RunSomeTests | Liberación diferida frente a comprobación inmediata | 1/2 | `1D498AC8-09BC-4C88-87BC-BCB6AF4FAA9B.txt` |
| RunSomeTests | Comprobación acotada y series originales | 7/7 | `54E61252-7552-47D2-961F-545AF8C1D5D4.txt` |
| RunSomeTests | Falta el directorio de destino antes de implementar la copia | 1/2 | `2F4A0422-AE77-4BAF-8494-C8C437167AB2.txt` |
| RunSomeTests | Acceso, copia aislada y liberación | 9/9 | `F91CBCBD-EA76-42B1-A623-E7054F075757.txt` |
| RunSomeTests | Jornada con respuesta de subida perdida | 1/1 | `92265D98-204D-46CE-857E-FDD3EFB9D883.txt` |
| RunSomeTests | Indisponibilidad previa aún simulada como respuesta perdida | 1/2 | `05351002-9568-495B-BD3B-370420BE6ABB.txt` |
| RunSomeTests | Regresión focal con ambos tipos de interrupción | 91/91 | `F3C4A7DC-0FC6-4FEE-A638-40CB66AFED3B.txt` |
| RunAllTests | Develop completo sin omisiones | 3272/3272 | `7BE30EB3-BA35-4D15-8744-81A3417FD2D2.txt` |
| RunSomeTests | Repetición de disco y jornada | 11/11 | `F1F3EA36-BE54-4A34-BCCA-7A0F59C3D118.txt` |
| RunSomeTests | Segunda repetición de disco y jornada | 11/11 | `3B486F4D-D2D6-440E-9C28-42975B6D5405.txt` |

BuildProject para pruebas Develop `BuildProject-Log-20261217-211514.txt` y Production
`BuildProject-Log-20261217-211620.txt`. GetBuildLog sin errores ni avisos. En ambos logs completos se
mantienen dos avisos previos del extractor de AppIntents. Estilo auditado en siete archivos Swift, un candidato
con closure de operación. SwiftUI, previews y accesibilidad N/A por alcance exclusivo de pruebas y documentación.
Gobernanza con la misma salida que al inicio, 13 enlaces históricos ausentes. git diff --check limpio.

Primer POST independiente sin hallazgos funcionales, con huella idéntica en los 1233 archivos,
`43d44cad52c44732ef99b4eb7df624d21c02e98233ccd3f755660506c7d917e2`. Se corrigió el P3
de formato de bloques con efectos en las pruebas. Verificada la equivalencia del texto Swift salvo espacios
y saltos de línea. Nueva validación para pruebas de Develop `BuildProject-Log-20261217-211927.txt`
y Production `BuildProject-Log-20261217-212023.txt`. Mismos diagnósticos y avisos previos del extractor.
RunAllTests Develop 3272/3272 sin omisiones en `584DDB97-A54D-4596-9D25-CA1FE79C3241.txt`.

POST técnico focal favorable para desarrollo local parcial. Huella idéntica en los 1233 archivos,
`a4ff9c864d0cf9f861f19ac5da0708e5a17c1561bf5ef6328f6cfb6dbb67f983`.
Xcode MCP volvió a Develop con iPhone 11 y cerró el espacio abierto para el ensayo. Sin cierre de la subfase.

## 2026-12-17 · 20.5 en desarrollo local parcial

Jesús pide avanzar mientras Fran responde. [Propuesta](20-5-documentos-propuesta.md),
[guion de ensayo](20-5-ensayo-documentos.md) y [matriz de accesibilidad](../accessibility/evidence/20-5-documentos.md).
Linear en consulta. PLU-112 en curso, PLU-100 y PLU-111 entregadas. PLU-101, PLU-108 y PLU-110 en backlog.
Sin tarea específica 20.5 localizada. Sin cambios de estado, entrega Git, distribución ni servicios live.

### Historial → Detalle → Consultar documento

- El lector pide al repositorio de 13.10 las solicitudes locales de esa venta bajo la autorización del titular.
  Solo acepta el documento del cierre si coincide la operación, incluido su pago, con la política de 13.12.
  Abre el PDF conservado en memoria con PDFKit, sin regeneración ni numeración. La venta anulada muestra
  el original con aviso. Si cambia la venta, se cierra el detalle o la app pasa a segundo plano se retira la consulta.
- Sin recibo de subida se ofrece volver a leer. La acción no impulsa la subida. Solo una venta cerrada con
  recibo final y fuera de la demo ofrece preparar correo. Fran introduce una dirección para esa petición.
  La composición de 13.11 relee el PDF. Se compara el documento, titular, recibo y contenido antes de abrir
  Mail. El envío es manual. Cancelar permite corregir y repetir. El borrador que el usuario guarda en Mail
  está fuera de la app. La cola de salida no acredita recepción.
- Ensayo automatizado con ambos tipos, sin ficha de cliente, pérdida de respuesta de una autoridad de prueba,
  render real con plantillas provisionales, almacenamiento simulado y reapertura de SwiftData en disco.
  Dos llamadas con la misma solicitud, un solo render y un único objeto por caso. El doble de Mail comprueba
  conservación del adjunto en cancelación, fallo, borrador y cola. Se prueban también cambios de adjunto,
  sesión revocada, cierre durante la preparación, venta anulada y selección entre familias.
- Sin emisión o envío reales. La composición normal conserva las solicitudes pendientes de 20.4. Las ventas
  de la demo permiten leer muestras durante la sesión sin abrir Mail. Faltan decisiones de Fran y asesoría
  sobre emisión, series, emisor y conservación, comprobar permisos y transacciones remotas, completar la
  recuperación de subidas pendientes tras cierre, restaurar originales tras pérdida y validar el iPad,
  Mail configurado y accesibilidad. No se ha abierto 20.6.

### Validación de 20.5

- PRE independiente favorable con 1218 archivos y huella SHA-256 idéntica antes y después,
  `b2fbe3881fe45e8fdad3398c8657ab0d71f074e1b11d6e51a05fc2663cda8687`.
- Xcode MCP 27.3. Target de app 27.0, Swift 6 estricto, iPad Air M4 de 11 pulgadas simulado con 27.2.
  RunSomeTests con dos fallos iniciales `A5ABA031-D4E2-4A2A-9B75-D2AE68965671.txt`,
  después 34/34 en `53F563CE-C1AA-45AF-8D5A-55A4F8E9D894.txt`, 54/54 en
  `5DEF1966-3643-40DB-9CCB-2A592E5B2FE1.txt` y 57/57 en `590806BB-3E80-4014-B010-01BD09CABDD7.txt`.
  Nueve resultados nuevos y dos casos de la demo ampliados.
- BuildProject para pruebas Develop y Production `BuildProject-Log-20261217-205119.txt` y
  `BuildProject-Log-20261217-205227.txt`. GetBuildLog sin errores ni avisos. Los logs completos mantienen
  los dos avisos previos del extractor de AppIntents por esquema. 18 capturas revisadas. 774 entradas
  localizadas ES/EN sin errores. Estilo revisado en 13 archivos Swift. Los dos candidatos usan closures y
  las dos líneas largas de UUID ya existían. Gobernanza conserva la salida de los 13 enlaces históricos ausentes.
- Primera suite Develop 3264/3265, RunAllTests `45F9783A-6777-46E9-AC32-50CDFFACA72F.txt`. Único fallo
  en StockSyncDurabilityTests.swift, línea 118, por la referencia débil al ModelContainer tras el acuse.
  Antecedentes en [fase 13](phase-13.md). Fuente intacta, sin atribuir causa.
- Repetición aislada de stock 1/2, mismo fallo en RunSomeTests `3E6BBCB5-895E-4B66-AB1B-0FCF5A439664.txt`.
  Segunda suite completa Develop 3265/3265 en RunAllTests `3005665A-C430-495F-BCE5-3940C79765E5.txt`.
  La intermitencia queda abierta.

- Primer POST independiente general y de interfaz. Huella idéntica en los 1226 archivos versionados y
  nuevos no ignorados, `32956c8b88f5daf09df8ab749b15e4c063300f2a9e73f70638cc2b998bad9b2f`.
  Dos P2 reproducidos en RunSomeTests `0786550D-ECF1-4438-BC5D-29A91271605C.txt`. A las 23:30 GMT el visor
  podía mostrar el día siguiente y una venta anulada con subida pendiente prometía correo después de subir.
  El encabezado usa ahora el mismo día gregoriano GMT que el original en el idioma de la pantalla. La subida
  pendiente describe solo el estado de conservación. Se prueba el cruce de medianoche en ES/EN y el bloqueo
  de correo en venta anulada antes y después del recibo. 58/58 en `4D158C36-6325-43A1-9B8C-3D0F6D4A772D.txt`.
  Diez resultados nuevos frente a 20.4a en total. Nueve capturas actualizadas en la matriz de 18.
- BuildProject para pruebas Develop `BuildProject-Log-20261217-205930.txt` y Production
  `BuildProject-Log-20261217-210057.txt`. GetBuildLog sin errores ni avisos. Persisten los dos avisos
  de AppIntents en cada log completo. RunAllTests Develop `D30E377F-C942-4816-84C3-5241DB4FF8EA.txt`
  con 3264/3266. Fallan StockSyncDurabilityTests línea 118 y SaleClosureDurabilityTests línea 27 para factura.
  Al aislar ambas suites, 3/5 en RunSomeTests `10F83098-47F8-4E40-B4AB-97F2EA8463A1.txt`. Pasan ambos casos
  de stock y la factura. Fallan las líneas 27 para ticket y 55 para subida fallida en SaleClosureDurabilityTests.
  Todas estas expectativas comprueban que la referencia débil al ModelContainer ya sea nula. Ambos archivos
  están intactos frente a la copia inicial. Falta investigar la causa en las pruebas de reapertura.
  Sin modificar el código, repetición completa 3266/3266 sin omisiones en RunAllTests Develop
  `F6CEF285-614F-41D6-B772-C97F09C266E8.txt`. La repetición no acredita estabilidad.

- Segundo POST técnico y de interfaz favorable para desarrollo local parcial. Huella idéntica en los 1226
  archivos antes y después, `3e970badbd9a14d2b527b462d1cfa17a7b1dc72cdcf566c0096cd72307e8341c`.
  Ambos P2 corregidos. Matriz de 55 criterios con 32 pendientes, 12 limitados y 11 N/A motivados.
  Pendiente Inspector y ensayo en dispositivo con ayudas, PDF, teclado, foco, anuncios y Mail.
  Xcode MCP volvió a Develop con iPhone 11 y cerró el espacio abierto para la validación.
  Sin cierre funcional ni integral.

## 2026-12-17 · 20.4a en desarrollo local

Jesús pide continuar mientras Fran responde. [Propuesta](20-4a-checkout-dictation-proposal.md),
[ensayo pendiente de iPad](20-4a-ensayo-ipad.md) y [matriz de accesibilidad](../accessibility/evidence/20-4a-checkout-dictation.md).
Linear en consulta. PLU-112 en curso, PLU-47 y PLU-100 entregadas, PLU-9 en backlog. Sin tarea específica de
20.4a localizada. Sin cambio de estado, entrega Git, distribución, cambios de esquema, permisos ni servicios live.

### Qué probar en el mostrador

- Venta editable → Añadir servicio o producto → Dictar campos. La hoja solo copia búsquedas marcadas.
  Una referencia del catálogo activo por concepto, incluso con una sola coincidencia. Corregir búsqueda y
  unidades, comprobar tipo y PVP. Una referencia indistinguible por nombre, tipo y PVP no se puede elegir.
  Añadir a la venta congela las líneas y las envía juntas en una edición del borrador. El motor calcula el
  importe. Reintento con las mismas identidades y condiciones tras fallo previo a aceptación. Comprobar
  vigencia de la venta, el selector y la última oferta observada. Selección manual directa sin cambios.
- Documento → Factura editable → Dictar campos. Se pueden copiar nombre, NIF, dirección, CP, ciudad y
  provincia por partes. Cada toma empieza sin marcas. Las correcciones anteriores se conservan salvo
  sustitución explícita. Los campos siguen editables. El identificador no se certifica. En ticket y en una
  solicitud guardada no se ofrece esta acción. Sin ficha, pago, numeración, emisión o envío por voz.
- Se reutiliza la captura acotada de 20.3a y una sesión local sin herramientas. La extracción requiere
  fragmentos literales que cubran toda la frase. Límites conservadores de la propuesta local para el ensayo
  de 20 segundos, de uno a seis conceptos con cantidad entera explícita de 1 a 99. CP de cinco dígitos
  conservando el cero inicial. El NIF admite grupos literales o deletreo limitado. En caso de rechazo,
  repetir o usar teclado. Las pruebas ejercitan evidencia sintética y sesiones simuladas. El micrófono,
  la calidad de reconocimiento, el modelo real, el tiempo y los permisos en el iPad siguen sin verificar.
- Quedan la generación del iPad y los recursos de voz, las categorías y el circuito actual de Fran.
  La emisión, entrega y consulta de 20.5 siguen planificadas. La decisión fiscal de 20.1 continúa abierta.

### Validación de 20.4a

- PRE independiente favorable con 1211 archivos y SHA-256 idéntico antes y después,
  `921aa6c5f7c19176c35a987aa54414d160d82c6be02542bb5980995e93ecf073`.
- Xcode MCP 27.3, simulador iPad Air de 11 pulgadas M4 con 27.2, target 27.0, Swift 6 estricto.
  RunSomeTests con dos fallos iniciales `4B4159F4-FAC7-44CE-A9D3-0ED1416B8E42.txt`. Al reconocer Xcode
  la nueva vista sincronizada, 71/71 en `ACF8E7AE-1F65-467C-B46E-5DD2B49D8C68.txt`. Otros dos fallos
  en `DF2D48CC-61BE-4CC9-AE38-37E00AFCF1E2.txt` revelaron que «uno o dos» podía proponer 1O2 y que
  algunos comandos pasaban como parte del nombre. Se reforzó el rechazo y se diferenciaron visualmente
  referencias elegidas y disponibles.
- RunSomeTests 74/74 en `653A6BBE-F03A-4405-AFF8-15B1412FDD93.txt`. Incluye venta mixta por 55,20 €,
  reintento sin duplicar, cambio de PVP, duplicados, propuestas antiguas, dictado por partes y corrección de NIF.
  RunAllTests Develop 3246/3246 sin omisiones, 40 resultados nuevos en las dos suites de 20.4a,
  `A8F82783-9C9E-4570-85E0-4A58D29464F9.txt`. BuildProject para pruebas de Develop y Production
  `BuildProject-Log-20261217-201034.txt` y `BuildProject-Log-20261217-201137.txt`. GetBuildLog sin errores
  ni avisos. Persisten dos avisos previos del extractor de AppIntents por esquema en los logs completos.
- 15 capturas revisadas, 748 entradas ES/EN sin errores, git diff --check limpio y 19 archivos Swift revisados.
  Los dos candidatos de estilo son firmas previas con closures. Dos líneas largas previas de UUID en la
  preview de documentos. Gobernanza conserva la misma salida de los 13 enlaces históricos ausentes.

- Primer POST con huella idéntica en los 1217 archivos versionados y nuevos no ignorados,
  `bca70001990dafbfe328ebcfdadbfb938e9dca29928dcbe3c04eaa11227020c6`. La revisión técnica detectó
  ambigüedad entre «be o uve» y los identificadores con una O deletreada y cifras tras el guion.
  Seis fallos reproducidos en RunSomeTests `8E5AFB82-6676-402D-A545-B650B9D4A556.txt`. Se separaron
  bloques de deletreo y cifras en ES/EN. Una O aislada solo se admite dentro de un bloque de al menos
  cuatro letras individuales. En caso de rechazo queda el teclado.
- La revisión de accesibilidad detectó controles sin efecto y el mensaje de búsqueda vacía ante pérdida del
  catálogo. Se diferencian carga, error y ausencia de referencias activas. La búsqueda y las cantidades
  solo aparecen si se pueden editar. Se conserva la selección para recarga o descarte. Se corrigió el
  registro de la cabecera fiscal AX 5 y se repitieron las capturas de elección y catálogo vacío.
- Nueva pasada RunSomeTests 84/84 en `B72C6B83-DD29-4297-A550-DE320A7A10CC.txt`. Suite completa
  de Develop 3256/3256 sin omisiones, incluidos 50 resultados de 20.4a en RunAllTests
  `5E4AA73F-D1F4-4650-8642-3DBFB85402B7.txt`. BuildProject para pruebas de ambos esquemas en
  `BuildProject-Log-20261217-201614.txt` y `BuildProject-Log-20261217-201712.txt`, mismos avisos de
  AppIntents. 18 capturas finales revisadas y 748 entradas localizadas sin errores.
- POST focalizado de ambos especialistas favorable para desarrollo local. Se comprobaron los tres
  hallazgos corregidos y la igualdad de huellas antes y después en los 1217 archivos,
  `6e9d62a166d907a62890550198b1cfccfe56aae7f4baec2f5232eeec84b1c927`.
  Se restauró el destino inicial y se cerró el proyecto abierto para Xcode MCP. Pendiente el ensayo físico
  y la comprobación integral de accesibilidad. Sin cierre de demo ni autorización de uso real.

## 2026-12-17 · 20.4 en desarrollo local

Jesús pide continuar mientras Fran responde. [Propuesta revisada](20-4-checkout-proposal.md),
[guion con datos ficticios](20-4-ensayo-mostrador.md) y [registro de accesibilidad](../accessibility/evidence/20-4-checkout.md).
PRE técnico favorable. Linear conserva PLU-112 en curso y PLU-82, PLU-93 y PLU-100 entregadas. Sin tarea
propia de 20.4 localizada. Sin cambios de estado, entrega Git, distribución ni servicios live.

### Cobro y solicitud manual

- Cobrar reutiliza el modelo de Jornada y separa cuatro grupos. Por cobrar, en curso, borradores y pagadas
  pendientes de documento. Los importes salen de SaleCalculator y las líneas conservan el PVP al añadirlas.
  El catálogo es la única entrada desde la pantalla. No hay un precio libre. El avance por línea y los
  descuentos existentes se mantienen hasta contrastar el recorrido con Fran.
- El mostrador sitúa el siguiente paso y el total al principio de la venta pendiente de pago o documento.
  Incluso con saldo suficiente, exige revisar líneas, unidades, precios, impacto en stock y método. El aviso
  de tarjeta recuerda el cobro externo. Cancelar revoca la intención sin descontar. Se conserva el comando
  confirmado para reintento y el registro local atómico. La demo integrada mantiene su recorrido anterior.
- El documento solo está disponible tras pagar. La composición sin autoridad permite guardar y recuperar la
  solicitud local vinculada al titular. No ofrece generación ni intenta reservar. Ticket sin destinatario y
  factura editable antes de confirmar. Una vez guardada, la solicitud se consulta sin editar. Su existencia
  no acredita emisión. Sin número ni PDF, la venta sigue en Cobrar. No se ha modificado el esquema.
- Pruebas Swift Testing sobre SwiftData en memoria, autenticación sintética y composición de mostrador.
  El servicio profesional a 24,20 € deja el stock intacto en efectivo y tarjeta. En la venta mixta, 39,70 €
  con 6,89 € de impuesto, el saldo pasa de cinco a cuatro. Repetir el pago conserva el resultado. Una línea
  de dos envases a 31,00 € con 5,38 € de impuesto deja dos. Dos pagos, tres movimientos contando la entrada
  inicial y cero clientes. Se reabre el mismo ticket pendiente y la misma solicitud de factura con código
  postal corregido a 01234. En otra venta, cancelar, cambiar de método y confirmar un déficit deja −1.
- Pendientes el recorrido físico, accesibilidad integral, respuesta sobre descuentos, categorías y decisión
  fiscal. Dictado de venta y destinatario en 20.4a. Emisión y entrega en 20.5. Recuperación tras interrupción
  real y cambio de dispositivo en 20.6. Sin cierre de subfase.

### Validación

- Xcode MCP 27.3, SDK 27.3, app 27.0, Swift 6 estricto. Simulador iPad Air de 11 pulgadas M4 con iPadOS 27.2.
  En ActionArtifacts/default/RunSomeTests, cuatro fallos iniciales en `516FE21F-A7AF-457B-B3A4-1069E1C4213D.txt`.
  La prueba de IVA también usaba un literal binario inexacto, corregido con Decimal desde texto.
  Primera pasada 4/4 en `957E5634-7B3E-47C0-8DE1-C2D994004CB8.txt`. La prueba posterior de acceso directo
  detectó que un intento de generar dejaba marcada una solicitud como fallida y que la interfaz aún remitía
  a Jornada. Dos fallos en `4653C6C3-F97D-4BB5-B00E-C00205EEC549.txt`. Tras bloquear el intento en la fachada
  y corregir el mensaje, 33/33 en `04CE5850-69DF-4E02-923F-A10D3516ED7A.txt`.
- Se ancló la observación al cambiar de carga a lista. Una prueba nueva abre almacén vacío, observa el
  primer borrador y vuelve a entrar por identidad. Junto al tablero, 19/19 en
  `EFDA59E6-9DBC-4860-A8D7-022B6B995386.txt`. El estado inicial se verificó con la preview interactiva.
- Suite Develop 3203/3203 sin omisiones, incluidos siete resultados de 20.4. RunAllTests
  `076992D2-BA03-490A-BFAB-9D06BE917DDC.txt`. BuildProject para pruebas de ambos esquemas
  `BuildProject-Log-20261217-193654.txt` y `BuildProject-Log-20261217-193830.txt`. GetBuildLog sin errores
  ni avisos. Los logs completos conservan dos avisos previos del extractor de AppIntents por esquema.
  Se revisaron 21 capturas. Validación ES/EN de 721 entradas y comprobación de estilo en 25 archivos Swift.
  Gobernanza reproduce la misma salida que 20.3a con 13 enlaces históricos ausentes.
- PRE de 1204 archivos sin cambios, huella SHA-256 `c4ea7778c1355e8b2aeebe552481cb62a53cdd22f3d073843dadd05100fe1a99`.
- La primera revisión POST conservó la huella de los 1210 archivos versionados y nuevos no ignorados,
  `1de095bca41ab39bccc432daaa8b94f2c1aa4034ecc06f4edbc0dc155b4d9821`. Se corrigió el título del
  reintento de registro de pago tras perder la respuesta. Se conserva la misma identidad y fecha con el
  mismo método. Cambiarlo vuelve a exigir revisión. También se mantiene visible el fallo de guardado de
  la solicitud con el formulario editable y se reforzó el contraste de títulos e instrucciones.
- RunSomeTests con tres resultados en rojo `83D47A47-7995-462C-B1AE-4ED04A1A0761.txt`, después 37/37 en
  `A872CEF0-ACFA-4B6D-9493-1BEC372614B4.txt`. Suite completa 3206/3206 sin omisiones, incluidos diez
  resultados nuevos en 20.4, RunAllTests `53BFE5E6-2C34-472F-9061-D48DF4BA4316.txt`.
  Compilaciones para pruebas de ambos esquemas en BuildProject `BuildProject-Log-20261217-194715.txt`
  y `BuildProject-Log-20261217-194822.txt`, con los mismos avisos de AppIntents. Localización ES/EN de 724 entradas
  sin errores. Se revisaron las 24 capturas finales y el estilo de 26 archivos Swift. Los dos candidatos
  de formato con closures y las dos líneas largas del inicializador de UUID eran previos a esta subfase.
- Revisión focalizada final favorable de ambos especialistas para desarrollo local. Se confirmaron los
  tres cambios solicitados y las limitaciones de la matriz. Huella SHA-256 idéntica antes y después en los
  1210 archivos, `b6ef00d0a78f2d3a23127016770b60ca0250126e919dae0b15484c7d77c0cd3d`.
  Se restauró el destino inicial de Xcode y se cerró el proyecto abierto para las comprobaciones.

## 2026-12-17 · 20.3a en desarrollo local

Jesús pide avanzar mientras Fran responde. [Propuesta](20-3a-dictation-proposal.md), [ensayo pendiente](20-3a-ensayo-ipad.md)
y [registro accesible](../accessibility/evidence/20-3a-dictation.md). PRE independiente favorable con huella idéntica
de 1188 archivos. Linear mantiene PLU-112 en curso, PLU-47 Done y PLU-9 y PLU-70 en backlog. Sin tarea 20.3a
localizada ni modificación del tracker. No se abre 20.4 ni se activan servicios, distribución o captura en pruebas.

**Resultado y decisiones locales**

- En el mostrador normal, Dictar campos abre una hoja. Empezar comprueba Apple Intelligence, idioma ES/EN y
  activos instalados antes de solicitar micrófono. Una captura a la vez, máximo 20 segundos por frase para
  acotar el audio efímero. Al detener se procesa el audio en memoria y se revisan los campos. Al interrumpir
  se descarta la petición. El usuario puede volver a empezar explícitamente. Las dos claves de uso de 16.4
  están localizadas. Solo se solicita acceso al micrófono en esta ruta de [transcripción local](https://developer.apple.com/documentation/speech/asking-permission-to-use-speech-recognition).
- En Data se usan el tap Sendable de AVAudioEngine, AVAudioConverter, SpeechAnalyzer, SpeechDetector,
  SpeechTranscriber y una sesión local nueva de Foundation Models sin herramientas. Solo se admiten fragmentos
  literales con gramática acotada. Los importes exigen moneda, hasta dos decimales y lectura exacta.
  Las cantidades son enteras. Hay soporte de números simples en cifras y en letras del cero al 99.
  La aplicación no guarda audio, transcripción, prompt o propuesta, ni los remite a telemetría.
- La ficha física admite nombre. Para PVP se usa Servicios con el vínculo elegido a mano. La propuesta
  comercial conserva el tipo, referencia, impuesto y descuento. La categoría se muestra solo como referencia
  si figura en la frase. Asignarla requiere el catálogo de 20.3. El ajuste conserva el producto ya elegido y
  exige confirmarlo. Sentido y unidades se eligen juntos, el motivo puede conservarse. La copia comprueba
  sesión, revisión y estado editable. Ningún campo viene marcado y Guardar sigue siendo independiente.
- La demo integrada de Develop conserva PLU-47. Las previews de 20.3a usan muestras sintéticas separadas del
  adaptador del dispositivo. Esta revisión no acredita precisión, permisos efectivos, recursos de voz, rutas de
  audio, rendimiento, éxito con ruido o accesibilidad física. No hay prueba en el iPad de Fran ni cierre de subfase.

**Evidencia de desarrollo**

- Xcode MCP 27.3, SDK 27.3, target 27.0, Swift 6 estricto. Simulador iPad Air M4 11 pulgadas, iPadOS 27.2.
  Swift Testing RED inicial de 29 fallos y RED de coordinación con 4 fallos. Pasada focalizada verde con 112
  resultados. Suite completa Develop 3194/3194 sin omisiones, incluidos los 40 resultados de 20.3a.
  Xcode MCP, ActionArtifacts/default. En RunSomeTests, `46E2B77C-0A83-464A-B686-F7D66E955827.txt`,
  `0A8B3D9A-52D1-4DE2-B70C-F3E72B35E794.txt` y `4A87E343-FF2C-485E-9070-A8E32E620B8E.txt`. En RunAllTests,
  `FB9A278B-9345-454C-AA3E-9E2DB46FD02A.txt`. En BuildProject, `BuildProject-Log-20261217-180409.txt`
  y `BuildProject-Log-20261217-180707.txt`.
- Compilación para pruebas de ambos esquemas. GetBuildLog sin errores ni avisos. Los logs completos conservan
  los avisos previos del extractor de AppIntents. Validación ES/EN de 693 entradas y revisión de 20 archivos Swift.
  Diez frases por formulario para el ensayo de voz, separadas de las pruebas de contrato con dobles.
  Las 24 vistas se evalúan en el registro accesible. Los 13 enlaces históricos de gobernanza continúan pendientes.
- POST independiente con la misma huella en los 1203 archivos antes y después. Se reprodujeron en RED dos casos
  de extracción no fiable. Se rechazan cortes en la coma decimal de 15,50 €, importes alternativos introducidos
  en una categoría y un segundo movimiento oculto en el motivo. La revisión de ajuste explica en ES/EN que
  confirmar el producto y marcar el movimiento son obligatorios para copiar y que el motivo es opcional.
  Se revisaron 2.4.4 y 2.4.11 y se regeneraron las tres muestras de revisión de ajuste.
- Segunda pasada con 3196/3196 resultados, 42 del dictado, ambos esquemas compilados y las 694 entradas
  localizadas. RunSomeTests `484CCE6D-AFBC-49A3-A1DF-E69E76998E29.txt`, RunAllTests `AEC0AE7F-E71B-4657-A853-FBC038FE29E4.txt`,
  BuildProject `BuildProject-Log-20261217-181157.txt` y `BuildProject-Log-20261217-181349.txt`.
- Segunda revisión de accesibilidad favorable para desarrollo local. La revisión técnica detectó que un campo
  podía absorber parte de «8 o 12 €» o un importe con moneda adjunta como «8EUR». Tras reproducir el fallo
  y corregirlo, la revisión técnica final fue favorable. RunSomeTests `31BE81B1-B706-4291-9C31-4C7A1201E6A8.txt`
  con un fallo antes del cambio. RunAllTests `AAB1AEB7-C4AF-4E9B-A806-FA794EF35742.txt` con 3196/3196
  sin omisiones después. Compilaciones correctas con los mismos avisos de AppIntents en
  `BuildProject-Log-20261217-181652.txt` y `BuildProject-Log-20261217-181752.txt`.
- Huellas SHA-256 idénticas antes y después de cada revisión, con el procedimiento de 20.2.
  PRE de 1188 archivos `e28737a4cee3dc56c7af28a5046f949883b9f17f14c2eca5622d643365981028`.
  En las tres revisiones POST se comprobaron 1203 archivos.
  POST inicial `ca203450d446e0b8b63d5ff608b0604ea61680bc39ed64af01ced67911d6b91f`,
  POST focalizado `8518b801b094329835e21ca7a80df5d61524b865ad52358b36e4134b2cc80606`
  y POST técnico final `f5c18f8b87d4cfb02aca0de4674b370193143e1c0770a34c5e14b82e77ff6613`.

## 2026-12-17 · 20.3 en desarrollo local

Jesús pide continuar mientras Fran responde. [Propuesta revisada](20-3-inventory-proposal.md) y
[registro accesible](../accessibility/evidence/20-3-inventory.md). PRE independiente favorable con huella
idéntica de 1182 archivos antes y después. Se mantienen los cambios locales anteriores, los esquemas, el
almacén y los motores inactivos. Linear conserva PLU-112, PLU-49 y PLU-59 en curso, sin tarea 20.3 localizada.
Sin cambios del tracker, publicación, activación de servicios o apertura de 20.3a.

- La lista del mostrador y el catálogo integrado consultan las existencias por ID mientras la fila está montada.
  Cada fila distingue carga, saldo incluido cero o negativo y fallo recuperable. La ficha sigue disponible.
  «Ajustar stock» abre el formulario existente para esa identidad, aunque esté inactiva. Una entrada o un
  consumo manual conserva el motivo y el flujo de confirmación. El pago mantiene la salida automática.
- La búsqueda admite «250 brisa champu» para «Champú Brisa 250 ml». Solo usa palabras del nombre registrado.
  Los conceptos activos vinculados muestran su nombre y PVP antes de descuentos. La edición se mantiene en
  Servicios. Si el catálogo falla, se puede reintentar mientras se sigue trabajando con el producto físico.
- En pruebas, «Color» reúne también Mechas y Baño de brillo por asignaciones explícitas a ID. La interfaz
  aún carece de un origen de categorías. Fran debe concretar la lista, la agrupación y si quiere ampliarla,
  la necesidad de un campo de marca y las unidades. Se mantiene la cantidad entera de 09. Pendientes
  clasificación persistente y conexión a los selectores, medición con historial representativo, prueba en el
  dispositivo, rendimiento de las relecturas tras cambios y validación integral antes del uso real.

**Verificación local**

- Xcode MCP 27.3, SDK 27.3, mínimo 27.0, Swift 6 estricto. Simulador iPad Air M4 de 11 pulgadas, iPadOS 27.2.
  RED de Swift Testing con contratos provisionales, 9 fallos de 10. GREEN de 129/129 resultados focalizados.
  Tras reabrir el contenedor temporal en disco, 2 + 4 − 1 devuelve cinco unidades y tres movimientos incluso
  al repetir la recepción de cuatro. El ajuste contextual actualiza la lectura en la composición normal, en
  preview y en la demo. Se cubren estados independientes, reemplazo de observación y cierres tardíos.
- La [preview del listado](../../FranAlonso/Features/Products/Presentation/Screens/ProductListScreen.swift)
  usa datos ficticios. El PVP se muestra sin aplicar el descuento del ejemplo. La marca y el tamaño de envase
  en la prueba de búsqueda son parte del nombre. No se presupone que los datos de Fran tengan esa estructura.
- Ambos esquemas compilan para pruebas. GetBuildLog devuelve cero errores y avisos. Los logs completos
  conservan dos avisos del extractor de AppIntents por esquema. Suite Develop de 3153/3153 sin omisiones.
  Artefactos temporales de Xcode MCP en ActionArtifacts/default. En BuildProject,
  `BuildProject-Log-20261217-173527.txt` y `BuildProject-Log-20261217-173914.txt`. En RunSomeTests,
  `5B9AAF2B-C38A-4018-980A-E5453E841A6D.txt` y `CE15F7F2-483C-434B-A1E6-42C586B6EC94.txt`. En RunAllTests,
  `022356D6-517B-4B0B-8EE8-7A6F8BD0579E.txt`.
- Diez previews revisadas. Catálogos ES/EN 656 entradas sin errores. Diff sin defectos de espaciado. La revisión
  de estilo en 17 archivos Swift solo señala dos firmas preexistentes con closures, correctamente verticales.
  Gobernanza reproduce la misma salida que 20.2 con 13 enlaces históricos ausentes.
- Primera revisión POST de código y accesibilidad con huella idéntica de 1187 archivos. Se actualizó el estado
  de la hoja de ruta, el plan, la clasificación de 1.4.12 y la condición del anuncio de precios. En la nueva
  prueba fallaban las tres comprobaciones sin filas. Tras corregirlo, suite completa de 3154/3154 y ambos
  esquemas verdes con los mismos avisos de AppIntents. Artefactos de la segunda pasada, RunSomeTests
  `E5BB0E5B-B5E0-4F86-8EA0-7081C0D652DC.txt`, RunAllTests `1BEC1867-5A1B-48D5-A9DC-73026BC582E3.txt` y BuildProject
  `BuildProject-Log-20261217-174239.txt`, `BuildProject-Log-20261217-174341.txt`.
- Segunda revisión focalizada favorable de ambos especialistas, con los tres hallazgos menores resueltos.
  Las dos pasadas POST conservaron la huella de los 1187 archivos versionados y nuevos no ignorados.
  Huellas SHA-256 antes y después de cada revisión, con el mismo procedimiento de 20.2.
  PRE `781811f3839a148d55054c8e331916492d80fd72718a7e06f6a44379c8c45d6d`,
  POST inicial `ccf2dc0a6cd5d94f694ade4e901ff6869dac64fb3449adfa36a4625b351ff908`,
  POST focalizado `d2c5463136d0fb962a807d3af3db22785f87a3a662121c3bd385349be108c005`.
  La evidencia acredita desarrollo local. La entrega y el cierre de 20.3 siguen abiertos.

## 2026-12-17 · 20.2 en desarrollo local mientras continúa 20.1

Jesús pide avanzar con la entrada y la sesión mientras espera respuesta de Fran. [Propuesta](20-2-entry-session-proposal.md)
y [registro accesible](../accessibility/evidence/20-2-counter-entry.md). La consulta de Linear devuelve PLU-112
y PLU-25 In Progress, sin tarea 20.2 identificada. Sin modificaciones del tracker, aprobación de entrega,
activación de servicios, distribución ni apertura de la siguiente fila.

**Qué cambió en la app**

- La composición normal abre Inventario. Cobrar reutiliza Jornada, Histórico ofrece consulta de ventas y Servicios
  da acceso al catálogo. La selección queda limitada al perfil y se reinicia al cambiar la identidad protegida.
  Las cinco rutas de resolución de fichas de ventas y facturación quedan sin esa capacidad en el mostrador.
  Las demos de Develop mantienen el recorrido integrado. El esquema local ya tenía seleccionada la demo de
  Jornada. Conservar ese ajuste implica que al lanzarlo tal cual se verá la demo. Para ver el mostrador sin
  iniciar servicios, usar la preview «Authenticated counter» de AuthenticationRootScreen.
- La app conserva el mismo plan de lanzamiento en cada reintento local de apertura. Un fallo de composición
  presenta una explicación y permite reintentar sin exponer errores internos ni crear otro almacén. El delegado
  mantiene su configuración inicial independiente. La recuperación de una copia perdida sigue en 20.6.
- Al inspeccionar un almacén sin vínculo, una autorización obsoleta podía iniciar el alta pese al cambio de
  identidad. La raíz revalida la revisión, el titular, la prueba y la salida de sesión antes de solicitar el
  alta. Las comprobaciones documentales no pueden reclamar el almacén. No se intenta revertir una operación
  de Keychain ya iniciada. Pruebas con dobles, sin escritura en el llavero real.

**Evidencia de desarrollo**

- Xcode MCP 27.3 (27C47), SDK 27.3, mínimo 27.0, Swift 6, concurrencia completa, iPad Air M4 de 11 pulgadas
  simulado con iPadOS 27.2. Baseline 117/117. PRE inicial precisó arranque y cancelación. Revisión favorable
  tras ajustar la propuesta. Huella idéntica en cada pase de 1.176 archivos.
- RED de entrada 4 fallos de 29, selección incorrecta en ambos perfiles, consultas de clientes y reintento
  ausente (`92426939`). GREEN focal 153/153 (`B67B48FA`). Primera suite 3.134/3.135. La comprobación de
  aislamiento buscaba dos propiedades eliminadas del App. Ahora exige que ambas lecturas en la composición
  permanezcan bajo la condición de compilación de Develop, además de las declaraciones originales.
- POST técnico identificó un P1 de identidad tardía. PRE focal favorable. RED con inspector suspendido sin
  cancelación manual, 4 fallos de 51 (`7B2F1E9A`). Los casos con sesión vacía, B, B y después A, o sesión vacía
  y después A iniciaban alta. GREEN 156/156 (`D38D725F`), incluidas las cuatro secuencias y los controles A
  estable y repetida. POST focal favorable. Suite intermedia 3.142/3.142 (`4635C36B`).
- Prueba adicional de reapertura física del archivo temporal de SwiftData en simulador. Se liberó el primer
  contenedor, se reabrió el esquema actual y se rechazó el intento de vincular otra identidad sin perder la
  venta sintética. Cuatro pruebas de entrada correctas (`5B075869`). No acredita restauración en otro iPad.
- La primera revisión accesible detectó que el reintento de la preview carecía de un fallo previo y pidió
  precisar espaciado y anuncios. Se corrigieron la muestra y el registro, y se añadió la raíz autenticada
  de mostrador con productos y servicios en memoria sin fichas.

**Validación de esta iteración**

- Builds para pruebas Develop y Production correctas en el simulador indicado (logs 17:15:22 y 17:16:27).
  Sin diagnósticos estructurados Swift/Clang. Dos avisos de extracción de metadatos AppIntents en cada log.
  Esquema, plan Develop y destino original restaurados. Cerrado el workspace de servicio abierto para esta sesión.
- Primera ejecución final 3.142/3.143 (`924DF982`). El contenedor débil de
  [SaleClosureDurabilityTests](../../FranAlonsoTests/SaleClosureDurabilityTests.swift) seguía presente en la línea
  55. Al repetir junto con entrada, 4/6 con el mismo síntoma en las líneas 27 y 55, luego 6/6 sin cambios.
  Último RunAllTests `82274EC1-3DEE-4842-B763-49DC66BF81AE`, **3.143/3.143**, sin omisiones. Incluye las seis
  secuencias de identidad, cuatro pruebas de entrada y tres ejecuciones de durabilidad de cierre. Queda por
  diagnosticar la intermitencia de la liberación del contenedor. No se modificó esa prueba ni el cierre de venta.
- Revisiones independientes de código y estilo favorables en el alcance revisado. 26 archivos Swift revisados,
  ocho candidatos justificados por closures o tipos función. Los revisores inspeccionaron 23 capturas de Xcode.
  Corregidos los P3 de preview y trazabilidad. Sin bloqueo visual observado para avanzar. Huellas idénticas antes
  y después de las revisiones finales sobre 1.181 archivos. Validador EN/ES 648 entradas sin errores. Diff limpio
  de errores de formato. Gobernanza conserva los mismos 13 enlaces históricos ausentes.
- **Pendiente antes de cerrar.** Verificar sesión y navegación sobre instalación de prueba sin demo, acceso al
  alta en la barra y a Servicios en AX 5, teclado, ayudas, foco, anuncios y multitarea. No consta una entrega
  funcional con aplazamiento formal ni cierre integral. La prueba en el iPad de Fran, la restauración de copia,
  la consulta del PDF y la emisión real siguen pendientes en sus recorridos. El nombre local de Production
  sigue requiriendo revisión separada.

## 2026-12-17 · Revisión de estado y plan de entrega

El [plan de entrega](20-plan-entrega-fran.md) concreta las prioridades, refactorizaciones mínimas y pruebas de
salida de la [spec 20](../specs/20_stock_first_roadmap.md). [PLU-112](https://linear.app/plusprojects/issue/PLU-112)
continúa In Progress. Linear devuelve 108 issues del proyecto sin paginación pendiente, 77 Done, 10 In Progress
y 21 Backlog. Mezclan fases, subfases y validaciones diferidas. Las filas posteriores a 20.1 siguen planificadas.
El recuento no mide el porcentaje de V1. GitHub y HEAD local coinciden en `4552837`. El árbol local ya incluía
el nuevo orden de trabajo, cambios de proyecto, esquema Develop y catálogo InfoPlist sin integrar.

- **Revisión técnica y de accesibilidad.** Dos revisores independientes de solo lectura contrastaron la evidencia
  existente. Huella SHA-256 antes y después sobre 1.174 archivos versionados y no ignorados idéntica
  (`f9295c777f93841b5ccbd80662ad2209120c3b9a5b60c66a1d8b1e0186e748cc`). Revisión consultiva previa a esta nota,
  sin aprobación de código ni validación integral. Pendientes arranque sin pérdida, rutas V1, consulta y reenvío
  tras el cierre, almacenamiento y restauración, permisos y numeración. PLU-91 conserva recortes en AX 5.
  Comprobar la identidad de la build fuera de la demo en memoria.
- **Actualización de Jesús.** La captura que Fran le envió el 27 de noviembre mostraba iPadOS 27.2.1.
  Esa versión supera el mínimo 27.0 del target de la app. La posible actualización a 27.3 sigue sin confirmar.
  Jesús reenvió las preguntas el 17 de diciembre. Las demás respuestas siguen pendientes.
- **Siguiente decisión.** Confirmar la generación del iPad Air y revisar los tres casos, catálogo, unidades, dictado y recuperación.
  Identificar con la asesoría los requisitos y el corte de series antes de comprometer la fecha de uso real.
- **Validación documental.** Xcode MCP, Swift Testing, previews y pruebas de dispositivo N/A porque este repaso
  solo añade documentación. Los 3.129 resultados de [13.13](phase-13.md) son históricos. El validador de gobernanza
  ya señalaba 13 enlaces a evidencias locales ausentes en 08.3, 13.8 y 16. Sin intervención en servicios,
  datos del salón, publicación, cambios de estado ni apertura de 20.2.

## 2026-11-04 · Apertura de 20.1 — Recorrido de mostrador

El propietario abre 20.1 con «Vamos con la 20.1». [PLU-112](https://linear.app/plusprojects/issue/PLU-112)
en curso, vinculada al proyecto FranAlonso. La [ficha para Fran](20-1-counter-workflow.md) contiene los tres
casos enlazados y sus resultados esperados, los campos de cada dictado y los asuntos que requieren decisión.

- **Alcance:** acuerdo de producto y pruebas de salida para la [fila 20.1](../specs/20_stock_first_roadmap.md).
  Se elige un turno continuo en lugar de tres demos independientes: así un segundo descuento de stock se ve en el
  saldo final. El propietario ratifica catálogo con PVP sin línea libre/precio puntual y el PDF por correo a petición
  para ambas familias (13.11 y PLU-108 pasan al alcance de uso real). Indica iPad Air reciente; generación, iPadOS
  y disponibilidad del modelo no comprobados. El sistema actual de emisión y la continuidad de series siguen pendientes.
  Cambiar el guion es reversible; no se introduce un nuevo contrato de dominio ni se autoriza 20.2 o live.
- **Aclaración de mostrador:** para inventario basta el saldo por producto; se mantienen movimientos trazables sin
  añadir un historial visible o funciones de reposición. Para los servicios, el propietario describe grupos creados
  por Fran y propone recuperar sus nombres. La ficha separa tipo de operación y categoría comercial, documenta cuatro
  etiquetas observadas y plantea una prueba del buscador. Lista inicial y posible ampliación pendientes de Fran.
- **Autoridad:** [ADR 0035](../ADRs/0035-stock-and-manual-billing-first.md), [0036](../ADRs/0036-reviewed-dictation-for-manual-entry.md)
  y [0008](../ADRs/0008-atomic-billing-numbering.md). El [cálculo de venta](../../FranAlonso/Features/Sales/Domain/Policies/SaleCalculator.swift),
  la [preparación del documento](../../FranAlonso/Features/Billing/Domain/UseCases/PrepareBillingDocumentRequestUseCase.swift)
  y la [condición de cierre](../../FranAlonso/Features/Sales/Domain/Policies/SaleClosureAcceptancePolicy.swift)
  distinguen registrar un pago, obtener la reserva y disponer del PDF. Requisitos fiscales: preguntas y fuentes
  oficiales en la ficha; requieren respuesta de la asesoría, no una interpretación del ensayo.
- **Preflight:** árbol local en main, HEAD 4552837, un commit por delante de origin/main al consultar. La planificación
  anterior y los cambios previos en el proyecto, esquema Develop e InfoPlist se conservan. Configuración del target
  de app: iOS/iPadOS 27.0, SDKROOT iphoneos, Swift 6, strict concurrency complete y warnings como errores.
  Xcode MCP estable respondió al inventario de workspaces; FranAlonso no estaba abierto en esa conexión.
  La [última evidencia funcional de 13.13](phase-13.md) registra 3.129/3.129 y avisos conocidos de AppIntents;
  no se extrapola al árbol actual ni al iPad de Fran.
- **Validación 20.1:** revisar en papel saldos, importes, tipología de campos y fronteras del reintento; distinguir
  cada cuestión acordada, propuesta o dependiente de terceros. Build, TDD y previews N/A por documentación; no
  hay cambio de comportamiento ni pantalla. Pruebas de dispositivo, accesibilidad y servicios reales pertenecen a
  las filas ejecutables correspondientes. La revisión PRE identificó que ambas ventas requieren terminar todas sus
  líneas, incluidas las de producto, antes de cobrar. Corrección verificada: PRE documental PASS, sin hallazgos. Saldos y desglose de los dos
  totales verificados aritméticamente; el validador mantiene sus mismos 13 enlaces históricos indisponibles.
  Sin publicación de Git, datos reales, emisión o distribución.

## 2026-11-04 · Aclaración posterior: campos de catálogo y dictado en V1

Fran podrá rellenar los formularios a mano o dictar para que el modelo local proponga valores revisables. El
propietario confirmó «Solo PVP en la primera versión». [ADR 0036](../ADRs/0036-reviewed-dictation-for-manual-entry.md)
precisa el alcance de 0035 sin modificar su texto. 20.3a cubre catálogo, precio y movimientos; 20.4a cubre la venta
editable y, para factura, el destinatario. La asignación real por serie no se dicta. Ninguna de estas filas está
iniciada; el asistente general de Jornada y las recetas permanecen para después de V1.

El [producto físico](../../FranAlonso/Features/Products/Domain/Entities/Product.swift) tiene ID, nombre y estado;
el [concepto cobrable](../../FranAlonso/Features/Services/Domain/Entities/Service.swift) contiene PVP e impuesto.
La categoría de negocio no existe en esos contratos. El [borrador escrito](../../FranAlonso/Features/Assistant/Domain/ValueObjects/ServiceDraftProposal.swift)
y los [campos fiscales](../../FranAlonso/Features/Billing/Domain/ValueObjects/BillingFiscalRecipientInput.swift)
permiten acotar trabajo, pero no acreditan dictado en esos formularios ni capacidades del iPad de Fran.
Para 20.1 quedan la taxonomía, los ejemplos ficticios y qué medir por campo en el equipo de destino. Xcode/TDD N/A:
modificación de la planificación, sin cambios ejecutables. Revisión independiente de la aclaración: sin hallazgos.
El resumen y la cabecera del proyecto Linear se ajustaron a 20.3a/20.4a y se verificó que el historial y el estado
In Progress se conservaron. El índice mantiene las 12 filas originales y añade las dos filas de dictado.

## 2026-11-04 · Cambio de prioridad inicial acordado con el propietario

Tras hablar con Fran, el propietario solicitó reordenar el trabajo y precisó «Inventario y facturación manual en la
app». Se registra en [ADR 0035](../ADRs/0035-stock-and-manual-billing-first.md). El [índice](../specs/00_index.md)
mantiene los IDs históricos y la [spec 20](../specs/20_stock_first_roadmap.md) contiene las pruebas de salida.
No hay entrega, despliegue o implementación 20.x en este registro.

**Punto de partida comprobado en las fuentes del repositorio:**

- La [raíz de navegación](../../FranAlonso/App/Presentation/Shell/AppShellViewModel.swift) parte de Jornada. El
  [almacén](../../FranAlonso/App/Persistence/ModelContainerFactory.swift) y el
  [vínculo del titular](../ADRs/0021-local-store-principal-authorization.md) requieren demostrar restauración con
  identidad válida. Sus modos de fallo no se resuelven con una sesión ficticia ni borrando datos.
- El [borrador de venta](../../FranAlonso/Features/Sales/Presentation/ViewModels/SaleDraftViewModel.swift) puede iniciar
  sin cliente. La [preparación de la solicitud](../../FranAlonso/Features/Billing/Domain/UseCases/PrepareBillingDocumentRequestUseCase.swift)
  distingue ticket y factura; los datos manuales son del documento. La
  [composición de facturación](../../FranAlonso/App/Composition/BillingDocumentComposition.swift) no da hoy autoridad
  remota real a la versión normal. Falta acreditar una emisión con sus series, el canal de entrega y la recuperación.
- [09](phase-09.md), [10](phase-10.md), [11](phase-11.md), [12](phase-12.md) y [13](phase-13.md) registran la
  evidencia funcional y sus límites. Los documentos y series de muestra y el adelanto textual [16](phase-16.md)
  no se convierten en evidencias de fiscalidad, servicios o voz de producción.

**Seguimiento.** En [Linear](https://linear.app/plusprojects/project/franalonso-ced946bf6e7e) se contrastaron el proyecto
In Progress, los grupos abiertos 07–12 y sus deudas, 13.13/PLU-111 Done y 08.9/PLU-43, 16/PLU-9 y 19/PLU-10 en
Backlog. 13 conserva evidencia por subfase, sin inventar una issue padre. [Progress](../Progress.md) identifica el
subconjunto alcanzable que habrá que comprobar. Los pasos 20.x son filas de planificación, no tickets en ejecución.
El resumen y la cabecera del proyecto Linear se actualizaron con el orden 20.1–20.12 y se releyeron: el estado
sigue In Progress y se conserva íntegro el texto histórico. Al abrir 20.1 se vinculará el trabajo operativo con el
recorrido aceptado y las dependencias existentes.

**Validación y siguiente paso.** Xcode MCP, TDD y previews: N/A, solo cambia el plan documental; no se declara un
resultado de runtime. Los cambios previos de configuración y del catálogo InfoPlist del árbol de trabajo quedan fuera.
El revisor independiente señaló dos ambigüedades: el correo no es el único canal posible de V1 y la demo en
memoria no acredita 17.10–17.11. Se corrigieron el índice y las specs 13/20. La comparación de gobernanza con HEAD
identificó los mismos 13 enlaces históricos no disponibles (seis capturas 08.3, dos resultados 16 y cinco PDF 13.8);
sin enlaces rotos añadidos. 20.1 concretará los ejemplos ficticios y las decisiones con Fran y la asesoría. Nada de este registro inicia código,
cambia estados del tracker, distribuye la app ni autoriza operar sobre datos, series o servicios reales.
