# 20.7 · Reconstruir una entrada en el inventario recuperado

Base 3671a8a, 3444 pruebas Develop. PLU-112 y PLU-25 en curso. El 25 de diciembre
Fran plantea reconstruir los movimientos del día. Ensayar una recepción de mercancía
y el consumo por envase en el inventario de práctica ya verificado. Solo datos
inventados de Debug-Develop y carpetas elegidas explícitamente en la sesión.

- Recovery/Domain y Data. Extender CounterInventoryPractice y CounterBackupService
  para registrar una entrada positiva de varias unidades, incluso con saldo cero.
  Conservar la salida de una unidad por envase. No introducir totales absolutos.
  Exigir nombre inequívoco, saldo actual coincidente, suma sin desbordamiento,
  permiso y destino aislado al aceptar. Reutilizar StockAdjustmentQuantity,
  PrepareStockAdjustmentUseCase y StockLocalDataSource.append. Un único movimiento.
- Recovery/Presentation. CounterInventoryPracticeViewModel y CounterBackupScreen.
  Campo de unidades con rótulo persistente, revisión separada de producto, cantidad
  y saldos, corrección, cancelación y confirmación explícita. Evitar doble envío.
  No perder el borrador por las comprobaciones periódicas. Mantener el ciclo existente
  de copia y comprobante opcional, reintento y rescate sin repetir la entrada.
  Avisos, foco y acciones nativas con texto escalable ES/EN. Previews deterministas.
- Swift Testing RED y GREEN en CounterAutomaticBackupTests. Probar aislamiento,
  errores, duplicados, autorización, límites y reapertura de la versión nueva
  con comprobante automático en otro almacén vacío. Xcode MCP para diagnóstico,
  compilación de ambos esquemas, selección, regresión y Large, XXX Large y AX 5.
  Ensayar con procesos separados y carpetas temporales del Mac. Revisiones
  independientes para demo parcial y matriz de copias con deuda en PLU-25.
- Se descarta reemplazar el almacén, repetir ventas, suponer que la copia es
  la última o aplicar un recuento en bloque. Riesgo de duplicar movimientos.
  Sin persistir permisos, cambiar esquema, añadir dependencias, activar servicios,
  usar datos reales o modificar el flujo de facturación. Sin entrega ni cierre.

Constitución, specs 09, 17, 18 y 20, ADR 0011, 0022, 0029, 0030 y 0035.
Mismos contratos y fuentes del [inventario recuperado](20-7-inventario-recuperado-propuesta.md)
y del [rescate](20-7-rescate-propuesta.md). Reutilizar controles nativos y el
parser de stock existentes. No requiere APIs de plataforma nuevas.
