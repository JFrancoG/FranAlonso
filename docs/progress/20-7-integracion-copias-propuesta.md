# 20.7 · Crear y restaurar desde el mostrador de prueba

Jesús pide integrar copia, restauración y accesibilidad sin esperar la respuesta de Fran.
Que Jesús custodie la clave es una hipótesis pendiente. No dar por designado a ningún custodio.
Main 4552837, 204 entradas locales conservadas, última regresión Develop 3313/3313. PLU-112
y PLU-25 en curso, consulta en lectura. iOS 27, SDK 27.3, Swift 6 estricto. Sin cierre.

## Decisión acotada al ensayo

- App, nueva variante de la composición de demo existente de ADR 0030, solo Debug-Develop con
  argumento explícito `--franalonso-demo-counter`, mismas puertas de entorno, bundle y sesión.
  Cuatro secciones reales de mostrador, productos y servicios de ejemplo, sin fichas. Sin cambiar
  el perfil normal, los otros escenarios, el esquema, las credenciales ni la numeración real.
- Acceso a Copias desde Inventario solo en ese perfil autenticado. Un punto temporal por ventana
  y sesión protegida. En Features/Recovery, pantalla y ViewModel con crear, revisar fecha y
  alcance, confirmar sustitución, restaurar a un contenedor nuevo y ver el resultado leído
  de ese destino, incluidos saldos por producto y recuentos. La copia permanece al cerrar la hoja.
  Restaurar no reemplaza el mostrador ni escribe sobre él. Diferenciar la vista del resultado,
  la copia anterior y cualquier error. El resultado es de consulta. Informar en la interfaz de
  la caducidad. Invalidar al perder autorización, descartar resultados tardíos y evitar duplicación.
- No hay autoridad de custodia. El ensayo conserva clave aleatoria de 256 bits y punto independientes
  del cifrado solo en memoria de la sesión. Sin exponer secretos, exportación irreversible ni rutas
  de importación sin autorización. No diseñar un formato de llave, custodio, servidor ni distribución.
  La futura entrega fuera del iPad requiere resolver estas decisiones y la verificación independiente
  de titular y último punto. La demo no sustituye al ensayo previo de traspaso entre simuladores.
- La demo usa SwiftData en memoria. No hay un archivo en reposo que copiar. Tras el PRE se exigen dos lecturas
  independientes, en contextos nuevos y orden estable antes y después de sellar. Los actores de venta
  y documento pueden escribir durante el proceso. Rechazar cualquier diferencia sin sustituir el punto
  anterior. Probar escritura intercalada determinista. No equivale a aislamiento transaccional live.
  Imagen lógica Codable en Data de productos, servicios, grupos, movimientos, ventas sin ficha,
  entregas con PDF y operaciones locales pendientes de esos flujos. No aceptar datos de clientes,
  documentos ajenos o datos ajenos al perfil. Sin copiar SQL ni presumir coherencia de un store live.
  Cifrado y serialización fuera de MainActor, con cancelación y tope de tamaño del ensayo. Reutilizar
  AES-GCM de ProtectedCounterBackup, separando el contexto autenticado del de la imagen física ya
  probada para impedir confusión de formatos. Mantener el contrato de disco. En la restauración,
  abrir y reconstruir con modelos existentes en un SwiftData nuevo, comprobar igualdad de la relectura
  antes de mostrar resultados. Ninguna repetición de pago, reserva, render ni subida.
- App compone el servicio con la identidad protegida actual y comprobación de la sesión antes y
  después de operaciones asíncronas. La vista solo consume estado y envía intenciones. No pasa
  contenedores ni modelos vivos al ViewModel de la pantalla ni a través de actores.
- Se descarta manipular en caliente el almacén, exportar una clave junto con los datos, confiar en
  un UID leído del archivo o activar recuperación sobre un almacén ocupado. Una integración de
  custodia real, copia durable o sustitución del almacén requerirá su diseño y autorización.
  Reversión quitando perfil y capacidad de prueba sin tocar datos ni migrar.

## Comprobaciones

Swift Testing primero. Puertas inválidas y aislamiento, cambios de sesión, flujo real desde composición,
restauración tras cambiar saldo, operaciones y documentos del ensayo de 20.6, cancelación, errores,
reemplazo y reintento. Textos ES/EN, nombres, foco, avisos y controles de 44 pt, variantes Large,
XXX Large y AX 5, recorrido en simulador y matriz de entrada con PLU-25. Xcode MCP para diagnóstico,
build de ambos esquemas y regresión Develop. Revisiones independientes PRE y POST. Quedan Inspector
y ayudas, validación en iPad real, Release y confirmación de producto.

Constitución y specs 05, 06, 17, 18, 20. ADR 0002, 0011, 0018, 0021, 0022, 0025, 0029, 0030 y 0035.
[Ensayo de disco](20-6-ensayo-recuperacion.md), [política Swift](../standards/swift-code-policy.md).
Apple [ModelContext](https://developer.apple.com/documentation/swiftdata/modelcontext),
[ModelContainer](https://developer.apple.com/documentation/swiftdata/modelcontainer),
[CryptoKit](https://developer.apple.com/documentation/cryptokit/aes/gcm),
[foco](https://developer.apple.com/documentation/swiftui/accessibilityfocusstate).
