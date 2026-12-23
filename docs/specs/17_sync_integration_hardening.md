# Fase 17 — Integración y endurecimiento

## Objetivo

Probar recuperación, idempotencia, seguridad y rendimiento de cada alcance antes de distribuirlo. La primera
entrega cubre inventario, precios de catálogo y facturación en el iPad, tanto con edición manual como con dictado
local revisado. La segunda amplía la integración a los módulos que se incorporen, incluidas recetas y asistente de Jornada. [Orden y subfases de entrega](20_stock_first_roadmap.md).

## Diseño

- `AppSyncEngine` orquesta SyncEngines de colección sin asumir orden de entrega ni exactamente una ejecución.
- Las dependencias entre colecciones se expresan mediante IDs y políticas, no pasando modelos SwiftData vivos.
- Login, foreground y recuperación de conectividad pueden solicitar sync; la coalescencia evita trabajos duplicados.
- La concurrencia se limita para no saturar Firestore, memoria o batería y respeta cancelación.
- Los errores de infraestructura se traducen a errores de dominio/presentación; los mensajes visibles son localizados.
- Las reglas Firestore/Storage y el aislamiento de datos se prueban con emulador o entorno controlado fuera de la suite unitaria, sin convertirlo en dependencia de cada test.
- El ciclo de vida global prueba que logout, bloqueo, background e interrupciones detienen la sesión de voz y que ningún dato conversacional entra en sync, almacenamiento o telemetría.

## Aplicación al primer candidato

- Para 17.1–17.8, identificar las colecciones, servicios y operaciones efectivamente accesibles desde sesión,
  inventario, catálogo cobrable, venta, pago y emisión. Verificar sus permisos, fallos y conflictos con la composición
  prevista para trabajar. La indisponibilidad de red debe conservar los datos locales y los trabajos pendientes.
- Para 17.9–17.11, ensayar con datos ficticios en un entorno controlado. Crear un producto, registrar entrada/salida,
  cobrar un producto vinculado y un servicio, y emitir ticket y factura sin ficha. Cortar red o terminar la app antes y
  después de aceptar el movimiento, el pago, la reserva de número y el PDF. Al reabrir, el saldo, los pagos, las dos
  series y cada documento deben reconciliarse sin pérdidas, registros de pago duplicados ni descuentos repetidos. Recuperar la
  copia acordada en un almacén separado y cotejarla con productos, movimientos y documentos conocidos.
- Distinguir el funcionamiento sin conexión del inventario de la reserva remota definitiva. Toda operación remota
  necesaria para trabajar requiere validación en el entorno correspondiente y autorización de activación separada.
  La integración con Clientes, informes, agenda y asistente de Jornada se completa después al introducir cada recorrido.
- Repetir con el dictado por formulario disponible, denegado e interrumpido. Comparar el mismo guardado por teclado y
  desde campos revisados tras dictarlos. Una respuesta tardía, la pérdida de red o el cambio de formulario no alteran
  campos ya corregidos, duplican un movimiento ni reservan un número. Comprobar que solo el dato de negocio confirmado
  entra en persistencia, copia y sincronización. [Alcance local de V1](16_on_device_voice_assistant.md).

## Subfases

El perfil sintético en memoria de08.8a ([ADR0030](../ADRs/0030-reusable-demo-and-early-foundation-models.md)) es
infraestructura de demo y no satisface17.9 ni el recorrido de integración/reinicio17.10–17.11. Esta fase contrasta
los adaptadores reales bajo su gate operativo; no presenta resultados simulados como evidencia de sync o red reales.

| ID | Tarea | Test primero | Validación |
|---|---|---|---|
| 17.1 | Implementar `AppSyncEngine`. | Colecciones parciales, repetición, orden distinto y cancelación. | Convergencia sin duplicados. |
| 17.2 | Integrar solicitud de sync tras login. | Múltiples eventos de sesión. | Coalescencia y UI local disponible. |
| 17.3 | Integrar foreground/conectividad. | Rafaga de eventos, offline y recuperación. | No bloquea MainActor. |
| 17.4 | Unificar traducción de errores por capas. | Infraestructura → Domain → estado localizado. | Sin tipos Firebase en Presentation. |
| 17.5 | Completar estados carga/vacío/error/reintento. | ViewModels/Stores afectados. | Previews y revisión manual. |
| 17.6 | Implementar observación y resolución explícita de conflictos. | Elegir local/remoto, revisión remota cambiante, reintento y cancelación. | `SyncConflictsViewModel` y Screen resuelven sin sobrescritura ciega. |
| 17.7 | Auditar strict concurrency y rendimiento. | Tests paralelos y cancelación. | Sin warnings, carreras ni escapes de concurrencia estricta no aprobados. |
| 17.8 | Verificar reglas Firestore y Storage. | Usuario no autenticado, dueño incorrecto y payload inválido. | Acceso mínimo necesario. |
| 17.9 | Crear seed de desarrollo idempotente. | Dos ejecuciones producen el mismo dataset. | Sin datos reales o sensibles. |
| 17.10 | Ejecutar recorrido manual integral. | No es test UI automatizado. | Voz→borrador revisable y cliente → venta → stock → documento → informe por los flujos normales. |
| 17.11 | Probar reinicio en fronteras críticas. | Cola sync, conflictos, consentimiento, venta, stock, numeración y sesión de voz. | Recuperación documentada. |

## Resultado de fase

La evidencia identifica la versión y los recorridos probados. El cierre del primer corte permite evaluar su
candidato. El cierre integral de fase requiere también el resto de las subfases y recorridos de la aplicación integrada.

## Cierre obligatorio de cada subfase

Ejecutar las puertas especializadas de [DEVELOPMENT_GUIDE.md](../DEVELOPMENT_GUIDE.md).
