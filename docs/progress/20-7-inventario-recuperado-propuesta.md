# 20.7 · Trabajar con inventario recuperado sin sustituir el mostrador

24 de diciembre de 2026. Base 05d1f64, 3428 pruebas Develop. PLU-112 y PLU-25
en curso. Swift 6, iOS 27, Xcode MCP. Fuera los tres cambios previos de
proyecto, esquema e InfoPlist. Solo Debug-Develop con sesión sintética autorizada.

- Entrada explícita tras verificar comprobante y ambas carpetas independientes,
  incluso si la instalación recién creada tiene otros datos. No desde archivos
  sueltos, revisión anterior conocida o ciclo existente. Advertir antes de entrar
  que la práctica dura en memoria, las carpetas recibirán parejas nuevas con
  llave de ensayo sin cifrar y hay que guardar aparte el comprobante actualizado.
- Recovery/Data reutiliza el destino SwiftData vacío de la reconstrucción
  verificada y los permisos temporales. Acotar el acceso al titular y ventana.
  Recovery/Domain expone únicamente capacidades para cotejar, continuar las
  copias y registrar el fin de una unidad con el ajuste canónico del libro de
  stock. Sin propagar contenedor, rutas ni secretos a la vista. Al abrir,
  el ciclo de reanudación existente vuelve a autenticar comprobante, carpetas,
  llave y copia y compara todo el destino antes de permitir trabajar, sin
  escritura inicial. Ante sustitución o denegación, impedir ajustes.
- Recovery/Presentation en CounterBackupScreen y modelos. Mostrar origen,
  existencias y resultado. Confirmar producto y cantidad antes de descontar
  una unidad disponible solo en el almacén reconstruido. Sin doble envío.
  Solicitar comprobación automática tras el cambio. Diferenciar pendiente y
  verificado, ofrecer reintento y exportar el nuevo comprobante. Mantener el
  monitor de escena de App, evitar ciclos simultáneos. Salir de la práctica
  con descarte explícito y revocación del ciclo. Foco en cambios de contexto,
  controles y avisos ES/EN escalables, incluyendo errores y cancelación.
- Se descarta reemplazar el almacén, habilitar cobros o navegar al mostrador
  completo por riesgo de pérdida o doble emisión. La consulta sola impide
  ensayar continuidad. Sin persistir permisos, alterar esquema, dependencias,
  activación remota, datos reales, cambios de Git o cierre de fase.
- Swift Testing RED/GREEN con otra composición limpia, cambio aislado, control
  de acceso, sustitución, cancelación, comprobante nuevo y tercera apertura.
  Ensayo en simuladores distintos con carpetas temporales del Mac. Xcode MCP
  para diagnósticos, previews Large, XXX Large y AX5, builds y regresión.
  Auditorías POST de demo parcial. PLU-25 antes del primer candidato real.

Constitución, specs 05, 06, 17, 18 y 20. ADR 0002, 0011, 0018, 0021, 0022, 0025,
0029, 0030 y 0035. Mismos contratos y fuentes de [reanudación](20-7-reanudar-propuesta.md)
y [carpetas](20-7-carpeta-llaves-propuesta.md). PrepareStockAdjustmentUseCase,
StockLocalDataSource.append y CounterBackupSnapshot.restore son las autoridades
locales. Sin API nueva de Apple.
