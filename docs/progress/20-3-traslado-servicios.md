# 20.3 · Reasignar los servicios antes de eliminar su categoría

26 de diciembre de 2026. Base e28d089. Petición de Jesús y [respuesta 1 de Fran](20-1-counter-workflow.md).
PLU-112 y PLU-25 en curso, PLU-65 y PLU-54 en Backlog. Develop anterior 3487/3487.
Xcode MCP, Swift 6 estricto, mínimo de la app 27, SDK 27.3 e iPad mini A20 Pro simulado 27.2.

- Extender CategoryRemoval y CategoryManagerViewModel en Categories. Una categoría ocupada solo se
  retira si se elige explícitamente otra activa del mismo ámbito. Conservar destino y unir miembros,
  incluidos inactivos y servicios vinculados a artículos. Mantener el borrado directo con revisión
  de grupos vacíos y el bloqueo de cambios sin guardar. Rechazar identidad propia, baja, mezcla
  de ámbitos, miembros ausentes y datos obsoletos. No tocar PVP, vínculos, stock ni ventas.
- Reutilizar la relectura y el único guardado local de origen y destino, la baja sin miembros y el
  índice compartido. Evitar dos escrituras parciales o quitar individualmente los servicios antes
  de eliminar el grupo. Si falla la escritura, conservar revisión y destino. Sin cambios de esquema.
- En CategoryManagerScreen y ES/EN, orientar cuando falta otro grupo, distinguir servicios de productos,
  explicitar que los inactivos también se trasladan, mostrar origen, cantidad, destino y resultado.
  Poder cambiar de destino o cancelar sin guardar. Revisar foco, errores, texto adaptable y controles
  nativos de 44 pt. Conservar una vía visible de cancelación. Previews deterministas en Large, XXX Large
  y AX 5. Registrar límites en la [matriz](../accessibility/evidence/20-3-categorias.md) y actualizar la guía.
- Swift Testing RED/GREEN con servicio profesional, artículo vinculado, inactivo, destino ocupado,
  búsqueda en Servicios y Cobrar, cancelación, revisión obsoleta, reapertura y copia de demo.
  Pruebas focales y completas Develop, ambos builds de pruebas, diagnósticos y POST independientes.
  Sin entrega Git, cambios en Linear, activación live ni cierre integral. Conservar los tres ajustes
  locales. Para revertir, volver a bloquear la acción en servicios sin modificar las categorías ya movidas.

[Spec 20](../specs/20_stock_first_roadmap.md) y [base de gestión](20-3-gestion-propuesta.md).
ADR 0001–0006, 0011, 0021–22, 0026, 0029, 0035 y 0036. Sin API nueva.
Apple [ModelContext](https://developer.apple.com/documentation/swiftdata/modelcontext) y
[foco de accesibilidad](https://developer.apple.com/documentation/swiftui/view/accessibilityfocused(_:equals:)).

## Ajuste tras el ensayo de la hoja

En 012454 el contador nativo de la lista da 4,35 a 1 sobre blanco. En 01_24_29_675, tras conservar,
el nombre queda parcialmente bajo la barra por el desplazamiento forzado. Probar un contador numérico
con estilo TextPrimary y valor accesible explícito sin duplicar la locución del nombre. Conservar
una sola acción en la fila. Al volver, solicitar que se vea el botón de revisión sin forzar su anclaje
superior. Frente a volver siempre al inicio, se mantiene como objetivo la acción de origen incluso
en tamaños accesibles. Repetir la muestra de contraste, el recorrido y la regresión.
Apple [valor accesible](https://developer.apple.com/documentation/swiftui/view/accessibilityvalue(_:))
y [desplazamiento](https://developer.apple.com/documentation/swiftui/scrollviewproxy/scrollto(_:anchor:)).
