# 20.7 · Volver a comprobar la primera selección al reunir la pareja

24 de diciembre de 2026. Ampliación local sobre 0c1e26c de la PR 63. PLU-112
y PLU-25 en curso. Base 3373/3373. Xcode MCP, Swift 6 estricto e iOS 27.
Solo mostrador de Debug-Develop con sesión autorizada de ensayo. Mantener intactos
los tres cambios locales de proyecto, esquema e InfoPlist.

- Recovery/Data. La consulta conserva hoy los bytes de la copia o la llave ya
  abierta mientras alguien elige el segundo elemento. Si el primer archivo cambia
  o deja de estar disponible, la copia en memoria permite terminar con datos antiguos.
  Entre pasos conservar solo URL efímera sin permiso abierto, huella de los bytes
  y, para buscar por llave, identificador del punto. Tras leer el segundo elemento,
  reabrir el primero con los controles de acceso, coordinación, tamaño, enlaces y
  descarga existentes. Comparar la huella completa y usar únicamente la nueva lectura.
  Repetir al reintentar en la carpeta. Mantener autenticación completa, autorización,
  cancelación y reconstrucción aislada. Sin elegir versiones ni persistir referencias.
- En cada verificación automática acotar la lectura de la copia con dos lecturas
  coordinadas de la llave pequeña. Exigir la misma huella y punto, verificar de nuevo
  la identidad del directorio y respetar los estados del proveedor. Interrumpir ante
  sustitución y conservar el último comprobante correcto. Sin duplicar el archivo
  grande ni volver a escribir una pareja pendiente por este motivo.
- Domain y Presentation. Si falla la relectura de la primera selección, volver al
  primer paso de esa vía con aviso y acción de selección correctos. Distinguir
  descarga, conflicto y archivo cambiado o inaccesible. Descartar referencia y
  reintento de carpeta caducados. Preservar el paso si falla solo el segundo archivo.
  En automática explicar el cambio de llave. Evitar competir por el foco entre el
  paso y el mensaje de recuperación. ES/EN, AX 5, botones nativos de 44 pt.
- Se descarta confiar en el nombre o la fecha. La preparación por lotes de
  NSFileCoordinator no concede exclusividad. Son comprobaciones puntuales, no
  una transacción entre proveedores ni prueba de vigencia global. Sin cambiar
  formato, producción, servicios, custodia, carpetas persistentes ni datos del salón.

Swift Testing RED/GREEN con pérdida y sustitución entre pasos, conflicto tardío,
reintento de carpeta, pausa y recuperación sin duplicar, cancelación y revocación.
Ensayo en dos simuladores con carpetas privadas temporales del Mac si es viable.
Diagnósticos, dos builds de pruebas, suite Develop y previews Large, XXX Large y
AX 5 por Xcode MCP. PRE y POST independientes. PLU-25 antes del candidato real.

Constitución, specs 05, 06, 17, 18 y 20. ADR 0002, 0011, 0018, 0021, 0022, 0025,
0029, 0030 y 0035. [Base](20-7-reintento-de-pareja-propuesta.md).
Apple en Cupertino y SDK, [coordinación](https://developer.apple.com/documentation/foundation/nsfilecoordinator),
[lotes](https://developer.apple.com/documentation/foundation/nsfilecoordinator/prepare(forreadingitemsat:options:writingitemsat:options:error:byaccessor:))
y [acceso de ámbito limitado](https://developer.apple.com/documentation/foundation/url/startaccessingsecurityscopedresource()).
