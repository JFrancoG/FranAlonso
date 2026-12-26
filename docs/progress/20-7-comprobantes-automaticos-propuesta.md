# 20.7 · Comprobantes automáticos durante la sesión de ensayo

24 de diciembre de 2026. Ampliación local sobre 50a28c8 de la PR 63. PLU-112
y PLU-25 en curso en Linear. Base Develop 3398/3398. Swift 6 estricto, iOS 27,
Xcode MCP. Solo Debug-Develop con fixture autorizada y datos de prueba. Se excluyen
los tres cambios locales del proyecto, esquema e InfoPlist.

- Riesgo. Si se pierde el origen después de cambiar el inventario puede faltar el
  comprobante de la nueva versión. Automatizarlo solo a petición tras la primera
  pareja verificada. Conservar el guardado puntual. Se descartan sobrescribir un
  único archivo, guardar la referencia junto a la llave, pedir una tercera carpeta
  obligatoria o tratar una señal del proveedor como garantía de vigencia.
- Recovery/Domain y Data. Extender la operación de ventana con una capacidad
  opcional para cada elección. Fijar identidad de la tercera carpeta, validar
  separación y las identidades de las otras dos antes de cada escritura. Sin
  crear directorios, buscar por listado, borrar ni conservar permisos al salir.
  Reutilizar Check-DEMO v1 con nombre estable por UUID completo dentro de la
  carpeta, el punto y la huella ya verificados. Escritura protegida y coordinada
  sin sobrescribir. Releer incluso sin cambios. Aceptar un archivo previo solo
  con coincidencia íntegra del contenido esperado. Sin duplicar tras interrupción.
  No reparar la desaparición de un comprobante confirmado del mismo punto
  silenciosamente. Sin cambios en la pareja ni el formato de restauración.
- Recovery/Presentation. Tras elegir la tercera carpeta comprobar ahora y después
  en el mismo ciclo de primer plano. Una avería del comprobante requiere intervención
  y pausa solo ese complemento. Mantener el ciclo principal y su estado por separado.
  Permitir cambiar carpeta y desactivar solo los comprobantes. Cancelar el selector
  conserva el estado. Revocar al detener o perder la sesión y descartar resultados
  tardíos. No prometer que el archivo salió del dispositivo. En el panel y el shell
  diferenciar el fallo de comprobantes de una pausa de copias, con prioridad para
  la pausa principal, aviso accesible sin repeticiones, foco, botones de 44 pt
  o más, localización ES/EN y previews deterministas.
- Swift Testing RED/GREEN con datos ficticios. Comprobar activación, repetición,
  pérdida o conflicto, directorios, cancelación, parada, revocación y avisos.
  Tras cerrar el origen, abrir dos versiones por comprobante en otro simulador
  desde carpetas privadas del Mac, rechazar mezcla y verificar el inventario local.
  Xcode MCP, dos builds para pruebas, diagnósticos, suites afectadas, Develop completo,
  Large, XXX Large y AX 5. POST técnico y accesible para demo parcial y matriz PLU-25.
- Sin cambios de custodia, proveedor, servicios, segundo plano, dependencias, entrega,
  ni recuperación operativa. Una tercera carpeta no acredita independencia física.
  Sigue sin detectarse una sustitución conjunta ni una pareja posterior ausente.

Constitución, specs 05, 06, 17, 18 y 20. ADR 0002, 0011, 0018, 0021, 0022, 0025,
0029, 0030 y 0035. [Contrato de la referencia](20-7-comprobante-propuesta.md)
y [límites del ensayo](20-6-ensayo-recuperacion.md). Contratos existentes de Apple
sobre [coordinación](https://developer.apple.com/documentation/foundation/nsfilecoordinator),
[escritura sin reemplazo](https://developer.apple.com/documentation/foundation/nsdata/writingoptions/withoutoverwriting)
y [acceso a carpetas](https://developer.apple.com/documentation/uikit/providing-access-to-directories).
