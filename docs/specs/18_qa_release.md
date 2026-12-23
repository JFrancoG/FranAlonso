# Fase 18 — QA, TestFlight y entrega

## Objetivo

Preparar una versión estable para uso real en iPad, con evidencia de calidad, migración y recuperación, sin ampliar funcionalidad.

## Estrategia de QA

- Swift Testing cubre Domain, Data, sincronización, Stores y ViewModels.
- No se crean XCTest, XCUITest ni tests UI nativos.
- Los flujos visuales se validan con previews, revisión manual y un checklist en dispositivos acordados.
- Cualquier ajuste de esta fase corrige un defecto o deuda de entrega; una feature nueva vuelve a planificación.
- Según [ADR 0029](../ADRs/0029-progressive-accessibility-validation.md), las validaciones accesibles aplazadas se retoman
  por flujo tras incorporar el feedback de Fran. Esta fase comprueba su cierre; no retrasa hasta aquí su ejecución.
- Antes del primer candidato para uso real, inventariar las issues de validación vinculadas a entregas funcionales,
  completar evidencia aplicable, resolver defectos y obtener revisión independiente. Una issue funcional `Done` no
  acredita por sí sola esta puerta. El inventario inicial de 08.7 vive en su [matriz](../accessibility/evidence/08-7-consent-flow.md).
- Aplicar 18.1–18.10 al primer candidato de inventario y facturación manual y repetir por impacto al ampliar el
  producto. Antes de aceptar la primera build, documentar todas las rutas y acciones alcanzables, incluidos autenticación,
  catálogo cobrable, venta y pago, PDF, recuperación y cualquier correo o histórico expuestos. Completar su evidencia de
  accesibilidad y resolver sus hallazgos conforme a ADR 0022/0029. La deuda de un módulo futuro queda vinculada, con
  evidencia de que el candidato no permite acceder a él. El cierre integral de esas fases sigue pendiente.
- Verificar que Production/Release no admite el perfil de demo. El primer candidato requiere inventario persistente,
  numeración autorizada con sus dos series, PDF de la operación pagada y restauración comprobada en el iPad acordado.
  Ensayar pérdida de conexión y reapertura, comprobando que no se duplican movimiento, pago, documento ni número.
  Fran debe completar ambos recorridos por teclado o selección, sin ficha de cliente ni permiso de micrófono. Validar
  requisitos fiscales y conservación antes de usar datos o documentos del negocio.
- Para el dictado opcional de V1, registrar el resultado de voz e inferencia reales en iPad compatible y las
  capacidades del iPad de Fran. Usar los casos de aceptación de la [spec 16](16_on_device_voice_assistant.md).
  Verificar edición accesible, rechazo, permisos e interrupciones, ruta manual con modelo no disponible y ausencia
  de contenido de voz o fiscal en logs o analítica. El ensayo de ocho horas es para el asistente de Jornada posterior.
  [Puertas de la primera entrega](20_stock_first_roadmap.md).

## Subfases

| ID | Tarea | Test primero | Validación |
|---|---|---|---|
| 18.1 | Ejecutar suite completa y revisar tests frágiles. | Reproducir cualquier fallo antes de corregir. | Suite verde, paralela y determinista. |
| 18.2 | Compilar todos los targets con warnings como errores. | Diagnóstico reproducible. | Cero warnings mediante Xcode MCP. |
| 18.3 | Validar migración y recuperación de datos. | Esquema anterior, pendientes y reinicios. | Sin pérdida ni duplicados. |
| 18.4 | Ejecutar checklist manual iPad/iPhone acordado. | No aplica test UI nativo. | Navegación, multitarea, accesibilidad y documentos. Añadir el asistente local al distribuir ese recorrido. |
| 18.5 | Corregir defectos UX sin nuevas features. | Test de lógica antes de cada corrección. | Previews y recorrido afectado. |
| 18.6 | Revisar privacidad, permisos y datos sensibles. | Estados denegado/restringido y ausencia de retención conversacional. | Descripciones y comportamiento correctos. |
| 18.7 | Crear guía de uso y recuperación. | Revisión contra build candidata. | Pasos reproducibles para Fran, incluido fallback manual. |
| 18.8 | Fijar versión/build y preparar release notes. | Validación de configuración. | Build identificable y trazable. |
| 18.9 | Distribuir por TestFlight. | Smoke manual sobre build distribuida. | Instalable en dispositivos acordados. |
| 18.10 | Recoger feedback como issues priorizados. | Reproducción y criterio de aceptación. | Sin mezclar feedback con el build cerrado. |

## Resultado de fase

Build candidata trazable, sin warnings, con suite verde, validación manual y plan de recuperación documentado.

## Cierre obligatorio de cada subfase

Ejecutar las puertas especializadas de [DEVELOPMENT_GUIDE.md](../DEVELOPMENT_GUIDE.md). La build candidata para uso real
no se entrega mientras falte evidencia aplicable o cualquiera de las auditorías conserve hallazgos válidos abiertos,
salvo las excepciones de producto aceptadas por sus ADR específicos. La demo de feedback con deuda explícita de ADR
0029 no acredita este cierre ni autoriza distribución o activación live.
