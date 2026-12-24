# 20.7 · Reanudar desde un comprobante tras abrir la demo

24 de diciembre de 2026. Sobre 65d06cf de la PR 63. PLU-112 y PLU-25 en curso.
Swift 6 estricto, iOS 27, Xcode MCP 27.3. Base 3415/3415. Solo mostrador
sintético autorizado Debug-Develop. Fuera los ajustes de proyecto, esquema e InfoPlist.

- Al consultar mediante comprobante y las dos carpetas, ofrecer reanudar las
  copias desde esa versión. Distinguir si el contenido lógico completo de la
  copia y el mostrador coincide. Una diferencia, un error de lectura o una
  consulta solo por archivo nunca autoriza reanudar. Mantener la consulta sin
  alterar el mostrador aunque sea distinta. No ofrecerlo si ya hay ciclo, si se
  conoce una consulta posterior en la ventana o si se solapan las carpetas.
- Acción explícita tras advertir que se usarán ambas carpetas para futuras
  escrituras, llave de ensayo sin cifrar, comprobantes opcionales por configurar
  de nuevo y que la fecha no acredita la última versión. Evitar el salto
  automático al abrir la app. No guardar permisos, rutas, contenidos ni secretos.
  Rechazados guardar marcadores, buscar por fecha o adoptar el inventario ajeno.
- Recovery/Data, Domain y Presentation. Asociar la selección a la consulta.
  Conservar en memoria solo los permisos temporales y referencias necesarias.
  Al solicitar reanudación, el primer ciclo relee y verifica las carpetas, la
  copia cifrada, el comprobante, la llave y el titular. Cotejar el contenido
  íntegro y reconstruir de forma aislada antes de confirmar. Este ciclo solo
  puede adoptar la pareja existente sin escribir. Ante fallo o diferencia,
  pausar sin crear copias ni cambiar a un ciclo nuevo al reintentar. Permitir
  detener. Mantener autorización, cancelación, exclusión y relecturas en
  cada ciclo. Solo después de confirmar, los cambios futuros crean pareja nueva.
- CounterBackupScreen y modelos. Guía visible al volver, estado y acciones ES/EN,
  foco en el resultado, error y reintento operables con texto aumentado. Sin
  dependencias, cambio de esquema, acceso live, activación automática en segundo
  plano ni recuperación operativa. ADR 0030 recrea el mostrador en cada arranque.
- Swift Testing RED/GREEN con sesiones independientes, sin duplicados al
  reanudar, divergencia incluso al pulsar tarde, sustitución y revocación.
  Ensayar con invocaciones separadas en el mismo simulador y en otro, carpetas
  privadas de ensayo en el Mac. Diagnósticos, dos builds, selección y suite
  Develop mediante Xcode MCP. Previews Large, XXX Large y AX 5. POST de demo
  parcial, PLU-25 antes del primer candidato. Sin entrega ni cierre de fase.

Constitución, specs 05, 06, 17, 18 y 20, ADR 0002, 0011, 0018, 0021, 0022, 0025,
0029, 0030 y 0035. Reutiliza [acceso y coordinación de carpetas](20-7-carpeta-llaves-propuesta.md)
y [ciclo por ventana](20-7-automaticas-propuesta.md), con las mismas APIs de Apple.
