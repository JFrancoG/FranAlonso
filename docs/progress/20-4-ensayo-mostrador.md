# 20.4 · Ensayo de cobro sin ficha

Usar un almacén de ensayo aislado con la entrada de mostrador, sin clientes ni datos reales. La Jornada de
demostración de Develop es otro recorrido. No usar terminal de pago ni cobrar dinero. Aquí se comprueba la
solicitud local. La numeración y el PDF reales siguen pendientes de 20.5.

## Preparación

Crear el producto ficticio Champú Brisa 250 ml y dejar cinco envases en Inventario. En Servicios, preparar
Corte a 24,20 € como servicio profesional y Champú Brisa 250 ml a 15,50 € como producto vinculado a ese
envase. Para este ejemplo usar 21 % y sin descuentos. Los importes y tipos son datos de prueba.

## Variante opcional con descuentos

En un ensayo separado, repetir la primera venta siguiendo la [práctica de descuentos](20-7-guia-fran.md#prueba-los-descuentos-antes-de-cobrar).
Para revisar el pago rebajado, conservar ambos porcentajes al iniciar la venta. Comprobar corte a 19,36 €
y champú a 11,16 €. El descuento total es 9,18 € y quedan 30,52 € con IVA. Cancelar la revisión,
comprobar cinco envases y revisar otra vez. Tras registrar el pago ficticio deben quedar cuatro.
Volver a preparar el almacén de ensayo para la secuencia siguiente. Los totales de ambas prácticas son independientes.

## Dos ventas

1. En **Cobrar**, pulsar **Nueva venta** y **Crear borrador**. Añadir Corte y un champú desde el catálogo.
   Comprobar cantidades y precios antes de iniciar la venta. Iniciar y terminar cada línea.
2. Elegir efectivo y revisar el pago. Deben aparecer 39,70 € y un solo artículo que afecta al inventario.
   Cancelar la revisión. Comprobar que la venta sigue por cobrar y que quedan cinco envases.
3. Volver a revisar y confirmar una vez. Debe quedar como pagada. Elegir ticket y guardar la solicitud sin
   escribir nombre ni correo. Cerrar y volver a abrir la venta desde las pagadas pendientes de documento.
   Debe aparecer la misma solicitud y el saldo debe ser cuatro.
4. Crear otra venta con dos champús en una línea. Tras iniciar y terminar la línea, elegir tarjeta.
   Revisar 31,00 € y el aviso del terminal. Simular que el cobro externo ya se ha hecho y confirmar el registro.
5. Elegir factura. Omitir un campo obligatorio e intentar guardar. Corregirlo y cambiar el código postal
   ficticio a 01234. Revisar los datos completos antes de **Guardar solicitud**. Al volver a entrar, comprobar
   que se conserva el cero inicial. El destinatario pertenece solo a esa venta.

## Comprobaciones al volver

Quedan dos envases, dos ventas pagadas por 70,70 € en total y dos solicitudes pendientes de emisión. No debe
aparecer ningún número ni PDF. Si una venta figura como pagada, abrir su documento sin repetir el cobro ni
registrar una salida manual. Si una operación da error, comprobar primero el estado y el saldo antes de repetirla.

En un ensayo aparte, probar solo Corte y comprobar que el saldo se mantiene. Con saldo cero, pedir un champú,
cancelar el aviso, cambiar efectivo por tarjeta y confirmar una vez. El saldo previsto es −1. Revisar también con
VoiceOver, teclado externo y ventana estrecha. Registrar el resultado físico aparte de las pruebas automáticas.
