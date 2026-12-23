# 20.3 · Inventario de trabajo

17 de diciembre de 2026. Jesús pide avanzar con el listado, búsqueda, ajuste, PVP y preparación de categorías
mientras Fran responde en [20.1](20-1-counter-workflow.md). Aplican las specs [09](../specs/09_products_stock.md),
[10](../specs/10_services_catalog.md), [20](../specs/20_stock_first_roadmap.md) y ADR 0011, 0022, 0029, 0033–0035.
La base local de 20.2 pasó 3143 pruebas. Linear conserva PLU-112 en curso y no consta tarea propia para 20.3.
Se mantienen los cambios locales previos. Xcode MCP 27.3, SDK 27.3, iOS 27.0, Swift 6 estricto, iPad Air 11 M4
simulado 27.2. La versión comunicada en noviembre no identifica el modelo ni acredita una prueba física.

## Alcance autorizado y diseño

- En Products, ampliar SearchProductsUseCase a coincidencia parcial de todas las palabras en cualquier orden
  dentro del nombre, con tildes y caja flexibles, manteniendo orden e inactivos. La marca y variante se
  buscan cuando constan en ese nombre. No inferir identidad, campos nuevos ni coincidencias fonéticas.
- ProductListScreen, ProductListContent y ProductRow se comparten en el mostrador y en el catálogo integrado.
  Cada fila montada observa el saldo del ID mediante un pequeño ViewModel observable de lectura en MainActor
  y un caso de uso de Products sobre StockRepository.observeQuantity. Reutiliza el actor, el índice por producto,
  StockQuantityPolicy y las invalidaciones de ajuste, venta y anulación. Distinguir carga, cero, negativo y
  fallo con reintento local. El flujo sin valores o la dependencia ausente en previews finitas no dan cero.
  Conservar el acceso a la ficha e incorporar un botón independiente para abrir StockAdjustmentScreen con el
  ID visible, también inactivo. ProductListViewModel excluye destinos simultáneos y descarta cierres tardíos.
  Mantener confirmación, motivo, contexto efímero, reintento idempotente y validaciones actuales.
- AppDependencies, AppShellScreen y CatalogScreen inyectan lectura de saldo y ObserveServicesUseCase.
  ProductListViewModel observa el catálogo una vez por pantalla y agrupa por linkedProductID los conceptos
  activos de tipo producto. Mostrar sus nombres y PVP vigentes en la moneda original, incluido cero, sin
  aplicar descuentos ni elegir un favorito. Conservar indicador de inactivo del producto. Sin vínculo activo
  omitir PVP. Error de precios independiente con reintento. El alta y la edición del PVP siguen en Servicios.
- Preparar en SearchServicesUseCase la búsqueda por nombre o categoría explícita aportada por ID, probada
  con agrupaciones sintéticas. Mantener el comportamiento sin clasificación y los filtros del llamador.
  El origen real, la edición y la persistencia de categorías quedan pendientes de Fran.
- Localizable.xcstrings EN/ES, inventario de claves, previews deterministas, foco al cerrar y acciones
  identificadas por producto, disposición adaptable, evidencia y seguimiento en Progress y phase-20.

## Alternativas, riesgos y comprobación

Un saldo guardado duplicaría el libro. Recorrer todo el histórico o abrir todas las escuchas al cargar escalaría
con el catálogo completo. Se prefiere la lectura indexada por fila con el ciclo de vida de
[List](https://developer.apple.com/documentation/swiftui/list) y
[task](https://developer.apple.com/documentation/swiftui/view/task(id:name:priority:file:line:_:)).
SwiftUI controla la materialización. Cada cambio puede releer las filas montadas, por lo que habrá que medir
en el iPad con datos representativos. Cancelar al salir y proteger contra respuestas obsoletas por generación.
Un PVP en Product divergiría de Service.price. Inventar categorías a partir del nombre mezclaría conceptos.

Swift Testing RED y GREEN para variantes, grupos por ID, precios múltiples, desvinculación, fallos independientes,
cancelación y reemplazo, rutas de ajuste y relectura de movimientos repetidos. Verificar con SwiftData local
2 + 4 − 1 = 5 tras reapertura y conservar las pruebas de venta y compensación. Build y diagnósticos de ambos
esquemas, suite Develop y previews Xcode MCP con tamaños Large, XXX Large y AX5. Revisiones independientes
antes y después, validación de localización, diff y gobernanza. Sin alegar validación manual o cierre integral.

Retirar esta presentación, sus dependencias y las ampliaciones de búsqueda revierte el cambio. Sin esquema,
migración, fracciones, costes, mínimos, historial visible, modificación de ventas o sync, servicios reales,
dictado, publicación ni cambio de estado. Toda decisión material adicional vuelve al propietario.
