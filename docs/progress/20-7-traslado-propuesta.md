# 20.7 · Traslado cifrado desde Inventario

19 de diciembre. Jesús pide avanzar en copias fuera del iPad, restauración en otro equipo y
accesibilidad. Fran descarta cualquier categoría fija. Se actualiza el guion y el alcance de
20.3, sin migrar, quitar categorías ni decidir si una referencia admite varios grupos.
Main 4552837, 210 entradas locales conservadas. PLU-112 y PLU-25 In Progress en lectura.
Develop, iOS 27, SDK y Xcode 27.3, Swift 6 estricto. Última regresión 3326/3326. Sin cierre.

## Alcance del ensayo

- Solo en la ruta autenticada de mostrador sintético Debug-Develop existente. Respetar ADR 0030.
  La aplicación en memoria se reinicia como siempre. El usuario puede guardar expresamente
  una copia cifrada en Archivos y, en un segundo paso voluntario, la llave de prueba en una
  ubicación independiente y protegida. Explicar antes que es un secreto, que no debe compartirla
  ni guardarla con la copia y que un destino local no protege ante la pérdida. No persistir claves
  en la app, repositorio, parámetros, logs, portapapeles ni mostrar valores secretos. No automatizar
  proveedores ni enviar archivos. No considerar el éxito de un selector como prueba de réplica externa.
  Seleccionar dos carpetas explícitas con el selector de Archivos, coordinar escrituras
  sin sobrescribir y rechazar la misma ubicación. Dos carpetas diferentes pueden compartir
  proveedor. No persistir los permisos. Cancelar tras el primer paso deja un archivo incompleto
  sin llave. Probar reintento de la llave del mismo punto y cambio de sesión durante la selección.
  El operador debe separar destinos y comprobar la lectura en otro dispositivo. Archivos y proveedores
  pueden cachear o sincronizar los elementos. Solo datos y llaves desechables del ensayo.
- Features/Recovery. Ampliar el punto existente con una capacidad de exportar por partes su mismo
  cifrado AES-GCM y una credencial Codable de ensayo independiente (versión, UUID y clave aleatoria de
  ese punto). Sin UID ni datos de negocio en claro. Usar nombres únicos sin información personal.
  La fecha de captura se protege con el contenido lógico. Nunca convertir una imagen de disco en
  un documento externo. Acotar datos antes de decodificar. Comprobar formato, coincidencia por
  autenticación, identidad exacta aportada por la sesión, revisión y cancelación. El control
  elegido debe proceder de una fuente de confianza independiente. Este par sintético no certifica
  origen ni actualidad si se sustituyen ambos archivos. No confundirlo con una identidad o un
  permiso para reclamar el almacén, ni dar por vigente la pareja más reciente por su nombre.
- Importación manual en una sesión nueva aun sin copia de ventana. Seleccionar copia y después
  llave por separado, con lectura coordinada y acotada de archivos normales en Data fuera de
  MainActor, liberando acceso y descartando el material transitorio en éxito, fallo o cancelación.
  Recuperar en un contenedor nuevo y vacío en memoria, comprobar relectura completa y mostrar
  fecha y conciliación del destino solo para consulta. Conservar punto y mostrador vigentes.
  Ningún cambio de almacén activo, cobro, reserva, render ni subida. Sin abrir PDF importado.
- ViewModel y panel accesible con nombre, fase, error y reintento, cancelación, anuncios, foco,
  Dynamic Type, controles de 44 pt y textos ES/EN. App inyecta la capacidad. Evitar la repetición
  de operaciones y resultados tras cerrar o cambiar de sesión. Sin cambios en producción, esquema,
  dependencias o motores. Reversible retirando opciones y adaptadores del ensayo.
- Se descartan clave y copia juntas, código fijo en el binario, exportación de SQLite en caliente,
  copia única local y adopción de un almacén externo. Un diseño de custodia real, proveedor,
  política de retención, punto vigente, acreditación y reanudación operativa requiere acuerdo y
  aprobación aparte. Jesús es una posibilidad pendiente. Sin seleccionar proveedor real por Fran.

## Validación

TDD con Swift Testing. Reapertura desde archivos independientes con una segunda composición,
dos interrupciones de facturación y sus PDF, datos cambiados desde la captura, identidad,
archivos truncados, sobredimensionados o cruzados, formatos, cancelación, cierre tardío y
conservación de trabajo. Intentar traspaso entre iPad simulados mediante directorios privados
de pruebas fuera de ambos y retirarlos al terminar. Xcode MCP para diagnóstico, build para pruebas
de ambos esquemas, regresión Develop, previews Large, XXX Large y AX 5, recorrido sin proveedor
real, matriz parcial PLU-25 y revisión PRE y POST independientes. Sin uso de datos del salón.

Constitución, specs 05, 06, 17, 18 y 20, ADR 0002, 0011, 0018, 0021, 0022, 0025, 0029, 0030 y 0035.
[Ensayo anterior](20-6-ensayo-recuperacion.md). API comprobadas en Xcode y Cupertino.
Apple [acceso a carpetas](https://developer.apple.com/documentation/uikit/providing-access-to-directories),
[importación](https://developer.apple.com/documentation/swiftui/view/fileimporter(ispresented:allowedcontenttypes:allowsmultipleselection:oncompletion:oncancellation:)),
[coordinar lecturas](https://developer.apple.com/documentation/foundation/nsfilecoordinator),
[acceso de ámbito limitado](https://developer.apple.com/documentation/foundation/url/startaccessingsecurityscopedresource()),
[AES-GCM](https://developer.apple.com/documentation/cryptokit/aes/gcm).

## Ajuste tras revisión

Se conserva la fecha y el contenido del punto elegido. Cada exportación vuelve a cifrarlo con
una llave y un UUID independientes, incluso si se intercambian las carpetas o se abandonó un
intento anterior. Reintentar el segundo paso mantiene la pareja en curso. Así una llave anterior
no recupera una copia incompleta del mismo punto. La referencia aleatoria de ocho caracteres
al inicio de ambos nombres solo facilita la selección. Se muestra si se reconoce el formato
original y nunca sustituye a la verificación de la pareja. Se mantiene la escritura sin sobrescribir.
