# Fase 07 — Design system, localización y navegación

## Objetivo

Construir una interfaz iPad-first adaptable, localizada y accesible, con componentes semánticos y navegación tipada,
sin introducir lógica de negocio en Views.

## Decisiones de fase

- Paletas aprobadas: [`../design/brand-palettes.md`](../design/brand-palettes.md).
- Navegación aprobada: [`../design/navigation.md`](../design/navigation.md).
- Accesibilidad: ADR 0022 y [`../accessibility/WCAG22_AA_IOS.md`](../accessibility/WCAG22_AA_IOS.md).
- Tokens y componentes viven en `Shared/Presentation` solo cuando existe reutilización real.
- En 07.2, fila y tarjeta compartidas quedan `N/A`/diferidas mientras no exista un segundo consumidor o una invariante
  común demostrada; se reevaluarán con el primer flujo real de Clientes o Jornada, sin crear APIs ni Views sin uso.
- 07.4 queda `N/A`/diferida a 12.3–12.4: no existe todavía una pantalla de venta ni un estado de Presentation que
  consuma la advertencia o confirmación. La fase 12 conserva `SaleDraftStore` y `SaleDraftViewModel` como propietarios
  del flujo real; no se crea una abstracción compartida, copy ni comportamiento de logout para anticiparlo.
- En la aplicación integrada, la raíz autenticada usa `TabView` con `.sidebarAdaptable` y `AppShellViewModel` posee
  `AppSection`. La selección inicial de Jornada corresponde a ese recorrido.
- Tras desbloquear la primera versión en el iPad, Fran debe tener acceso directo al inventario y a la facturación
  manual. En los formularios acordados, un control explícito ofrece dictar y revisar campos, junto a la edición
  por teclado o selección. Se verifican todas las pantallas y acciones alcanzables desde ambas entradas.
  [Hoja de ruta de inventario y facturación](20_stock_first_roadmap.md).
- Cada sección conserva su `NavigationStack`; las rutas tipadas son locales y solo existen si hay varios destinos.
- No se crea router global, `NavigationPath` global, deep links ni restauración completa sin requisito demostrado.
- En la aplicación integrada, Jornada, Histórico, Clientes, Catálogo e Informes son secciones principales; Agenda permanece auxiliar `Demo`.
- Formularios y ediciones identificadas usan `.sheet(item:)`.
- Carga, vacío, contenido y error se representan explícitamente.

## Subfases

| ID | Alcance | Evidencia principal |
|---|---|---|
| 07.1 | Tokens visuales y nombres semánticos desde la paleta aprobada. | Catálogo, cuatro apariencias, contraste y Dynamic Type. |
| 07.2 | Botones y campos reutilizables demostrados; fila y tarjeta `N/A`/diferidas hasta su primer consumidor real. | Tests de lógica fuera de View, estados, interacción y accesibilidad; decisión `N/A` trazada. |
| 07.3 | Vistas de carga, vacío y error. | Estados de ViewModel, previews y localización completa. |
| 07.4 | `N/A`/diferida: confirmación y alerta de stock con su consumidor real en 12.3–12.4. | Gate read-only: sin consumidor de Presentation; no se anticipa API ni evidencia runtime. |
| 07.5 | `AppSection`, `AppShellViewModel` y rutas locales necesarias. | Selección, push/pop y presentación por identidad. |
| 07.6 | Shell adaptable con Jornada inicial. | Estado por sección, iPhone, iPad, orientación y multitarea. |
| 07.7 | Completar `Localizable.xcstrings`. | Claves, placeholders, truncamiento y RTL. |

## Criterio de cierre

Cada subfase usa `$franalonso-start-subphase` y `$franalonso-finish-subphase`. Toda pantalla aplica
`$ios-accessibility-implementation`, completa la evidencia de ADR 0022 y supera ambos revisores especializados cuando
corresponda. Las reglas globales no se repiten aquí: rigen la constitución, ADR y guía de desarrollo.

## Resultado

Sistema visual y navegación moderna, accesible, localizada y desacoplada de infraestructura.
