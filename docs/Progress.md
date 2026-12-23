# Project Progress

Última actualización: 2026-12-23

**[20.7 · Calidad del mostrador](progress/20-7-calidad-candidato.md) en la [PR 63 en borrador](https://github.com/JFrancoG/FranAlonso/pull/63). Avance parcial.**
[Aviso de apertura y reintento](accessibility/evidence/20-2-counter-entry.md) y [Búsqueda accesible](accessibility/evidence/20-3-categorias.md) en Inventario,
Servicios y Caja con rótulos persistentes. En Caja se toca el campo directamente. [Práctica para Fran](progress/20-7-guia-fran.md).
[20.3 · Categorías](progress/phase-20.md) con esquema 6, alta y asignación por ámbito.
[Cantidad y selección](accessibility/evidence/20-7-cantidad.md) con botones de 68 × 58 pt en el iPad
simulado y títulos completos en las muestras AX 5. Se unificaron 28 comprobaciones de liberación de
SwiftData. Probada la cancelación antes y durante la espera.
[Formularios](accessibility/evidence/20-7-formularios.md) con títulos distintos, opciones en filas
y avisos de consumo, vínculo y destinatario. El día 23 pasaron 3346/3346 pruebas Develop y 904 textos.
Ambos esquemas compilan para pruebas con dos avisos de AppIntents por registro.
[Revisiones favorables al avance parcial](progress/phase-20.md).
Pendientes Release, pruebas físicas, accesibilidad integral, demás respuestas de Fran, emisión y recuperación reales.

[20.6 · Recuperación](progress/20-6-ensayo-recuperacion.md) sigue parcial.
El Air simulado escribió la copia en el Mac. El mini la abrió con llave y carpeta. Coinciden 2 grupos, 2 envases,
2 pagos por 70,70 €, ticket y factura. En [Inventario de demo](accessibility/evidence/20-7-copias.md)
hay copias manuales. Las automáticas en primer plano muestran el estado de subida si está disponible.
Solo consulta. Pendientes custodia con Fran, titular verificado y recuperación operativa en otro iPad.
[Evidencia](progress/phase-20.md) · [Plan](progress/20-plan-entrega-fran.md).

[20.4](progress/20-4-ensayo-mostrador.md) conserva el pago y la solicitud local sin emitir.
[20.5](progress/20-5-ensayo-documentos.md) consulta el PDF del cierre. Solo ofrece correo a petición
en ventas cerradas con subida confirmada fuera de la demo. Numeración y almacenamiento remotos inactivos.
Pendientes los ensayos de dictado de [catálogo](progress/20-3a-ensayo-ipad.md) y [venta y factura](progress/20-4a-ensayo-ipad.md).

**Objetivo actual:** primera entrega en el iPad de Fran con inventario y facturación sin ficha de cliente.
V1 con categorías, PVP y teclado. Dictado asistido opcional en equipos compatibles.
[Alcance del dictado](ADRs/0036-reviewed-dictation-for-manual-entry.md).
La agenda del iPad sigue guardando las recetas. La aplicación integrada y la siguiente demo se preparan después de
la entrega y de comprobar con Fran cómo le funciona en el salón. [Decisión](ADRs/0035-stock-and-manual-billing-first.md)
· [Orden de todas las fases](specs/00_index.md) · [Criterios de entrega](specs/20_stock_first_roadmap.md).

**En curso: 20.1 · [PLU-112](https://linear.app/plusprojects/issue/PLU-112)**. La [ficha de mostrador](progress/20-1-counter-workflow.md)
propone recepción y consumo, ticket mixto y factura con reintento; contiene cifras conciliadas, dictados de muestra y
criterios propuestos. Acordados catálogo a su PVP sin línea libre y PDF por correo a petición para ambos documentos.
Fran confirma el 17 de diciembre que registra una salida al terminar cada envase compartido y quiere
crear categorías. Confirma que ninguna será fija. Faltan lista histórica y pertenencia múltiple.
Buscar una categoría debe reunir sus servicios. Solo se muestra el saldo actual.
iPad de 9.ª generación, iPadOS 27.2.1 en noviembre. Ensayar por teclado sin Apple Intelligence.
[Registro](progress/phase-20.md).

## Qué se puede reutilizar y qué falta para V1

| Área | Evidencia disponible | Pendiente antes del uso real |
|---|---|---|
| Base y sesión | [00–06](progress/phases-00-06.md) entregadas. [07](progress/phase-07.md) con PLU-25 abierta. [20.2](progress/phase-20.md) añade navegación acotada y reintento. | Verificar instalación y reapertura en iPad, ayudas y cambio de titular. Restauración tras pérdida en otro dispositivo. |
| Productos y stock | [09.1–09.7](progress/phase-09.md) entregadas; [PLU-49](https://linear.app/plusprojects/issue/PLU-49) In Progress. 20.3 muestra el saldo y abre el ajuste con motivo. | Probar categorías, marcas, saldos y ajustes en iPad. Sin historial visible ni reposición en V1. Cierre integral 09.4/09.6: PLU-54/57. |
| Catálogo comercial | [10.1–10.7](progress/phase-10.md) entregadas funcionalmente; PLU-59 In Progress. | Validar búsqueda por nombre de categoría, PVP y vínculos de artículos vendidos; no hay coste de compra en V1; PLU-65/67 según superficies ofrecidas. |
| Venta → stock | [11.1–11.9](progress/phase-11.md) y [12.1–12.8](progress/phase-12.md) entregadas funcionalmente; PLU-71/85 abiertas. La venta admite cliente ausente. | Pago y movimiento único ante repetición, histórico, compensaciones y política de descuentos que se ofrezcan. Deuda PLU-77/79/81/84/89/91. |
| Ticket/factura | [13.1–13.13](progress/phase-13.md) entregadas funcionalmente; [PLU-111](https://linear.app/plusprojects/issue/PLU-111) Done / [PR 62](https://github.com/JFrancoG/FranAlonso/pull/62). 3.129 resultados en aquella entrega; no es evidencia del candidato de V1. | Conectar y verificar numeración real, permisos y recuperación; emisor, plantillas, series y obligaciones aplicables; restaurar el original y verificar Mail a petición en iPad (PLU-108). PLU-91/101/110 según el recorrido. Fase 13 abierta. |
| Dictado de formularios | [PLU-47](progress/phase-16.md) cubre el asistente escrito de demo. 20.3a y 20.4a añaden dictado local revisable a cinco formularios. | Comprobar vía manual en su iPad y voz en otro compatible. |
| Integración y distribución | Specs [17](specs/17_sync_integration_hardening.md) y [18](specs/18_qa_release.md) dividen la verificación por entrega. | Restauración probada, accesibilidad integral de todo lo alcanzable, QA en iPad y build distribuida. No consta V1 instalada, emisión fiscal validada ni activación de motores. |

Cada deuda no aplicable a V1 requiere evidencia de exclusión, responsable y momento de recuperación antes de exponer
esa ruta. La deuda de un componente compartido sí cuenta si afecta a V1. El avance de una issue funcional no sustituye
una prueba de extremo a extremo en el entorno previsto.

## Trabajo reservado para después de V1

- [Clientes y consentimiento](progress/phase-08.md): fase PLU-34 In Progress. 08.5–08.8 y 08.8a entregadas en su alcance;
  [PLU-43 / 08.9](https://linear.app/plusprojects/issue/PLU-43) continúa en Backlog. 08.1/08.2 (PLU-35/36) y
  08.4 (PLU-38) figuran In Progress en Linear. Preservar su evidencia y PLU-44/45/48; la deuda de 08.4 incluye
  redimensionado durante el trazo y medición del contraste nativo. Mantener separadas información firmada y foto
  opcional. No se ha acreditado un historial recuperable de recetas. [Demo sintética](progress/08-8a-demo-runbook.md).
- [Asistente general de Jornada](progress/phase-16.md): el adelanto escrito PLU-47 está Done funcional ([PR 32](https://github.com/JFrancoG/FranAlonso/pull/32));
  PLU-70 conserva la deuda accesible. La fase 16/PLU-9 sigue en Backlog: el adelanto no prueba dictado, el ensayo de
  jornada ni exactitud sobre las marcas que usa Fran. Informes 14 y agenda demo 15 siguen en el tramo integrado.
- Mantener el [registro de localización](progress/localization-en-es.md), la [organización de la app](progress/app-organization.md)
  y los resultados históricos de cada fase. La evaluación remota 19/PLU-10 continúa en Backlog y es opcional.

[Proyecto en Linear](https://linear.app/plusprojects/project/franalonso-ced946bf6e7e): In Progress, con el nuevo orden en el resumen y la descripción.
PLU-112 continúa In Progress. Sin issue propia de 20.2, 20.3, 20.3a, 20.4, 20.4a, 20.5, 20.6 o 20.7 al consultar ni cambios de estado. Sin distribución,
correo real ni emisión. La validación en simulador no acredita el dispositivo de Fran.
