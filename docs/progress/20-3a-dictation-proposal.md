# 20.3a · Dictado de catálogo y ajustes

17 de diciembre de 2026. Jesús pide avanzar con 20.3a mientras Fran responde. Alcance de [20](../specs/20_stock_first_roadmap.md)
y [16](../specs/16_on_device_voice_assistant.md) para V1, specs 09 y 10 y ADR 0010, 0011, 0022, 0029, 0035 y 0036.
Xcode MCP 27.3, SDK 27.3, target de app 27.0, Swift 6 estricto. Base 20.3 local en main, 3154 resultados verdes,
cambios previos sin publicar. Linear conserva PLU-112 en curso, PLU-9 y PLU-70 en backlog y PLU-47 Done.
Sin tarea 20.3a identificada. La versión comunicada no confirma idioma, activos ni Apple Intelligence.

## Incremento

1. AppDependencies compone las capacidades solo en el mostrador normal. Las previews usan muestras aisladas y
   la demo integrada conserva el asistente escrito de PLU-47. En ProductFormScreen, ServiceFormScreen y
   StockAdjustmentScreen editables, un botón abre una hoja con explicación sobre voces cercanas y acción
   explícita para escuchar. El formulario conserva siempre el teclado. Sin permisos en arranque ni en previews.
2. En Assistant/Domain, contratos cerrados para disponibilidad, captura local, interpretación y campos revisables.
   En Data/Adapters, AVAudioEngine, AVAudioSession y un flujo acotado y efímero. Instalar el tap seguro del SDK
   estable, convertir PCM con AVAudioConverter, usar SpeechAnalyzer con SpeechDetector y SpeechTranscriber
   y solo resultados finales. Captura breve, parada explícita, límite de 20 segundos con descarte por exceso.
   Una sola captura de aplicación, identificada por turno. Comprobar idioma, modelo y activos instalados antes
   de pedir permiso, explicar la indisponibilidad y permitir volver al teclado. Sin descargas automáticas.
   Integrar las dos descripciones de uso de 16.4 en configuración y catálogos ES/EN. No usar reconocimiento
   remoto, helpers excluidos por 0010, archivos, grabaciones de fondo, logs o telemetría.
3. Foundation Models local, sesión nueva sin tools, extracción guiada de fragmentos literales. Comprobar
   el texto y sus unidades de forma determinista. Rechazar contradicciones, operaciones, varias intenciones
   o evidencia insuficiente. Primera gramática acotada para las frases españolas de [20.1](20-1-counter-workflow.md),
   importes decimales y cantidades enteras. Ofrecer aclaración si la interpretación no es segura.
   El producto admite nombre. El concepto profesional o vinculado admite nombre y PVP con moneda explícita,
   conservando tipo, vínculo, impuestos y descuento. Selección de la referencia siempre manual. Categoría solo
   como indicación de revisión mientras falte catálogo acordado. Sin inventar ni persistir categorías o costes.
   El ajuste usa el producto elegido previamente y muestra su nombre. Exigir confirmación visual de esa referencia,
   rechazar variante discordante, proponer entrada o salida con unidades y motivo cuando conste. Nunca cambiar ID,
   sustituir saldo por total ni aceptar una orden de guardar, cobrar o emitir.
4. En Assistant/Presentation, hoja y ViewModel MainActor para un turno, estado de escucha y duración, detener,
   cancelar, reintentar y revisar campos seleccionables. Aplicar solo los elegidos al borrador editable, con
   comprobación del destino, revisión y estado en los tres ViewModels propietarios. La persona puede corregir o
   descartar antes del guardado normal. Cerrar, bloquear, interrumpir, revocar o abandonar invalida el turno,
   para audio y descarta resultados sin reanudar automáticamente. Conservar borradores manuales y reintentos
   de stock ya enviados. Localizable, inventario de claves, previews y registro de accesibilidad por flujo.

## Alternativas, riesgos y evidencia

El dictado de teclado por campo no resuelve unidades ni revisión conjunta. Un asistente de Jornada añadiría
escucha y autoridad innecesarias. El modelo no recibe acceso a almacenes ni al formulario. La selección manual,
la verificación literal, el rechazo ante errores y la revisión reducen el riesgo de una transcripción equivocada.
La revisión humana y la prueba con ruido siguen siendo imprescindibles. Sin nuevo esquema, proveedor, librerías,
excepciones de aislamiento, facturación, 20.4a, distribución, cambios de tracker ni activación live. Para revertir,
retirar la inyección, controles, adaptadores y claves de permiso. No hay migración de datos.

Swift Testing RED/GREEN con dobles de captura e inferencia, evidencia falsa, precios frente a cantidades,
omisiones, cancelación, respuesta tardía, revisión manual y ausencia de escrituras. Xcode MCP para ambas
compilaciones, suite Develop, diagnósticos y previews iPad Air M4 27.2 en Large, XXX Large y AX 5. Comprobar
catálogos y gobernanza, revisiones independientes PRE y POST. Ensayo posterior en iPad real con permisos,
interrupciones y métricas agregadas del corpus. No deducir precisión de voz del simulador.

Fuentes Apple consultadas con Xcode MCP, Cupertino y SDK estable instalado.
[Tap](https://developer.apple.com/documentation/avfaudio/avaudionode/installaudiotap(onbus:buffersize:format:tapprovider:)),
[conversión](https://developer.apple.com/documentation/technotes/tn3136-avaudioconverter-performing-sample-rate-conversions),
[SpeechAnalyzer](https://developer.apple.com/documentation/speech/speechanalyzer),
[activos](https://developer.apple.com/documentation/speech/speechtranscriber/installedlocales),
[generación guiada](https://developer.apple.com/documentation/foundationmodels/generating-swift-data-structures-with-guided-generation).
