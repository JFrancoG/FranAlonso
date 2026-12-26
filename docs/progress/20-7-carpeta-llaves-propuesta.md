# 20.7 · Subida del comprobante y búsqueda de llave por carpeta

24 de diciembre de 2026. Ampliación local sobre f10513e, PR 63. PLU-112 y PLU-25
en curso. Base Develop 3408/3408, Swift 6 estricto, iOS 27 y Xcode MCP. Solo
mostrador de Debug-Develop autorizado con datos inventados. Fuera los tres cambios
locales del proyecto, esquema e InfoPlist.

- Riesgos. Si se pierde el iPad, el comprobante leído localmente puede no haber
  llegado al destino. Entre muchos archivos es fácil elegir una llave equivocada.
  No asumir que una señal de subida acredita disponibilidad remota. Descartados
  seleccionar por fecha, mezclar ubicaciones, listar un directorio con llaves
  o pedir que se memorice o transcriba un código.
- Origen. Recovery/Data y Domain transmiten la señal de subida del comprobante
  automático al leer y cotejar su contenido, también sin cambios. Mantener la
  decisión de pausar por lectura no fiable o conflicto. Distinguir subida pendiente,
  declarada, sin señal o con error. No disparar subidas. Soltar el estado al
  desactivar, cambiar de carpeta, fallar o revocar. Presentation muestra el estado
  junto a la confirmación local y lo incluye en el aviso de baja prioridad sin
  duplicarlo en cada ciclo ni interrumpir una consulta.
- Destino. En el paso dos de Restaurar con comprobante mantener la elección de
  archivo como predeterminada. Ofrecer elegir explícitamente la carpeta protegida
  de llaves. Formar solo el nombre Key-DEMO de la referencia derivada del UUID
  decodificado. Reutilizar lectura limitada y coordinada, rechazo de enlaces,
  controles de descarga, conflicto y titular, cotejo del identificador completo,
  de la huella de la copia y apertura autenticada. Retener temporalmente la
  selección y la identidad de la carpeta, sin secreto ni bookmark. Volver a solicitar el
  permiso de carpeta y verificar identidad y bytes de la llave al reunir la copia,
  también tras reintento. Si cambian las selecciones previas volver al comprobante.
  Si el nombre cambió permitir elegir archivo expresamente. Sin acceso por
  listado, elección implícita de carpeta ni modificación del inventario.
- CounterBackupScreen y ViewModels. Botones, paso, foco y avisos específicos en
  ES/EN, AX 5, objetivo de 44 pt. Conservar otras vías, cancelación, parada,
  programación, archivos, permisos temporales y separación de ventanas.
- Swift Testing RED/GREEN con señales inyectadas, carpetas sustituidas, elección
  errónea, conflicto, descarga, reintento, denegación y archivo renombrado.
  Ensayo en dos iPad simulados y tres carpetas del Mac cerrando antes el origen.
  Xcode MCP, dos builds para pruebas, diagnósticos, suites afectadas, Develop
  completo, previews Large, XXX Large y AX 5. POST técnico y accesible para
  demo parcial. PLU-25 antes del candidato real. Sin nuevas dependencias, cambios
  de custodia, proveedor real, recuperación operativa, activación ni entrega.

Constitución, specs 05, 06, 17, 18 y 20, ADR 0002, 0011, 0018, 0021, 0022, 0025,
0029, 0030 y 0035. [Base](20-7-comprobantes-automaticos-propuesta.md) y
[límites del control](20-6-ensayo-recuperacion.md). Contratos existentes de Apple
sobre [señal de subida](https://developer.apple.com/documentation/foundation/urlresourcevalues/ubiquitousitemisuploaded),
[coordinación](https://developer.apple.com/documentation/foundation/nsfilecoordinator)
y [acceso a carpetas](https://developer.apple.com/documentation/uikit/providing-access-to-directories).
