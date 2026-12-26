# 20.7 · Comprobar la reconstrucción y reconocer una consulta anterior

24 de diciembre de 2026. Ampliación local sobre `1da8022` de la PR 63. PLU-112
y PLU-25 en curso. Base 3357/3357. Xcode MCP, iOS 27, Swift 6 estricto.
Solo mostrador de Debug-Develop con sesión y datos de ensayo. Mantener intactos
los tres cambios locales de proyecto, esquema e InfoPlist.

- Recovery/Data. Antes de acreditar una pareja automática nueva o pendiente,
  reconstruir la imagen reabierta en una base SwiftData efímera y vacía mediante
  la misma operación que utiliza el receptor. Volver a leer y comparar la imagen
  íntegra. Comprobar autorización, cancelación, parada y estabilidad del origen.
  Si el ensayo falla conservar la última referencia válida y permitir reintentar
  con los mismos archivos. Seguir releyendo ambos archivos en cada ciclo pero
  evitar recrear la base cada 30 segundos si la pareja ya se verificó y no cambió.
  Sin retener el contenedor, la llave ni el contenido entre comprobaciones.
- Recovery/Domain y Presentation. Diferenciar el fallo de reconstrucción de una
  descarga pendiente, con instrucciones para conservar los originales. Explicar
  el alcance local del ensayo correcto sin prometer subida ni recuperación externa.
  Al consultar por cualquiera de las dos vías, advertir en el encabezado si ya
  se consultó en esta ventana una copia de fecha posterior. Recordar solo la mayor
  fecha de una reconstrucción externa correcta, en memoria, durante la vida del
  modelo autorizado. Ignorar errores, selección y nombre de archivo. No confundir
  el reloj con un índice de confianza, impedir consultar versiones históricas ni
  elegir por el usuario. Orden de lectura, foco, ES/EN, AX 5 y controles de 44 pt.
- Se descarta aceptar solo el descifrado porque no ejercita la persistencia.
  Restaurar sobre el inventario activo o elegir una versión por su fecha requiere
  resolver antes titular, vigencia, custodia, conservación y conciliación. No se
  habilitan servicios, proveedores, permisos persistentes ni producción.

Swift Testing RED/GREEN con fallo al reconstruir, destino ocupado, reintento,
conservación de pareja previa, ciclos sin cambios, revocación y orden de lecturas
en ambas vías. Ensayo de dos simuladores con archivos privados del Mac si es viable,
sin datos reales. Xcode MCP para diagnóstico, pruebas afectadas y regresión Develop,
compilación para pruebas en los dos esquemas y previews Large, XXX Large y AX 5.
PRE y POST independientes. Evidencia y deuda física en PLU-25 antes del candidato.

Constitución, specs 05, 06, 17, 18 y 20. ADR 0002, 0011, 0018, 0021, 0022, 0025,
0029, 0030 y 0035. [Base](20-7-reintento-de-pareja-propuesta.md).
Apple en Cupertino, [almacenamiento en memoria](https://developer.apple.com/documentation/swiftdata/modelconfiguration/isstoredinmemoryonly)
y [foco accesible](https://developer.apple.com/documentation/swiftui/view/accessibilityfocused(_:)).
