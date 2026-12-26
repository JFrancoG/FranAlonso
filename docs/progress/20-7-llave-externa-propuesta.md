# 20.7 · Distinguir la salida de la llave y consultar una copia renombrada

24 de diciembre de 2026. Ampliación local sobre 6d366f0, PR 63. PLU-112 y PLU-25
en curso según Linear. Base Develop 3382/3382, Swift 6 estricto, iOS 27 y Xcode MCP.
Solo mostrador de ensayo con sesión autorizada de Debug-Develop. Se mantienen los
cambios ajenos de proyecto, esquema e InfoPlist.

- Recovery/Data y Domain. Consultar los metadatos de subida de la llave de ensayo
  en la segunda lectura coordinada que ya se hace al comprobar la copia automática.
  Exponer ambos estados por separado tras verificar la pareja. Refrescarlos incluso
  sin cambios, sin guardar secretos ni volver a escribir. Una señal de iCloud solo
  indica que hay datos. No garantiza versión, custodia, independencia ni recuperación.
  No sugerir subir la llave en claro. No crear transferencias, permisos persistentes
  ni listas de archivos. Mantener el último comprobante ante error.
- En la consulta por llave, ofrecer una vía de archivo individual en el segundo
  paso si el proveedor renombró la copia o no permite elegir carpetas. Conservar
  búsqueda por carpeta y consulta manual. Selección explícita de un solo archivo,
  sin inferir su identidad del nombre. Reutilizar límites, coordinación, descarga,
  relectura y huella de la llave, titular, autenticación de la copia y reconstrucción
  aislada. Permitir volver a carpeta, sin conservar reintentos de otra modalidad.
  Respetar cancelación, revocación y rechazo de resultados tardíos.
- Presentation. Acciones nativas, indicación de paso y errores específicos, foco
  al cambiar de modalidad, avisos de copia y llave separados visualmente y en un
  único anuncio de baja prioridad al cambiar el estado, diferido si hay otra tarea.
  ES/EN, AX 5, 44 pt. Sin recomendar depositar ambos archivos en el mismo sitio.
- Swift Testing RED/GREEN con estados dispares, cambio solo de la llave, reintento,
  archivo renombrado, falso, cambio de llave y sesión revocada. Ensayo en dos iPad
  simulados con datos ficticios y carpetas privadas temporales del Mac. Xcode MCP
  para diagnósticos, dos builds para pruebas, suites afectadas, Develop completo
  y previews Large, XXX Large y AX 5. POST técnico y accesible. Matriz y guía.
  PLU-25 antes del candidato real. Sin cambio de formato, producción o entrega.

Constitución, specs 05, 06, 17, 18 y 20. ADR 0002, 0011, 0018, 0021, 0022, 0025,
0029, 0030 y 0035. [Base](20-7-relectura-propuesta.md) y [señales de
Foundation](20-7-verificacion-externa-propuesta.md). SDK NSURL.h y Apple
[estado de subida](https://developer.apple.com/documentation/foundation/urlresourcevalues/ubiquitousitemisuploaded)
y [coordinación](https://developer.apple.com/documentation/foundation/nsfilecoordinator).
