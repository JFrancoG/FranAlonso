# 20.6 · Propuesta de ensayo local de recuperación

Jesús pide avanzar mientras Fran responde. En main 4552837, con cambios locales anteriores conservados.
Linear consultado en lectura, PLU-112 en curso, sin tarea 20.6 localizada entre 108 del proyecto.
Develop, Xcode MCP 27.3, Swift 6 estricto, target 27.0, simulador de iPad Air M4 de 11 pulgadas 27.2.
Última suite 20.5 con 3266/3266 tras fallos intermitentes en StockSyncDurabilityTests y
SaleClosureDurabilityTests. Ambos esquemas compilaban con dos avisos previos del extractor de AppIntents.

## Alcance autorizado de verificación

- Solo Swift Testing en FranAlonsoTests y documentación. Reproducir la intermitencia de las dos suites de disco.
  Ambas exigen liberación inmediata del ModelContainer. Introducir una comprobación compartida en MainActor
  con referencia débil, cancelación, cesión cooperativa y plazo acotado antes de reabrir. Un contenedor retenido
  debe seguir fallando, sin omitir aserciones de negocio ni dormir, serializar suites o reintentar operaciones.
  No atribuir el fallo a una causa interna de SwiftData. Verificar el límite con un propietario fuerte deliberado.
- Integrar el [caso de mostrador](20-1-counter-workflow.md) en una prueba de recuperación sintética con
  almacenes temporales únicos, esquema completo y plan de migración de la app. Abrir contenedores nuevos tras
  cada frontera relevante. Comprobar movimientos repetidos, pago con stock atómico, caída antes del commit,
  reintento, solicitud de documento conservada, reserva de factura con respuesta perdida, PDF real de muestra,
  cierre y subida pendiente. Reanudar explícitamente con el motor existente. Releer los originales desde
  Historial. Conciliar identidades y pendientes, catálogo, saldos 2 → 6 → 5 → 4 → 2, importes 39,70 y 31,00,
  dos series, dos PDFs idénticos a los aceptados y cero clientes. Usar dobles de autoridad y almacenamiento.
- Ensayar en otra ruta aislada la reapertura de una copia de **todo el directorio temporal sintético**
  tras liberar los contenedores y sin escritores. Verificar ausencia, corrupción o lectura incoherente
  sin tratar esos casos como instalación vacía. Probar el adaptador de autorización con Keychain simulado
  y el inspector real. Denegar a otra identidad y sin vínculo aun al titular sobre datos presentes.
  Para el caso positivo, simular por separado el vínculo ya existente y verificado del titular de origen.
  No crear vínculos sobre copias ni escribir en Keychain. No inferir un propietario a partir del contenido.
  Destruir solo las carpetas temporales creadas por la prueba. No copiar datos reales.
- Documentar el ensayo, el último punto recuperable, pasos y límites pendientes en Progress, fase 20,
  plan y spec. Sin cambios UI. Validar RED/GREEN y regresión con Xcode MCP, suite Develop completa,
  ambos esquemas para pruebas, diagnósticos, estilo, gobernanza y POST técnico.

## Límites, alternativas y fuentes

Una comprobación solo en memoria ocultaría errores de reapertura. Eliminar las comprobaciones débiles
perdería evidencia sobre la independencia entre aperturas. Un snapshot de ensayo en disco permite
comprobar el resultado, sin convertir la copia de archivos en un protocolo de backup. No se garantiza
que liberar una referencia equivalga a cerrar todos los recursos del sistema o a simular la muerte del proceso.
Un exportador o una recuperación de identidad real requieren acordar custodia, cifrado, alcance, antigüedad
admisible y autoridad. Sin cambios de app, arquitectura, esquema, migración, dependencias, servicios,
distribución, estado de Linear, entregas Git ni inicio de 20.7. Reversible retirando solo estos tests,
ajustes de comprobación y notas. Si aparece un defecto de producción, aislarlo y acotar su cambio aparte.

[20.6](../specs/20_stock_first_roadmap.md), [17](../specs/17_sync_integration_hardening.md), 05, 06, 12 y 13,
ADR 0002, 0003, 0008, 0011, 0018, 0021, 0033–0035. Contratos reales en StockLocalDataSource,
SaleLocalDataSource, MaterializeBillingDocumentUseCase, ReadSaleDocumentUseCase, SwiftDataStorePristineDataSource
y KeychainLocalPrincipalDataSource. Apple [ModelContainer](https://developer.apple.com/documentation/swiftdata/modelcontainer)
y [Task.yield()](https://developer.apple.com/documentation/swift/task/yield()) consultados con Cupertino y Xcode.
La cesión permite otro trabajo, sin prometer liberación. La prueba exige observar la condición.
