# 20.7 · Esperar una descarga activa y distinguir conflictos

24 de diciembre de 2026. Ampliación de demo sobre 4e5c5e1. PLU-112 y PLU-25
en curso. Base 3362/3362. Solo Debug-Develop con sesión autorizada de ensayo,
iOS 27, Swift 6 estricto. Conservar cambios locales de proyecto, esquema e InfoPlist.

- Recovery/Data y Domain. Distinguir en las dos comprobaciones coordinadas de
  la copia y la llave un conflicto explícito, una descarga iCloud en curso sin
  error y sin conflicto confirmado, y la indisponibilidad restante. El conflicto
  prevalece y para siempre el ciclo hasta una acción explícita. Si faltan señales
  de seguridad, mantener la pausa conservadora. Conservar las reglas de lectura.
  En exportación manual aplicar también la separación de carpetas de la automática
  antes de escribir la llave, incluidos directorios anidados en ambos sentidos.
- Recovery/Presentation. Solo para descarga inequívoca, el monitor automático
  permite dos nuevas comprobaciones en sus próximos ciclos normales en primer plano
  (30 s o reanudación), sin otra tarea, cambio de referencia ni duplicación por
  la espera. Después pausa explícita. Reiniciar el límite tras éxito, parada o
  reintento deliberado. Conservar el último comprobante y su hora. Respetar
  cancelación e identidad. Explicar espera, parada y conflicto en ES/EN, accesibles
  sin robar foco cada ciclo ni interrumpir trabajo manual. En ambos recorridos del
  receptor mantener la descarga manual y distinguir conflicto con instrucciones
  para preservar originales. No reintentar un conflicto de forma desatendida.
- Sin descargas forzadas, escritura sobre versiones, índice de vigencia, retención
  de permisos, datos reales, proveedor activado, restauración sobre el mostrador ni
  cambio de custodia. La lectura sigue en memoria. Esperar indefinidamente ocultaría
  una interrupción. Pausar ante cada descarga transitoria obliga a intervenir aunque
  el proveedor siga trabajando. La separación por rutas no demuestra custodia.
- Swift Testing RED/GREEN con señales inyectadas, ciclos sin espera real, éxito,
  agotamiento, parada, conflicto en ambas piezas y vías, conservación y carpetas.
  Xcode MCP para diagnóstico, compilación para pruebas en los dos esquemas, regresión
  Develop, previews Large, XXX Large y AX 5. PRE y POST independientes. Evidencia
  parcial ADR 0029, pruebas físicas y con proveedor pendientes antes de uso real.

Constitución, specs 05, 06, 17, 18 y 20. ADR 0002, 0011, 0018, 0021, 0022, 0025,
0029, 0030 y 0035. [Base](20-7-reconstruccion-automatica-propuesta.md).
Apple en Cupertino, [descarga](https://developer.apple.com/documentation/foundation/urlresourcevalues/ubiquitousitemisdownloading)
y [conflictos](https://developer.apple.com/documentation/foundation/urlresourcevalues/ubiquitousitemhasunresolvedconflicts).
