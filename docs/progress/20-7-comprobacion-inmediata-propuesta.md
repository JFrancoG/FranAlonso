# 20.7 · Comprobar antes de salir y detectar archivos de iCloud pendientes

23 de diciembre de 2026. Continuación de PLU-112 y PLU-25, ambas en curso, sobre
`1a708dc` en la rama de la PR 63. Xcode MCP 27.3, iPad mini A17 Pro 27.2 simulado,
iOS 27, Swift 6 estricto. Base 3346/3346, dos avisos de AppIntents por registro.
Se conservan los tres cambios locales ajenos. Solo la demo autenticada de Debug-Develop.

- En Recovery/Presentation permitir comprobar ahora la pareja automática sin esperar al
  siguiente ciclo. Reusar la tarea de escena de App, el mismo servicio, los permisos
  efímeros y la comprobación completa. No iniciar otra tarea ni interrumpir una escritura
  en curso. Ignorar dobles toques y resultados tardíos. Comprobar que la imagen sigue
  coincidiendo con el origen al terminar de releerla antes de publicar la verificación.
  Conservar la pareja anterior si falla. Mostrar por separado cuándo se comprobó en
  este iPad y cuándo se creó. La comprobación no inicia ni demuestra una subida.
- En Recovery/Data comprobar los metadatos de descarga dentro de la lectura coordinada
  de la copia y también de la llave, tanto al verificar como al restaurar por ambas vías.
  No aceptar indicios de conflicto, error o descarga incompleta o antigua de iCloud.
  Para un elemento identificado como iCloud exigir la versión local actual conocida.
  Los archivos ordinarios de otros proveedores siguen el circuito local autenticado.
  Domain comunica una incidencia recuperable. La pantalla orienta a revisar Archivos
  y reintentar sin seleccionar otra llave si el problema está en la copia. No resolver
  conflictos, forzar transferencias, elegir por fecha ni atribuir vigencia global.
- Mensajes ES/EN, nombres visibles, controles de 44 pt, foco, avisos sin repetición
  y sin depender del color. Revisar la lectura de la referencia. Sin nuevas dependencias,
  persistencia de permisos, datos reales, cambios de esquema, custodia, servicios ni entrega.
  La consulta sigue aislada. No sustituir el almacén, reclamar titularidad o reanudar ventas.

Swift Testing RED/GREEN. Sin cambios y con cambios, exclusión durante escritura, cancelación,
origen que cambia durante la relectura, señales ausentes, actuales, antiguas y contradictorias,
conflicto o error en ambas partes, reintento y revocación. Probar si es posible el salto
entre simuladores con datos sintéticos y directorios temporales privados del Mac, sin
traslado manual. Retirar instrumentación y archivos. Ambos builds para pruebas,
diagnósticos y regresión Develop con Xcode MCP. Previews Large, XXX Large y AX 5.
Conservar la matriz y PLU-25 para ayudas físicas. POST técnico y accesible.

Constitución, specs 05, 06, 17, 18 y 20, ADR 0002, 0011, 0018, 0021, 0022, 0025, 0029,
0030 y 0035. [Base](20-7-verificacion-externa-propuesta.md). Documentación Apple en Cupertino,
[actual conocida](https://developer.apple.com/documentation/foundation/urlubiquitousitemdownloadingstatus/current),
[descargada pero antigua](https://developer.apple.com/documentation/foundation/urlubiquitousitemdownloadingstatus/downloaded),
[pendiente](https://developer.apple.com/documentation/foundation/urlubiquitousitemdownloadingstatus/notdownloaded),
[error](https://developer.apple.com/documentation/foundation/urlresourcevalues/ubiquitousitemdownloadingerror)
y [conflicto](https://developer.apple.com/documentation/foundation/urlresourcevalues/ubiquitousitemhasunresolvedconflicts).
