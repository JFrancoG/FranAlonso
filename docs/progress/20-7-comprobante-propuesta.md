# 20.7 · Contrastar una copia automática con un comprobante independiente

24 de diciembre de 2026. Ampliación local sobre 8e1c74d, PR 63. PLU-112 y PLU-25
en curso en Linear. Base Develop 3387/3387. Swift 6 estricto, iOS 27, Xcode MCP.
Solo mostrador de Debug-Develop autorizado y datos ficticios. Fuera los tres
cambios locales de proyecto, esquema e InfoPlist.

- Riesgo. En una instalación limpia una pareja antigua válida puede abrirse
  antes que la actual. Ocho caracteres, nombre y fecha no identifican todos
  los bytes. La comparación visual es insuficiente. Se descarta elegir por fecha,
  exigir transcribir un código largo o deducir vigencia de una señal de iCloud.
- Recovery/Data. Ofrecer a petición guardar el comprobante de una pareja automática
  ya reconstruida y verificada. Usar el punto completo y la huella SHA-256 del
  archivo cifrado sin su prefijo constante, ya calculada en el ciclo. Solo estos
  dos valores y versión de ensayo en Codable. Sin secreto, titular, fecha, informe,
  ubicaciones ni datos de negocio en el archivo. Mostrar fecha y referencia del
  punto seleccionado en la pantalla. Rechazar si cambió el punto antes de comenzar
  la escritura, sin etiquetar el resultado como último. No crear carpetas ni
  conceder permisos persistentes. Tercera carpeta elegida por el usuario fuera de
  los árboles de copias y llaves. Comprobar identidades y accesos. Escritura protegida,
  coordinada sin sobrescribir, con lectura de comprobación. Sin cambiar el formato
  de la pareja ni las dos carpetas o el ciclo de 30 segundos.
- En destino, vía opcional por comprobante de confianza, llave y carpeta o archivo.
  Comparar UUID completo y huella de la copia antes de reconstruir o mostrar datos.
  Volver a comprobar el comprobante y la llave al reunir la pareja, incluidos
  reintentos. Reutilizar límites, coordinación, descarga, conflicto, titular,
  apertura autenticada, reconstrucción aislada y aviso de fecha anterior.
  Si el comprobante cambia o falta, volver al inicio. Sin degradar a consulta
  sin cotejo tras un error. Mantener las vías anteriores como elecciones separadas.
  Esta referencia tampoco es autoridad de vigencia. Si se presenta un comprobante
  antiguo con su pareja o se sustituye el conjunto, la coincidencia no lo detecta.
- Domain, Presentation y composición de la demo. Intenciones explícitas, pasos
  numerados, errores y retorno de foco, controles de 44 pt, ES/EN y AX 5. Conservar
  cancelación, revocación y separación entre ventana, consulta y ciclo automático.
  Sin nuevo almacén, servicio, dependencia, activación, entrega o cambio de custodia.
- Swift Testing RED/GREEN. Rechazo de pareja anterior aun siendo válida, prefijo
  coincidente, huella errónea, pérdida o reemplazo, carpetas no válidas, cancelación,
  revocación y repetición. Verificar consulta con el origen cerrado en dos simuladores
  con carpetas privadas del Mac. Xcode MCP, diagnósticos, dos builds para pruebas,
  suites afectadas, Develop completo y previews Large, XXX Large y AX 5. POST técnico
  y accesible, guía y matriz. PLU-25 antes del candidato real.

Constitución, specs 05, 06, 17, 18 y 20. ADR 0002, 0011, 0018, 0021, 0022, 0025,
0029, 0030 y 0035. [Base](20-7-llave-externa-propuesta.md) y
[límites del control independiente](20-6-ensayo-recuperacion.md).
Se reutilizan los contratos de Apple de
[SHA256](https://developer.apple.com/documentation/cryptokit/sha256),
[coordinación](https://developer.apple.com/documentation/foundation/nsfilecoordinator)
y [acceso a carpetas](https://developer.apple.com/documentation/uikit/providing-access-to-directories).
