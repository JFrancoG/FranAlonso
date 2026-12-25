# Project Progress

Última actualización: 2026-12-25

**[20.7 · Calidad del mostrador](progress/20-7-calidad-candidato.md) en la [PR 63 en borrador](https://github.com/JFrancoG/FranAlonso/pull/63). Avance parcial.**
[Apertura](accessibility/evidence/20-2-counter-entry.md), [búsqueda](accessibility/evidence/20-3-categorias.md),
[cantidad y selección](accessibility/evidence/20-7-cantidad.md) y [formularios](accessibility/evidence/20-7-formularios.md)
con rótulos y avisos revisados. Probada la cancelación en SwiftData.
[20.3](progress/phase-20.md) con esquema 6, alta y asignación por ámbito.
[Práctica para Fran](progress/20-7-guia-fran.md). Pasan 3469/3469 pruebas Develop y 1093 textos.
Ambos esquemas compilan para pruebas con dos avisos de AppIntents por registro.
[Pruebas y revisiones](progress/phase-20.md).
Pendientes Release, pruebas físicas, accesibilidad integral, demás respuestas de Fran, emisión y recuperación reales.

[20.6 · Recuperación](progress/20-6-ensayo-recuperacion.md) sigue parcial.
[Copias de demo](accessibility/evidence/20-7-copias.md) con avisos de subida separados.
[Reanudación](progress/20-7-reanudar-propuesta.md) del mostrador solo con datos idénticos.
[Inventario separado](progress/20-7-inventario-recuperado-propuesta.md) con
[rescate de un ajuste](progress/20-7-rescate-propuesta.md) en tres carpetas nuevas.
[Entradas](progress/20-7-entrada-recuperada-propuesta.md) con revisión del saldo. Caja en consulta.
[Por referencia](progress/20-7-referencia-propuesta.md) y [destinos nuevos](progress/20-7-nuevos-destinos-propuesta.md)
desde carpetas de solo lectura en simulador.
Fran elige a Jesús para acceder a la copia y custodiar la clave. Pendientes procedimiento de custodia,
verificación del titular, proveedor y recuperación operativa real en otro iPad.

[Respuestas de Fran del 24 y 25 de diciembre](progress/20-1-counter-workflow.md) y [preguntas pendientes](progress/20-1-preguntas-para-fran.md).
Una categoría como máximo por elemento y reasignación previa de productos al eliminar. Descuentos por línea
y total. Solo Fran emite desde un iPad y consultará la numeración con la asesoría antes del cambio sin solapamiento.
Mail y acceso a fórmulas desde el iPhone confirmados por Fran. Sin suplente designado para la recuperación.
[Evidencia](progress/phase-20.md) · [Plan](progress/20-plan-entrega-fran.md).

[20.4](progress/20-4-ensayo-mostrador.md) conserva el pago y la solicitud local sin emitir.
[20.5](progress/20-5-ensayo-documentos.md) consulta el PDF del cierre. Solo ofrece correo a petición
en ventas cerradas con subida confirmada fuera de la demo. Numeración y almacenamiento remotos inactivos.
Pendientes los ensayos de dictado de [catálogo](progress/20-3a-ensayo-ipad.md) y [venta y factura](progress/20-4a-ensayo-ipad.md).

**Objetivo actual:** primera entrega en el iPad de Fran con inventario y facturación sin ficha de cliente.
V1 con categorías, PVP y teclado. Dictado asistido opcional en equipos compatibles.
[Alcance del dictado](ADRs/0036-reviewed-dictation-for-manual-entry.md).
Las recetas siguen en la agenda. La demo integrada vendrá después de V1. [Decisión](ADRs/0035-stock-and-manual-billing-first.md)
· [Orden de todas las fases](specs/00_index.md) · [Criterios de entrega](specs/20_stock_first_roadmap.md).

**En curso: 20.1 · [PLU-112](https://linear.app/plusprojects/issue/PLU-112)**. La [ficha de mostrador](progress/20-1-counter-workflow.md)
recoge recepción, consumo, ticket mixto y factura con reintento. Solo catálogo a PVP, sin línea libre.
PDF por correo a petición. Una salida por envase terminado. Categorías propias sin ninguna fija.
Buscar por categoría reúne sus servicios. Solo se muestra el saldo actual.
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

[Proyecto en Linear](https://linear.app/plusprojects/project/franalonso-ced946bf6e7e): In Progress.
PLU-112 en curso. Sin issue propia de 20.2–20.7 ni cambios de estado. Sin distribución,
correo real ni emisión. La validación en simulador no acredita el dispositivo de Fran.
