# 20.7 · Recuperar una copia protegida en un entorno limpio

18 de diciembre de 2026. Petición de Jesús. Base main 4552837, 201 entradas locales previas
conservadas. Desarrollar y ensayar en local. Linear en lectura, PLU-112 y PLU-25 en curso.
iOS 27, SDK 27.3, Swift 6 estricto no aislado. Develop 3306/3306 de partida, 53/53 repetidas.
Sin cierre, activación, distribución ni nuevas decisiones de custodia.

## Alcance técnico y límites

- En Features/Recovery/Data, componente aislado de protección para la imagen de un almacén ya
  cerrado. Sin ruta de usuario, composición live ni migración. CryptoKit ya presente. Usar AES.GCM
  con clave aleatoria de 256 bits por copia y nonce automático. El contexto autenticado depende de la
  versión, el titular opaco exacto y el punto de recuperación independiente (UUID). Sin material de
  clave, UID, fecha ni identificador en claro en la copia. Rechazar credencial incorrecta, clave corta,
  manipulación, truncado, tamaño excesivo y cambio de punto, incluso del mismo titular. No inferir el
  punto más reciente a partir del fichero. Sin inventar KDF, contraseña ni política de producción.
- Imagen Codable acotada del principal y WAL opcional. No acepta nombres o rutas externos. Límite
  conservador para la memoria del ensayo, no promesa de capacidad. Trabajo pesado fuera de MainActor,
  cancelación antes y después. Los bytes autenticados no prueban semántica ni autorizan acceso.
  El adaptador de ensayo en FranAlonsoTests solo lee carpetas aisladas sin escritores tras
  DiskStoreLifetime. Falla cerrado ante archivo extraño, diario en curso o enlace, conserva WAL,
  ignora el índice shm regenerable. Sin exportar Keychain, documentos sueltos ni credenciales.
- En pruebas Swift Testing generar carpeta nueva con nombres fijos tras autenticar, comprobar vínculo
  simulado antes de materializar y repetir el autorizador real con Keychain inyectado al abrir. Sin
  sobrescribir ni borrar el destino ocupado. Retirar solo staging propio si se interrumpe. Verificar
  también que un destino ya usado no se toca. Escrituras de datos con protección completa en iOS.
  Ningún cambio sobre el almacén activo. No se reclama un almacén con datos. Un punto y clave
  anteriores juntos seguirían siendo válidos, se necesita custodia y ancla independiente de actualidad.
- Ampliar CounterRecoveryTests y pruebas de acceso con ambas interrupciones, autenticación fallida,
  copia antigua, archivos ausentes o cambiados y reintento. Comparar antes y después con dos pagos,
  movimientos, categorías, originales y pendientes. Intentar traspaso entre dos simuladores iPad
  mediante Xcode MCP, solo fixtures. Instrumentación Swift Testing local temporal separada para
  traspasar el cifrado y una referencia de control por separado, sin guardar secretos en código,
  Git, logs ni telemetría. Borrarla al terminar. No ejecutar en equipo físico. No prueba custodia real.
- Se descarta enviar una carpeta legible, copiar en caliente, confiar en el UID del archivo, conectar
  un backend o crear un vínculo al importar. La custodia y autorización entre equipos exigen otra
  decisión antes de integrar el flujo con usuarios reales.

## Accesibilidad y evidencia

En ApplicationOpeningFailureView y ApplicationStartupViewModel, distinguir nuevo fallo tras
reintento, instrucción explícita de conservar la app y evitar repetir el cobro, título con semántica
de encabezado, aviso accesible localizado, desplazamiento y acción nativa de 44 pt con contraste
alto. Mantener el contrato de reintento y el estado de sesión. ES/EN, inventario, matriz de entrada.
Sin modificar la vista compartida de otras features. RED/GREEN para estados, textos y protección,
diagnósticos, previews Large, XXX Large, AX 5, compacto y contraste, compilación para pruebas de
ambos esquemas, regresión Develop, revisiones independientes PRE y POST. Reversible retirando la
pieza desconectada y restituyendo la vista, sin migración. Faltan ayudas y validación física.

## Fuentes

Constitución, specs 17, 18 y 20, ADR 0002, 0011, 0018, 0021, 0022, 0029, 0035 y política Swift.
[Ensayo previo](20-6-ensayo-recuperacion.md). Apple
[AES.GCM](https://developer.apple.com/documentation/cryptokit/aes/gcm),
[clave](https://developer.apple.com/documentation/cryptokit/symmetrickey),
[protección](https://developer.apple.com/documentation/foundation/nsdata/writingoptions/completefileprotection),
[escritura exclusiva](https://developer.apple.com/documentation/foundation/nsdata/writingoptions/withoutoverwriting),
[anuncios](https://developer.apple.com/documentation/accessibility/accessibilitynotification/announcement),
[SQLite y copias](https://www.sqlite.org/howtocorrupt.html) y [WAL](https://www.sqlite.org/wal.html).
