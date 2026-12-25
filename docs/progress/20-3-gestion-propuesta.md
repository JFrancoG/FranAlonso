# 20.3 · Editar y retirar categorías propias

Base 81cfda5. Continuación autorizada por Jesús según [respuestas de Fran](20-1-counter-workflow.md).
PLU-112 y PLU-25 en curso. Develop 3469/3469 anteriores. Xcode MCP, Swift 6 estricto, mínimo 27,
SDK 27.3, simulador iPad A16 27.2. Se preservan tres cambios locales de configuración.

- En Features/Categories, editar también el nombre, mantener identidad, ámbito y reglas de unicidad,
  compartir el índice al guardar. Una categoría como máximo por elemento y ámbito, sin grupos fijos.
  Mantener la edición de miembros existente. Permitir borrar categorías vacías de ambos tipos.
  Para productos exigir un destino activo distinto del mismo ámbito y trasladar todos, incluidos inactivos,
  sin tocar sus datos. Si falta destino, indicar cómo crearlo. Servicios con miembros siguen sin borrado.
- En la misma hoja, separar editar y eliminar. Exigir guardar o descartar primero los cambios. Elegir
  destino explícito sin preselección, revisar origen, cantidad y destino, confirmar o cancelar sin mutar.
  ViewModel con intenciones, controles nativos, texto adaptable ES/EN, foco y avisos. Pruebas de errores
  con borrador conservado y cancelación. Sin depender de deslizar, color, ni de menús con texto truncado.
- Domain prepara la retirada. Data revalida el snapshot completo en un contexto independiente sin
  autosave, una sola escritura con nuevas operaciones y marca de borrado sin miembros. Impedir reutilizar
  identidad eliminada. Conservar esquema 6, sin borrar físicamente ni hacer dos guardados que puedan
  dejar productos huérfanos. Store publica solo tras éxito. App inyecta la operación.
- Conservar la marca en la copia de demo de Recovery, excluirla del recuento y búsqueda. Codable sigue
  leyendo categorías anteriores. Distinguir nombres de bajas de los activos al codificar para que una
  versión antigua rechace una baja en lugar de reactivarla. Rechazar estados ambiguos. Para revertir
  ocultar acciones conservando lector compatible, sin reset. Sin tocar cifrado, proveedores ni servicios.
- Swift Testing RED/GREEN con renombrado, duplicados, traslado, destinos inválidos, obsolescencia,
  reapertura, copia y restauración. Regresión Develop, dos builds de pruebas, diagnósticos, previews
  Large, XXX Large y AX 5, evidencia y auditorías independientes. Sin live, entrega, cierre o cambio de estado.

[Spec 20](../specs/20_stock_first_roadmap.md), ADR 0001–0006, 0011, 0017–18, 0021–22, 0026, 0029, 0035 y 0036.
Apple vía Xcode MCP, [contextos](https://developer.apple.com/documentation/swiftdata/modelcontext),
[autosave](https://developer.apple.com/documentation/swiftdata/modelcontext/autosaveenabled) y
[foco](https://developer.apple.com/documentation/swiftui/view/accessibilityfocused(_:equals:)).
