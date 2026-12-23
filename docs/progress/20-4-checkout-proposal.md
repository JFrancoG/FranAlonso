# 20.4 · Cobrar sin ficha de cliente

Jesús pide avanzar en local mientras contesta Fran. El mostrador de 20.2 ya abre WorkdayScreen y las
factorías omiten la consulta de fichas. WorkdaySalesPolicy agrupa cobros y documentos en awaitingClosure.
SaleDraftViewModel.preparePayment acepta de inmediato si hay stock. El formulario real permite intentar
generar con la autoridad ausente. Conservar la demo independiente de Jornada.

## Alcance

1. AppDependencies y sus factorías de Sales distinguen explícitamente mostrador y Jornada. En Sales/Presentation
   reutilizar WorkdayScreen, WorkdayViewModel y el destino actual. Mostrar en Cobrar una acción visible para
   crear una venta y separar borradores, en curso, por cobrar y pagadas pendientes de documento. Identificar
   por conceptos, cantidades, hora e importe, sin depender de un nombre de cliente. Conservar vacíos, carga,
   errores, foco y cancelación. Calcular con SaleCalculator, nunca inventar un cero.
2. En la venta del mostrador mantener el selector de catálogo con PVP congelado, descuentos actuales,
   cantidades y transiciones por línea. Aclarar la entrada de productos y servicios. Ampliar la confirmación
   de SaleDraftViewModel, SaleStockConfirmation y su vista para revisar cada pago, también sin advertencias,
   con método, líneas, PVP, cantidades, vínculo de stock, total y aviso de que la tarjeta se registra tras
   cobrar externamente. Mantener stock desconocido o negativo visible y no bloqueante. Continuar o cancelar
   explícitamente con identidad, conservar el mismo comando confirmado para reintento. Pago y movimientos
   siguen en una sola aceptación del repositorio. La venta pagada queda pendiente de documento.
3. En App y Billing/Presentation conservar 13.5 y la preparación local ya implementada. Informar antes de
   confirmar que la solicitud guardada queda pendiente y el destinatario es solo para la operación. Evitar
   ofrecer generación o ejecutar esa intención desde el formulario cuando la composición carece de autoridad.
   Conservar recuperación y lectura de estados anteriores. Ticket sin datos, factura editable antes de preparar.
4. Previews sintéticas en App y vistas, recursos ES/EN, inventario de localización, Swift Testing en
   FranAlonsoTests, registro de accesibilidad y avance en docs. Solo cambios locales de 20.4.

## Alternativas, riesgos y límites

Un segundo motor o Store duplicaría cálculos, stock e idempotencia. Dejar Jornada tal cual mezcla pendientes y
omite revisión cuando hay saldo. Se conserva el coste de confirmar y del avance manual por línea de 20.1.
Vigilar respuestas antiguas, doble toque, cancelación, cambio de método, fallo de lectura y pago repetido.
No se cambian esquema, snapshots, sincronización, política de descuentos, cuentas, agenda, clientes, series,
plantillas, PDF, correo, dependencias, distribución ni servicios live. No se cobra por banco. Se difieren las
categorías, 20.4a y siguientes. Reversible retirando la especialización de presentación sin migración.

## Validación

- TDD focalizado antes del cambio. Recorrer con SwiftData vacío de clientes, servicio solo, artículo y mixto,
  efectivo y tarjeta, revisión y cancelación, avisos y reintentos, ticket y corrección de factura sin crear fichas.
  Conciliar 39,70 y 31,00 euros, de cinco a cuatro y a dos unidades según [20.1](20-1-counter-workflow.md).
  Comprobar visibilidad, estado de sesión e imposibilidad de generar en la composición sin autoridad.
- Baseline de 20.3a de 3196 resultados y builds para pruebas con los avisos previos del extractor de AppIntents.
  Xcode MCP 27.3, iPad Air M4 27.2, target de app 27.0, Swift 6 estricto. Validar Develop, Production, suite,
  localización, gobernanza, estilo, previews Large, XXX Large y AX 5. Revisiones independientes. Sin prueba
  física ni acreditación de emisión real. Linear PLU-112 en curso, PLU-82/93/100 Done. Sin tarea 20.4 localizada.

## Fuentes

[Hoja de ruta](../specs/20_stock_first_roadmap.md), [ventas](../specs/11_sales_engine.md),
[stock](../specs/12_stock_sale_integration.md), [documentos](../specs/13_billing_pdf_email_counters.md),
ADR 0008, 0011, 0016, 0022, 0029, 0031–0036. Las fuentes primarias del comportamiento son las factorías de App,
SaleDraftStore, SaleCalculator, WorkdaySalesPolicy, BillingViewModel y los tests de pago atómico y documentos.
Se reutilizan las APIs de [presentación por identidad](https://developer.apple.com/documentation/swiftui/view/sheet(item:ondismiss:content:))
y [accesibilidad SwiftUI](https://developer.apple.com/documentation/swiftui/view-accessibility) del proyecto.
