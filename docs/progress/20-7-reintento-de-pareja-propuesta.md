# 20.7 · Reintento de verificación y de lectura en el receptor

23 de diciembre de 2026. Ampliación local sobre `48329b9` en la rama de la PR 63.
PLU-112 y PLU-25 en curso. Base 3352/3352, Xcode MCP 27.3, iPad mini A17 Pro 27.2
simulado, Swift 6 estricto e iOS 27. Solo mostrador autenticado de Debug-Develop.
Conservar los cambios locales de proyecto, esquema e InfoPlist.

- Recovery/Data. Si se escribieron ambos archivos y la relectura falló, al reintentar
  en la misma ventana comprobar primero las carpetas y la pareja anterior verificada.
  Reabrir la pareja pendiente por identificador, huella y fecha, sin escribir otra
  si coincide con la imagen guardada actual. Examinar la pendiente antes de volver
  a escribir si el origen cambió. No acreditar vigencia por nombre, fecha o lectura
  parcial. Una sustitución o descarga pendiente interrumpe el ciclo. Mantener el
  último comprobante correcto. Recordar solo metadatos efímeros sin llave ni contenido.
  Detener revoca la operación. Sin borrar, sobrescribir, enumerar ni asumir que el
  archivo huérfano de una escritura parcial se puede completar. No guardar permisos.
- Recovery/Domain y Data. En la consulta por llave comunicar los ocho caracteres
  derivados del identificador de la llave de ensayo como pista para cotejo. No exponer
  nombres de archivo, rutas o secretos. Mantener autorización por sesión, apertura
  autenticada completa y reconstrucción aislada. El identificador corto no autoriza.
- Recovery/Presentation. Ante un fallo de descarga al consultar la carpeta, conservar
  su URL solo en memoria durante ese paso y ofrecer Reintentar en esta carpeta sin
  volver a buscarla. La acción conserva la llave, renueva el acceso acotado y repite
  todas las comprobaciones. Nunca repetir una escritura. Permitir elegir otra carpeta
  y cancelar. Evitar doble pulsación y descartar resultados tardíos y permisos revocados.
  Referencia provisional con deletreo y aviso, nombres de acción distintos, error y
  reintento antes del texto largo, foco, ES/EN y 44 pt. Conservar importación manual.
- Alternativas descartadas. Reescribir ante todo fallo multiplica las parejas externas.
  Elegir la más reciente o guardar una llave o un marcador entre sesiones requiere
  resolver confianza y custodia. No activar servicios ni reanudar ventas.

Swift Testing RED/GREEN con bloqueo tras escritura, cambios de origen, sustitución,
doble reintento, denegación, cancelación, cambio de carpeta y referencia independiente
del nombre. Ensayo de dos simuladores si es viable, sin datos reales, con señal
inyectada y directorios privados temporales del Mac. Retirar instrumentos y archivos.
Xcode MCP para ambas compilaciones de pruebas, diagnósticos y regresión Develop.
Previews Large, XXX Large y AX 5. Registrar límites en PLU-25 y la matriz. PRE y POST.

Constitución, specs 05, 06, 17, 18 y 20. ADR 0002, 0011, 0018, 0021, 0022, 0025,
0029, 0030 y 0035. [Base](20-7-comprobacion-inmediata-propuesta.md).
Apple en Cupertino, [directorios](https://developer.apple.com/documentation/uikit/providing-access-to-directories),
[acceso](https://developer.apple.com/documentation/foundation/url/startaccessingsecurityscopedresource()),
[liberación](https://developer.apple.com/documentation/foundation/url/stopaccessingsecurityscopedresource())
y [versión local](https://developer.apple.com/documentation/foundation/urlubiquitousitemdownloadingstatus/current).
