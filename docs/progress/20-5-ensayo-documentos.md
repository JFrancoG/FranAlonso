# 20.5 · Ensayo de consulta, conservación y correo

## Qué puede enseñar Jesús ahora

En el entorno de demostración aislado de Develop y con datos sintéticos, abrir Jornada y recuperar
una operación pagada o registrar un pago de prueba. Usar una operación por familia. Elegir ticket o factura
como en el [ejemplo de mostrador](20-4-ensayo-mostrador.md).
Generar la muestra en el recorrido de demo y cerrar la venta. Desde Historial, abrir el detalle de esa
operación y pulsar **Consultar documento**. Comprobar familia, número, fecha y las páginas marcadas DEMO.
Cerrar el visor y volver a abrir. No debe ofrecer correo. La demo se reinicia al lanzarla de nuevo.

En la composición normal se conserva el [límite de 20.4](20-4-checkout-proposal.md). Guardar una solicitud
deja la venta pendiente de documento en Cobrar. No genera un número ni un PDF. No repetir el cobro.
El lector recupera un original ya vinculado a una venta del historial. No genera un sustituto si falta.
La ausencia de un PDF histórico necesita investigación antes de cualquier intervención.

## Ensayo controlado pendiente

Usar una instalación de ensayo autorizada, titular y buzón de prueba, sin documentos ni cuentas de clientes.
La ruta de correo solo se prueba con un PDF confirmado por el almacenamiento en un entorno fuera de la demo.
Las pruebas automatizadas sustituyen la autoridad remota, el almacenamiento externo y la presentación de Mail.
No habilitar servicios ni enviar mensajes como parte de esta guía local. Validar por separado cualquier envío
de prueba con autorización y un buzón controlado.

| Paso | Acción | Resultado verificable |
|---|---|---|
| 1 | Partir de una venta pagada sin ficha por familia y cortar la conectividad antes de reservar. | Queda pendiente sin número, PDF, nuevo pago ni nuevo descuento de stock. |
| 2 | Restaurar conexión, perder la respuesta de la transacción y reintentar la misma solicitud. | Una asignación por petición, series independientes y una única venta pagada. |
| 3 | Interrumpir tras guardar el PDF local y antes del recibo de subida. | Si la venta ya está cerrada, Historial permite consultar el original con subida pendiente. No ofrece correo. |
| 4 | Recuperar el recibo por el motor autorizado y volver a consultar. | El visor relee el estado local sin forzar otra subida. Confirmar que no cambian número ni bytes. |
| 5 | Cerrar y abrir de nuevo el almacén, consultar ticket y factura. | Número, fecha, páginas, conceptos e importes coinciden con el original, incluso cerca de la medianoche GMT. Sin correo solicitado no se pide dirección. |
| 6 | Probar venta anulada, otro titular, documento ausente y sesión terminada. | En la venta anulada se muestra solo el original con aviso, sin correo antes ni después de confirmar la subida. Un titular ajeno o una referencia incoherente no pueden abrir el PDF ni usar Mail. |
| 7 | Probar Mail sin configurar, dirección vacía, dos direcciones y una dirección de prueba. | Explicar cómo corregir sin alterar el original. Solo se abre Mail por acción expresa con un destinatario. |
| 8 | Con Mail configurado revisar dirección, asunto, cuerpo y adjunto. Cancelar, editar y repetir. | Un adjunto PDF idéntico. Sin nuevos números, clientes, cierres ni movimiento de stock. Descartar dirección vacía el campo. |
| 9 | Comprobar el resultado elegido en Mail y volver a Historial. | Distinguir cancelación, borrador en Mail, fallo y mensaje en cola. Solo el buzón de destino puede acreditar recepción. |
| 10 | Probar bloqueo, segundo plano, ventanas estrechas y tecnologías de asistencia. | No reaparecen datos en una sesión distinta. Revisar la lectura del PDF completo y el retorno de foco desde Mail. |

Registrar solo resultado, configuración y recuentos agregados. Comprobar el contenido en el dispositivo sin
copiar PDFs, direcciones ni identificadores al repositorio, Linear, capturas compartidas o logs.

## Antes de emitir para Fran

- Fran y Jesús confirman aplicación actual, dispositivos que emiten, continuidad o convivencia, series y
  procedimiento ante pérdida de conexión. Contrastar datos de emisor y plantillas por un canal privado.
- La asesoría revisa requisitos y conservación según [20.1](20-1-counter-workflow.md). Las
  [plantillas](../legal/README.md) son provisionales. Mostrar el original de una venta anulada no constituye
  una rectificación fiscal.
- El equipo debe comprobar la transacción real, permisos, aislamiento y recuperación de la subida pendiente
  **incluso tras cerrar la venta**. El contrato de almacenamiento actual solo ofrece subida. Falta precisar
  y probar cómo restaurar el PDF si se pierde el dispositivo. La consulta local no cubre esa situación.
- Completar [accesibilidad](../accessibility/evidence/20-5-documentos.md) y el ensayo de Mail configurado
  de [PLU-108](https://linear.app/plusprojects/issue/PLU-108). Sin autorización de distribución ni uso real.
