# 20.7 · Recuperar la versión de referencia y reanudar las tres carpetas

25 de diciembre de 2026. Base 64f1d6e, 3451/3451 Develop, PLU-112 y PLU-25
en curso. Swift 6 estricto, SDK 27.3, simuladores iPadOS 27.2. Solo mostrador
sintético de Debug-Develop. Se conservan los tres cambios locales de configuración.

- En la consulta con comprobante, opción de escribir o pegar los ocho caracteres
  hexadecimales de la referencia contrastada fuera del iPad con el custodio.
  Mantener la ruta sin transcripción. La referencia solo localiza. No demuestra
  la última versión ni concede permisos. Sin consulta del portapapeles por la app.
- Recovery/Domain y Data. Con tres selecciones de carpeta independientes, buscar
  directamente la llave por referencia validada, el comprobante automático por
  UUID completo de la llave y la copia. Sin enumerar, usar fechas de fichero,
  registrar rutas ni elegir otra versión si faltan archivos. Comparar referencia,
  UUID, huella y contenido autenticado para el titular de la sesión. Cotejar
  identidad de las carpetas, denegar solapamiento y repetir lecturas y permisos
  antes de reanudar. Primera verificación sin escrituras. Reusar el comprobante
  automático ya verificado y su carpeta al activar explícitamente el ciclo.
  Cada cambio posterior produce la pareja y su comprobante según el mecanismo
  actual. Sin afectar la ruta manual ni habilitar escrituras durante una consulta.
- Recovery/Presentation y composición Develop. Explicar referencia y riesgos,
  tres pasos, reintento, cancelación, fecha y referencia del resultado, almacén
  separado o reanudación local solo si es idéntico. Avisar de uso posterior
  de las tres carpetas al confirmar. Campo nativo con rótulo, foco y errores
  ES/EN. No conservar selecciones al cerrar ni dar por subidos los archivos.
- Alternativas descartadas. Buscar por fecha o listar carpetas expone más
  archivos y puede seleccionar otra versión. Elegir el comprobante por archivo
  sigue disponible, pero requiere reactivar su carpeta. No persistir accesos,
  sustituir el almacén, cambiar esquema ni activar proveedor, facturación o live.
  Sin dependencias nuevas, datos reales, entrega ni cierre de fase.
- Swift Testing RED/GREEN con versiones distintas y sesión nueva, entrada,
  comprobantes posteriores y reapertura. Cubrir referencia inválida, selección
  sustituida, revocación, conflicto, separación y ausencia. Ensayo entre procesos
  en simuladores con carpetas temporales. Xcode MCP para ambas compilaciones,
  selección, regresión, diagnósticos y Large, XXX Large y AX 5. Matriz de copias,
  guía y revisiones independientes para demo parcial. Ayudas físicas en PLU-25.

Constitución, specs 17, 18 y 20, ADR 0011, 0021, 0022, 0029, 0030 y 0035.
Mismas APIs y fuentes de [carpetas](20-7-carpeta-llaves-propuesta.md),
[reanudación](20-7-reanudar-propuesta.md) e [inventario](20-7-entrada-recuperada-propuesta.md).
CounterTransferFiles.writeProof y CounterBackupSchedule.resume fijan el formato
y la relectura. Sin cambios en la protección o serialización de las copias.
