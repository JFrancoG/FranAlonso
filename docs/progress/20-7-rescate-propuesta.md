# 20.7 · Rescatar un ajuste si dejan de funcionar las carpetas

24 de diciembre de 2026. Sobre e4947e8, PR 63, PLU-112 y PLU-25 en curso.
Base de 3434 pruebas. Swift 6 estricto, iOS 27, Xcode MCP 27.3. Fuera los
cambios previos de proyecto, esquema e InfoPlist. Solo mostrador de prueba
Debug-Develop con datos sintéticos en memoria y sesión autorizada.

- Si se pausa la copia tras descontar una unidad del inventario recuperado,
  ofrecer guardarla en tres carpetas nuevas. Seguir permitiendo reintentar
  en las anteriores. Sin rescate durante la apertura, sin un ajuste pendiente,
  durante una escritura, en el mostrador original o sin la autorización.
- Pedir por orden carpeta externa de copias, carpeta protegida de llaves
  y carpeta de comprobantes. Vincular cada selección a su identidad, separar
  las tres y rechazar solapamiento con carpetas de copia y llave del ciclo
  anterior, incluso si se intercambian. Conservar esa protección en rescates
  sucesivos. Antes de guardar, avisar de la llave de ensayo sin cifrar y
  confirmar el cambio de destinos. Cancelar permite volver al fallo anterior.
- Solo al confirmar, cambiar de ciclo en la misma ventana con los datos del
  almacén aislado, sin repetir el ajuste. Comprobar identidades y acceso antes
  de escribir. Nueva pareja sin sobrescribir nada, relectura y reconstrucción
  completa. Activar comprobante automático en la tercera carpeta para esta
  versión y las siguientes. Mantener la diferencia entre pareja verificada,
  fallo independiente del comprobante y estado de subida del proveedor.
  Conservar reintentos, cancelación, descarte explícito y bloqueo de ajustes
  hasta verificar la pareja. No prometer que una escritura parcial se borra.
- Recovery/Domain para las capacidades, Data para las selecciones y el ciclo,
  Presentation para los pasos y CounterBackupScreen. Foco en cada paso y en
  errores, ayuda de reintento, ES/EN y controles escalables. No reutilizar
  la fábrica del mostrador original ni cambiar de ubicación en silencio.
  El reintento solo es insuficiente ante un proveedor perdido. Se descartan
  guardar permisos o secretos, sustituir el almacén, mutar caja y activar nube.
- Swift Testing RED/GREEN con permisos revocados, cancelación, carpetas
  incompatibles o sustituidas, ciclo repetido y apertura desde otro entorno.
  Ensayo en procesos independientes con carpetas privadas del Mac, previews
  Large, XXX Large y AX 5, diagnósticos, ambos builds y regresión por Xcode MCP.
  POST de demo parcial según ADR 0029, sin cierre ni entrega Git.

Constitución, specs 05, 06, 09, 17, 18 y 20. ADR 0002, 0011, 0018, 0021,
0022, 0025, 0029, 0030 y 0035. Mismas API y fuentes del [acceso coordinado](20-7-carpeta-llaves-propuesta.md),
[ciclo](20-7-automaticas-propuesta.md) e [inventario recuperado](20-7-inventario-recuperado-propuesta.md).
CounterTransferFiles, CounterBackupSchedule y CounterInventoryPracticeViewModel.
