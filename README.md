# FranAlonso

Aplicación iOS reconstruida con SwiftUI mediante Spec Driven Development y TDD.

## Fuentes de verdad

- [Guía de desarrollo](docs/DEVELOPMENT_GUIDE.md)
- [Índice de especificaciones](docs/specs/00_index.md)
- [Constitución del proyecto](docs/specs/01_constitution.md)
- [Progreso actual](docs/Progress.md)
- [Decisiones de arquitectura](docs/ADRs/README.md)
- [Checklist de pull request](docs/PULL_REQUEST_CHECKLIST.md)

## Flujo de trabajo

Cada subfase se ejecuta siguiendo `docs/DEVELOPMENT_GUIDE.md`: preflight, TDD con Swift Testing cuando corresponda, validación, auditoría independiente y actualización de `docs/Progress.md`.

Los builds, tests, previews y diagnósticos se realizan exclusivamente mediante el Xcode MCP oficial. No se usa `xcodebuild`.

## Estado

La primera versión para el iPad de Fran se centra en **inventario y facturación sin fichas de clientes**. El plan incluye categorías de productos y servicios, PVP y entrada por teclado o dictado local. Fran revisa los campos antes de guardar; el número de ticket o factura se asigna por el circuito de numeración. Las recetas siguen en su agenda. Está abierta la [ficha de mostrador de 20.1](docs/progress/20-1-counter-workflow.md) para contrastar con Fran el inventario, el ticket y la factura. Tras la entrega y el feedback se retomarán la última receta, la agenda demo y el asistente general de Jornada.

El [orden de fases](docs/specs/00_index.md) y los [criterios de cada entrega](docs/specs/20_stock_first_roadmap.md) distinguen los módulos ya implementados de lo que falta demostrar en uso real. El [progreso actual](docs/Progress.md) enlaza la evidencia.

## Obsidian

La raíz de este repositorio es el vault `FranAlonso`. Obsidian consulta y edita directamente los documentos versionados, incluidos progreso, specs y ADR. El índice del vault personal enlaza a estos archivos; su diario de desarrollo permanece como histórico. La configuración local `.obsidian/` queda excluida de Git.
