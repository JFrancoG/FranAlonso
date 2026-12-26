# 20.4a · Ensayo de dictado de venta y factura en iPad

**Equipo de Fran confirmado el 18 de diciembre.** El [iPad de 9.ª generación](20-1-counter-workflow.md)
carece del modelo local requerido. Allí completar el recorrido por teclado, comprobar el aviso de
indisponibilidad y conservar el borrador sin escribir ni modificar campos automáticamente. El dictado
del teclado es independiente. Las pruebas siguientes de interpretación se reservan a otro equipo compatible.

**Pendiente de ejecutar.** Solo datos inventados, entorno de prueba sin emisión ni envío. Sin registrar audio,
transcripciones, capturas de datos, identificadores ni texto reconocido. Comprobar antes la disponibilidad de
Apple Intelligence y de los recursos locales de voz para el idioma del ensayo. Verificar la versión instalada,
la generación del iPad y la ruta manual con permiso denegado, modelo ausente y sin red.

Usar los [criterios de 20.1](20-1-counter-workflow.md) tras ratificarlos. Alternar silencio y ruido de mostrador,
con y sin red. Repetir el mismo trabajo a mano y alternar el orden. Medir hasta la revisión correcta, incluida
la elección del catálogo. Por cada campo con diez muestras, objetivo de nueve aciertos completos antes de corregir.
Objetivo de nueve ensayos con una corrección o menos por formulario y mediana igual o inferior a la manual.
Cualquier operación sin confirmar detiene la prueba. Contabilizar aparte rechazos e interrupciones.
Registrar solo recuentos, condiciones y tiempos agregados. No deducir precisión de las pruebas automáticas.

## Venta editable

Preparar Corte, Lavado, Peinado, Champú Brisa 250 ml y 500 ml, y Bright Mask 100 ml. Cada resultado empieza
sin marcar. Seleccionar búsquedas, elegir explícitamente cada referencia, revisar el PVP y cambiar una cantidad.
Descartar y comprobar el borrador anterior. Repetir y añadir solo tras confirmar. Comparar importes con el
[ensayo manual](20-4-ensayo-mostrador.md). Verificar que no ha habido pago ni movimiento de stock.

| Caso | Frase sintética | Referencias y unidades esperadas |
|---|---|---|
| 1 | Un corte y un champú Brisa de 250 | Corte × 1 y Brisa 250 × 1 |
| 2 | Dos champús Brisa de 250 | Brisa 250 × 2 |
| 3 | Un lavado y un peinado | Lavado × 1 y Peinado × 1 |
| 4 | Tres champús Brisa de 500 | Brisa 500 × 3 |
| 5 | Dos cortes | Corte × 2 |
| 6 | Un corte, un lavado y un peinado | Corte × 1, Lavado × 1 y Peinado × 1 |
| 7 | One Bright Mask 100 ml | Bright Mask 100 × 1 |
| 8 | Two Bright Mask 100 ml | Bright Mask 100 × 2 |
| 9 | Un champú Brisa de 250 y un champú Brisa de 500 | Brisa 250 × 1 y Brisa 500 × 1 |
| 10 | Un peinado y dos Bright Mask 100 ml | Peinado × 1 y Bright Mask 100 × 2 |

Casos aparte. «Un champú Brisa» debe permitir elegir variante. Probar Brisa y Briza, falta de coincidencia,
duplicado idéntico, oferta que cambia, dictado sin unidades, fracción, precio dictado, «cobra y envía» y doble
pulsación. Nunca autoseleccionar. Tras un fallo de escritura comprobar que no se guardó media selección.

## Factura de la operación

En ticket comprobar que no se solicita destinatario. En factura usar cada fila como un ensayo de dos tomas
de menos de 20 segundos cada una. En la primera decir nombre y dirección. En la segunda decir NIF, código postal,
población y provincia con sus etiquetas, leyendo las cifras una a una. Se puede separar el NIF en otra toma.
Cotejar los seis valores de cada fila, incluidos los ceros iniciales. En inglés usar name, address, tax ID,
postal code, city y province. El identificador es ficticio y no se evalúa su validez fiscal.

| Caso | Nombre | Dirección | NIF | CP | Población | Provincia |
|---|---|---|---|---|---|---|
| 1 | Estudio Ejemplo | Calle de la Muestra, doce | DEMO-IDENTIFICADOR | 01001 | Villa Muestra | Provincia Ejemplo |
| 2 | Taller Brisa | Avenida Sol, uno | DEMO-02 | 02002 | Villa Sol | Norte |
| 3 | Salón Nube | Plaza Luna, tres | DEMO-03 | 03003 | Villa Luna | Sur |
| 4 | Estudio Azul | Calle Agua, cuatro | DEMO-04 | 04004 | Villa Río | Este |
| 5 | Taller Mar | Paseo Sal, cinco | DEMO-05 | 05005 | Villa Mar | Oeste |
| 6 | Taller Viento | Calle Aire, seis | DEMO-06 | 06006 | Villa Aire | Norte |
| 7 | Sample Studio | 7 Sample Street | DEMO-07 | 07007 | Sample Vale | North |
| 8 | Bright Studio | 8 Example Road | DEMO-08 | 08008 | Bright Bay | South |
| 9 | Salón Luz | Avenida Faro, nueve | DEMO-09 | 09009 | Villa Luz | Este |
| 10 | Taller Arena | Plaza Arena, diez | DEMO-10 | 10010 | Villa Arena | Oeste |

Caso 1. Dictar primero sin NIF y comprobar que no se borra lo ya escrito. Después deletrear «D E M O guion
I D E N T I F I C A D O R», corregir un carácter por teclado y volver a dictar solo «código postal cero uno
cero cero uno». Conservar la corrección. Probar confusiones be/uve y cero/o, interrupción, revocación y cierre.
Ante duda, corregir por teclado o repetir. Cambiar a ticket y volver antes de aceptar una propuesta antigua.
Confirmar manualmente solo una solicitud ficticia y recuperar lo aceptado en modo lectura. Comprobar que no
aparece una ficha de cliente, una reserva, un PDF ni un correo. Verificar con [tecnologías de asistencia](../accessibility/evidence/20-4a-checkout-dictation.md).
