# 20.5 · Consulta y entrega manual del documento original

Jesús pide avanzar en local mientras contesta Fran. La decisión fiscal de 20.1 sigue pendiente.
Base main 4552837 con cambios locales anteriores conservados. 20.4a dejó 3256 pruebas verdes, los dos
esquemas compilados y los avisos previos del extractor de AppIntents. Xcode MCP 27.3 disponible en Develop,
simulador iPad Air M4 de 11 pulgadas 27.2, app 27.0, Swift 6 estricto. Linear consultado, PLU-112 en curso,
PLU-100 y PLU-111 entregadas, PLU-101, PLU-108 y PLU-110 en backlog. Sin tarea específica 20.5 localizada.

## Alcance local

- Historial de ventas, detalle de la operación. Abrir la consulta de su documento original bajo la sesión
  autorizada. Mantener el control en SaleDetailViewModel y componer en AppDependencies y BillingDocumentComposition.
  Invalidar al cambiar la operación o cerrarse la sesión. Sin navegación alternativa a la emisión ni a Clientes.
- En Billing/Domain, leer de SwiftData por el repositorio local existente con autorización revocable. Exigir
  una coincidencia única por documento del cierre, titular, pago y términos con SaleClosureAcceptancePolicy.
  Devolver solo lectura. Sin datos válidos, mostrar ausencia o error con reintento. No crear un PDF sustituto.
- En Billing/Presentation, pantalla con ViewModel propio, PDFKit en memoria, familia, número, fecha y estado
  de conservación diferenciados. Un cierre puede tener PDF local sin recibo de subida. Permitir consulta,
  bloquear correo hasta tener recibo final. Si la venta está anulada, solo consulta del original con aviso.
  Demo identificada y sin correo. Sin direcciones de cliente sugeridas ni archivos temporales.
- Solo tras petición de correo para una venta cerrada con documento final, pedir un destinatario y abrir
  composición manual nativa mediante PrepareBillingEmailDraftUseCase y AppleBillingEmailComposer de 13.11.
  Releer y cotejar exactamente documento, recibo y bytes antes de presentar. Presentador UIKit ligado a la
  vista, sin ventana global. Descartar dirección al salir. Distinguir cancelación, borrador, cola y fallo,
  sin afirmar entrega. Sin envío automático. Ningún correo real en la validación.
- Probar con Swift Testing y dobles la recuperación tras fallo de numeración, pérdida de respuesta, ambas
  familias, render y conservación, reapertura, documento incorrecto o ausente, revocación, correo opcional,
  reintento y efectos únicos. RED focalizado, regresión, suite Develop y build para pruebas en los dos esquemas.
  Previews deterministas, ES/EN, accesibilidad, estilo y revisiones independientes. Guion de ensayo controlado.

## Decisiones y límites

Regenerar desde la venta podría cambiar el documento. Abrir por el primer registro de la venta podría mostrar
la otra familia. Se usa el original vinculado al cierre. El correo se separa de la emisión para no impedir cerrar
sin email ni duplicar números al repetir. El riesgo de una respuesta tardía se limita a la sesión que la inició.
Cambio reversible retirando la ruta de Historial, sin migración. No se cambia el motor de facturación, no se
activa numeración, Firebase, Storage ni sincronización. No se inventan series, datos del emisor o requisitos
fiscales. Sin dependencias nuevas, publicación, cambios de estado ni apertura de 20.6. Pendientes iPad y Mail
configurado, conformidad fiscal y pruebas remotas autorizadas antes de usar documentos reales.

Fuentes del proyecto en [20](../specs/20_stock_first_roadmap.md), [13](../specs/13_billing_pdf_email_counters.md),
11.9, ADR 0008, 0011, 0021, 0022, 0029, 0030 y 0035. Contratos reales en SaleClosureAcceptancePolicy,
BillingDocumentDelivery, DefaultBillingDocumentLocalRepository, BillingDocumentComposition y los adaptadores
de correo. Apple consultado mediante Cupertino y Xcode para
[PDFView](https://developer.apple.com/documentation/pdfkit/pdfview),
[UIViewControllerRepresentable](https://developer.apple.com/documentation/swiftui/uiviewcontrollerrepresentable)
y [MFMailComposeViewController](https://developer.apple.com/documentation/messageui/mfmailcomposeviewcontroller).
