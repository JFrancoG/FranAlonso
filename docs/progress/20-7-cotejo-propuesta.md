# 20.7 · Cotejar pagos y documentos de una copia verificada

24 de diciembre de 2026. Ampliación local sobre 280b1cd de la PR 63. PLU-112
y PLU-25 en curso. Base 3371/3371. iOS 27, Swift 6 estricto, Xcode MCP. Solo
mostrador de Debug-Develop autorizado y datos sintéticos. Mantener intactos los
tres cambios de proyecto, esquema e InfoPlist locales.

- Problema. Tras cobrar y antes de preparar la solicitud, no hay entrega que contar.
  El informe puede indicar cero documentos pendientes y ocultar ese paso. Un PDF
  guardado también puede carecer de confirmación de subida.
- Recovery/Domain y Data. Resumir por separado ventas y solicitudes del punto.
  Conservar el recuento de pagos registrados (incluye anulaciones) y PDF locales.
  Distinguir las ventas pagadas en estado awaitingDocument con y sin solicitud por
  identificador de venta. Repartir solo las entregas no finales entre numeración,
  preparación de PDF y falta de acuse según su fase guardada. Son ejes distintos,
  nunca sumar ventas y solicitudes. No calcular ingresos ni inferir el estado remoto.
- En la automática, añadir al comprobante únicamente esos recuentos en memoria
  después de reconstruir la pareja y cotejar el origen. Conservarlos con su fecha
  y referencia entre verificaciones, durante espera o pausa. Reemplazarlos solo
  con otro éxito y descartarlos al detener o revocar. Sin guardar nombres, números,
  importes, PDF, llaves ni contenido de la copia en el comprobante.
- Recovery/Presentation. Mostrar el mismo desglose en origen y tras la consulta
  aislada por las dos vías, también en el punto local. Rótulos y valores juntos,
  encabezados, ES/EN, AX 5, sin desplazar innecesariamente acciones, sin robar
  el foco en ciclos normales. Advertir de no repetir pagos ni emisión. No ofrecer
  reanudación, reenvío ni cierre automáticos. Evitar leer del mostrador receptor,
  conservar un informe completo o dar por vigente una versión por sus cifras.
- Sin cambios de formato, persistencia, permisos, motores, reglas de facturación,
  custodia, proveedor ni activación. Swift Testing RED/GREEN con cortes de pago,
  solicitud, número, PDF, fallo y acuse, pausa y relectura. Ensayar entre dos
  simuladores con carpetas privadas del Mac si es viable. Xcode MCP para diagnóstico,
  compilación de pruebas de ambos esquemas, regresión Develop, previews Large,
  XXX Large y AX 5. PRE y POST independientes. PLU-25 antes del candidato real.

Constitución, specs 05, 06, 11 a 13, 17, 18 y 20. ADR 0002, 0011, 0018, 0021,
0022, 0025, 0029, 0030 y 0035. [Ensayo](20-6-ensayo-recuperacion.md).
Contratos de SaleStatus, BillingDocumentDelivery y CounterBackupSnapshot.
Apple en Cupertino, [agrupar una fila](https://developer.apple.com/documentation/swiftui/accessibilitychildbehavior/combine).
