# 20.4 · Revisar descuentos al cobrar sin ficha

26 de diciembre de 2026. Base 452c1b2. Jesús pide avanzar en descuentos por línea y total
y accesibilidad. [Fran](20-1-counter-workflow.md) confirma porcentajes en ambos ámbitos.
Quedan por decidir acumulación y promociones. Se conserva el orden provisional del ADR 0032.
Desarrollar en la rama actual sin incluir los tres ajustes locales de configuración.
PLU-112 y PLU-25 en curso, PLU-81 en backlog. Última regresión Develop 3478/3478 y dos avisos
AppIntents por registro. Xcode MCP, Swift 6 estricto, mínimo 27, SDK 27.3 e iPad mini A20 Pro 27.2 simulado.

- En Sales/Presentation y App, incorporar una revisión explícita antes de aplicar, sustituir o quitar
  un descuento en el editor compartido. Comparar el total anterior y el propuesto. Mostrar el porcentaje
  o la retirada, la línea afectada cuando proceda y el desglose de descuentos de toda la venta.
  Explicar el orden de cálculo y distinguir cero de ausencia. Alternativa descartada, aplicar al teclear
  o al salir, por el riesgo de guardar una intención incompleta.
- Obtener la proyección sin escritura desde el borrador aceptado, con SaleDraftEditingPolicy y
  SaleCalculator. Conservar precisión y redondeos por línea. Sin cálculo monetario en View.
  Cancelar la revisión conserva el texto, cerrar no acepta. Vincular el editor al destino y a la venta
  de apertura. Rechazar cambios del borrador y errores de cálculo sin inventar importes. Confirmación
  única por la operación existente, con reintento de la misma intención tras fallo.
- En la confirmación de pago del mostrador, mostrar el desglose de rebajas y el importe final de
  los conceptos cuando existan descuentos, desde la misma venta y cálculo congelados. Mantener el
  flujo sin descuentos, stock y método. No cambiar el pago ni modificar las ventas anteriores.
- Acciones nativas, foco y avisos de error y revisión, teclado, objetivos de 44 pt, etiquetas y
  valores ES/EN. Previews deterministas del editor y pago, Large, XXX Large y AX 5. Registrar límites
  en las matrices de 11.7 y 20.7 y ampliar la guía de práctica con datos ficticios.
- Swift Testing RED/GREEN. Verificar importes literales, coexistencia, retirada, cero, decimales,
  cancelación sin escritura, editor obsoleto, reintento, reapertura y conservación al revisar pago.
  Xcode MCP, suites dirigidas y completa Develop, builds de pruebas de ambos esquemas, diagnósticos,
  revisión independiente técnica y accesible antes de entrega funcional parcial.
- Sin importe fijo, nueva política comercial, cambios de formato, esquema, sincronización, emisión,
  servicios live, Git remoto ni cierre de fase. Para revertir, retirar la revisión conservando el motor.

[Specs 11](../specs/11_sales_engine.md) y [20](../specs/20_stock_first_roadmap.md).
ADR 0001–0006, 0011, 0016, 0022, 0026, 0029, 0031, 0032 y 0035. Apple vía Xcode MCP,
[foco](https://developer.apple.com/documentation/swiftui/view/accessibilityfocused(_:equals:)) y
[tareas](https://developer.apple.com/documentation/swiftui/view/task(id:name:priority:file:line:_:)).
