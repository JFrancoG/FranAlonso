# 20.3 · Categorías creadas por Fran

18 de diciembre de 2026. Jesús pide gestión de categorías y dejar abiertas las fijas. Fran decidirá
si cada elemento puede estar en varios grupos. Base main 4552837, 183 cambios previos preservados.
Linear consultado en lectura, 108 tareas, PLU-112 en curso y sin ítem separado para 20.3. Última
regresión 3291/3291 en Develop, compilación para pruebas en ambos esquemas y dos avisos AppIntents
por registro. Xcode MCP 27.3, Swift 6 estricto, mínimo 27.0, simulador iPad A16 27.2.

## Corte local y alternativas

- Crear categorías vacías o con miembros, listar, revisar y modificar la pertenencia de productos
  o servicios desde sus respectivas listas. Mantener el nombre del grupo existente de momento.
  Sin grupos iniciales, fijos, borrado, renombrado ni importación. Modelo que admite conjuntos de IDs.
  Hasta la respuesta de Fran solo añadir miembros sin clasificar. Mostrar los de otros grupos con su
  categoría, sin moverlos automáticamente. Se puede desmarcar, guardar y reasignar expresamente.
  Sin clasificación inferida de nombres. Un servicio vendible vinculado y el producto son independientes.
- Una hoja en cada lista con una pantalla de categorías y edición de selección, búsqueda local,
  estado vacío, cancelar o confirmar, validación de nombre vacío, control de duplicados por ámbito
  ignorando mayúsculas, espacios redundantes y acentos. Proteger los borradores frente a descarte
  accidental. Conservar IDs aunque coincidan nombres. Comprobar catálogo obsoleto y errores antes
  de grabar. Mostrar la pertenencia en el gestor. Ampliar la búsqueda de ambas listas y del selector
  manual de venta sin modificar sus filtros de elegibilidad o el dictado. La búsqueda por nombre sigue
  disponible ante fallo de lectura de categorías. No modificar PVP, tipo, stock, ventas ni documentos.
- Features/Categories con Domain de ámbito, categoría, validación y pertenencia, adaptador SwiftData
  en Data y Store observable MainActor de sesión en Presentation para compartir el índice derivado entre
  los tres consumidores. Un ViewModel por pantalla. App compone las operaciones mediante closures
  MainActor con ModelContext efímero según ADR 0011. Lectura local y escritura síncrona acotada en
  contexto limpio del mismo contenedor, sin guardar ni revertir trabajo ajeno. Contrastar la versión
  leída y los IDs al guardar, no sobreescribir cambios concurrentes. Volver a consultar al abrir.
  En AppShell y CatalogScreen inyectar en las listas y factoría de selección. Products y Services
  limitados a listas, búsqueda, filtro y selector. Textos ES/EN, etiquetas, foco y errores, Dynamic
  Type, botones de 44 pt y previews deterministas. Evitar reglas en View.
- Modelo adicional por categoría con id, ámbito, nombre, pertenencias Codable, operación pendiente,
  revisión de base remota y estado de borrado. Sin writers remotos, reconciliación ni promesa de
  sincronización. Una edición local sustituye la instantánea pendiente todavía no enviada. Antes
  de habilitar tráfico, concretar conflicto, historial y reintentos según ADR 0002/0006. Descartados
  modificar los DTO o modelos históricos de productos y servicios, un fichero paralelo, UserDefaults
  y clasificar al guardar una ficha con dos escrituras independientes.
- Nueva versión 6 de App/Persistence por adición, 5 a 6 ligera. Mantener versiones 1–5 intactas.
  Ampliar SwiftDataStorePristineDataSource para no otorgar acceso a un almacén ocupado solo por
  categorías. Sin reset ni fallback. Primero probar plan y versión candidata explícitos con matriz
  raw 1–5 y origen desconocido. Componer Schema.franAlonso solo al pasar. Si falla, detener la
  adopción. Tras crear datos no bajar de versión ni eliminar la tabla para revertir. Retirar antes
  la exposición de la UI y conservar el esquema que lee esos datos.

## Pruebas y alcance de entrega

Swift Testing primero en FranAlonsoTests. Ampliar BillingDocumentsSchemaMigrationTests conservando
histórico y bytes, dos reaperturas, PhaseFiveSchemaMigrationPlanTests, SwiftDataStorePristineDataSourceTests.
Probar alta y lectura de grupos, errores, IDs, estados, persistencia, búsqueda de Color y filtro activo.
Suites focalizadas y completa Develop, compilación para pruebas de ambos esquemas, diagnóstico y logs
con Xcode MCP. Previews Large, XXX Large, AX 5. Registrar límites en matriz de accesibilidad y fase 20.
Revisiones independientes antes del código y después. Sin cambio de dependencias, objetivos, Firebase,
permisos, estado de Linear, distribución ni Git remoto. Actualizar modelo de iPad en guías de trabajo.
No se cierra 20.3 ni 20.7.

[20](../specs/20_stock_first_roadmap.md), [20.1](20-1-counter-workflow.md), ADR 0001–0006, 0011,
0018, 0021, 0022, 0026, 0029, 0035 y 0036. Apple vía Cupertino,
[SchemaMigrationPlan](https://developer.apple.com/documentation/swiftdata/schemamigrationplan),
[etapa ligera](https://developer.apple.com/documentation/swiftdata/migrationstage/lightweight(fromversion:toversion:))
y [evolución del esquema](https://developer.apple.com/videos/play/wwdc2023/10195/).
