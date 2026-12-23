# 20.7 · Búsqueda accesible y recuperación del catálogo

18 de diciembre de 2026. Continuación local solicitada por Jesús. Main 4552837, 199 cambios
previos preservados. [20.6](20-6-ensayo-recuperacion.md) y [20.3](20-3-categorias-propuesta.md)
como punto de partida. Esquema 6, iOS 27.0, Swift 6 estricto, Xcode MCP 27.3. Última suite
Develop 3299/3299, ambos esquemas compilados para pruebas, dos avisos AppIntents por registro.
Linear consultado en lectura. PLU-112 en curso y PLU-54, 65 y 79 en Backlog. Sin cierre.

## Recuperación en disco

- En App/Persistence, antes de construir el contenedor en disco de ModelContainerFactory, detectar un
  archivo principal de cero bytes o no regular y la ausencia del principal con restos -wal, -shm o
  -journal en su URL exacta. Consultar atributos solo para distinguir ausencia confirmada, resto y
  fallo. Conservar errores de acceso. Rechazar restos sin tocar nada. Pasar errores al arranque y
  reintento explícito existentes. Ningún reset, copia automática, SQL, deducción de titular ni cambio
  de política de acceso. Si falta todo sigue siendo indistinguible de una instalación nueva. El sistema
  gestiona sus auxiliares si el principal es válido. Sin asumir que toda versión de SwiftData sea SQLite.
  No cambia esquema, rutas de producción, modelos, Keychain ni contenedores en memoria.
- Swift Testing con configuración temporal explícita y producción compartiendo la misma apertura,
  nunca probar contra el almacén activo. TDD de primer arranque, reapertura, restos, vacío, error
  y recuperación tras corregir la causa en el entorno aislado. Usar en CounterRecoveryStore con
  comprobación adicional de origen existente en el ensayo. Conservar DiskStoreLifetime.
- Ampliar CounterRecoveryTests y CounterRecoveryAccessTests. Crear grupos de productos y servicios
  mediante la operación real antes de los dos cobros. Verificar identidad, pertenencia, operación
  pendiente, búsqueda y valores en copia antes y después de reanudar la subida simulada y en origen.
  Probar almacén con solo categoría, ausencia de vínculo, identidad ajena, copia dañada y recuperación
  desde el original sin reescribir los bytes dañados. Comprobar destino ocupado y original intacto.
  La verificación del contenido esperado solo pertenece al ensayo. No se implementa importación,
  copia en caliente, restauración entre dispositivos, custodia, decisión de categorías o activación live.

## Accesibilidad

- 1.4.3 en [las tres búsquedas](../accessibility/evidence/20-3-categorias.md). Las pistas nativas
  preexistentes miden 3,22–3,44 a 1 y desaparecen al escribir. Sustituir solo esos tres searchable
  por un control compartido de presentación en Categories con TextField nativo, rótulo persistente
  Nombre o grupo de alto contraste, borrar, teclado Buscar, foco, acceso Cmd-F, tamaño de toque de
  44 pt y disposición adaptable. Mantener el binding de consulta, filtros de caja, errores,
  reintentos, selecciones y estado en los ViewModels existentes. Sin alterar otros buscadores.
  Situar el control sobre la lista mediante safeAreaInset sin tapar las filas. Revisar AX 5 y ventanas
  compactas. Mantener controles accesibles del gestor y comprobar bordes reales. Recursos ES/EN,
  inventario, preview determinista y ampliación de la matriz. No tocar estilos globales ni introspectar
  UIKit. Se descarta depender de recolorear una pista que igualmente se oculta al escribir.
- Pruebas existentes de filtros y reintento, RED visual en capturas previas y RED del inventario
  del nuevo texto. Xcode MCP para preview Large, XXX Large y AX 5, contraste adicional, interacción
  en simulador con Jornada aislada, diagnósticos, regresión y ambos esquemas para pruebas. Nada de
  pruebas UI nativas. La validación física y con ayudas queda abierta antes del candidato real.
- Reversión sin migrar, conservando el esquema y datos. Revisiones independientes PRE y POST.
  Actualizar evidencia, guía, plan y fase. Sin Git remoto, distribución ni cambios de estado.

## Fuentes

Constitución, specs 17, 18 y 20, ADR 0002, 0011, 0018, 0021, 0022, 0029, 0035 y política Swift.
Apple [configuración](https://developer.apple.com/documentation/swiftdata/modelconfiguration/url),
[atributos](https://developer.apple.com/documentation/foundation/filemanager/attributesofitem(atpath:)),
[foco](https://developer.apple.com/documentation/swiftui/focusstate),
[área segura](https://developer.apple.com/documentation/swiftui/view/safeareainset(edge:alignment:spacing:content:))
y [SQLite WAL](https://www.sqlite.org/wal.html).

## Ajuste de foco tras prueba de la hoja de Caja

En dos aperturas del selector desde Jornada la lupa marca el campo sin activar la entrada.
RED visual y de interacción en Fran QA Checkout Search, 16_23_10_822 y 16_23_52_021.
El toque directo sí admite la consulta completa. En CatalogueSearchField y SaleServicePickerScreen
usar entrada directa en la hoja. El rótulo sigue visible, el campo nativo ocupa también la zona
antes reservada a la lupa. Conservar borrar y retorno de foco, teclado Buscar, tabulación y nombre
accesible. Botón de lupa con ⌘F solo en las dos listas donde la activación funcionó. No atribuir al
campo un [atajo de botón](https://developer.apple.com/documentation/swiftui/keyboardshortcut).
Revisar el atajo de la hoja con teclado externo antes del candidato. Se descartan temporizadores,
dobles cambios artificiales de foco y acceso al teclado mediante UIKit. Sin tocar consultas, datos,
filtros ni dictado. Volver a ensayar dos aperturas y el toque en la zona de la lupa, borrado,
cero resultados e Intro. Repetir previews de Caja, builds, diagnósticos, suite y POST afectado.
[TextField](https://developer.apple.com/documentation/swiftui/textfield) y
[FocusState](https://developer.apple.com/documentation/swiftui/focusstate).
