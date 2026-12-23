# 20.7 · Copias automáticas de ensayo y cotejo al restaurar

23 de diciembre de 2026. Continuación autorizada por Jesús en la rama de la PR 63, c1fde6c.
PLU-112 y PLU-25 en curso. Se conservan sin tocar los tres cambios locales de configuración.
Última suite Develop 3333/3333. Xcode MCP 27.3, Swift 6 estricto, destino de la app iOS 27.
Solo en Debug-Develop y mostrador sintético autenticado. Sin entregar, cerrar ni activar servicios.

## Objetivo y límites

- Activación voluntaria en Copias de seguridad. Elegir dos carpetas de ensayo distintas y advertir
  antes de activarlo del secreto de prueba en claro y de la posible sincronización por el proveedor.
  URLs solo en memoria de la ventana. Acceso acotado y liberado en Data. Comprobar misma carpeta
  y conservar la identidad de ambas entre ciclos. No enviar a la nube ni guardar marcadores.
- La tarea de la ventana activa comprueba al activar, al volver a primer plano y cada 30 segundos
  tras la comprobación anterior. Intervalo de ensayo. Detener o salir de la sesión cancela, impide
  resultados tardíos y descarta destinos. No depender de avisos de fondo, de tareas remotas o de
  un cierre limpio. Se descarta modificar cada escritor por separado y mezclar copias manuales.
- Recovery/Data lee el estado lógico guardado. Si la pareja anterior es legible y el contenido
  coincide, no crear otra. Si cambia, validar estabilidad, cifrar con llave y UUID nuevos y escribir
  sin sobrescribir. Comprobar acceso y cancelación entre esperas. Reabrir ambos archivos, verificar
  fecha y contenido completo antes de anunciar éxito. Conservar anteriores sin borrado ni rotación.
  Fallo de lectura, escritura, separación o verificación pausa el ciclo y ofrece reintento o salir.
  Un archivo aislado puede permanecer al interrumpir. No equivale a una pareja verificada.
- Mostrar fecha y referencia breve de la última automática verificada. Al restaurar en otra sesión
  ofrecer referencia derivada del punto autenticado para cotejo independiente y fecha. No confiar
  en el nombre ni afirmar vigencia, procedencia o réplica externa. Mantener compatibilidad manual,
  reconstrucción en contenedor nuevo y solo consulta. Nunca reanudar, reemplazar el almacén, emitir
  o reclamar identidad con una llave. Proveedor, custodia, conservación y autorización reales abiertos.
- App compone el servicio y vincula la tarea a la ventana. Presentation posee estado y reintento,
  sin SwiftData. Texto ES/EN, foco, error recuperable, estados sin color, botones grandes, reducir
  deuda del cierre con acción de texto accesible. Conservar acceso manual. Sin dependencias ni
  cambios de esquema, Firebase, Production o Release.

## Verificación

Swift Testing RED/GREEN con cambios, sin cambios, carpetas iguales o sustituidas, pareja incompleta,
interrupción, reintento, fin de autorización, importación en otra composición sin tocar el original.
Intentar traslado sintético entre Air y mini simulados con adaptador real y archivos de prueba fuera
de ambos. Xcode MCP, ambos builds de pruebas, suite Develop y previews Large, XXX Large y AX 5.
Evidencia parcial en la matriz 20.7. Ayudas físicas e Inspector pendientes de PLU-25.
PRE y POST independientes. Constitución, specs 05, 06, 17, 18 y 20, ADR 0002, 0011, 0018, 0021,
0022, 0025, 0029, 0030 y 0035. [Traslado manual](20-7-traslado-propuesta.md).
Apple en Cupertino y Xcode, [escena](https://developer.apple.com/documentation/swiftui/scenephase),
[acceso a carpetas](https://developer.apple.com/documentation/uikit/providing-access-to-directories)
y [permisos de URL](https://developer.apple.com/documentation/foundation/url/startaccessingsecurityscopedresource()).
