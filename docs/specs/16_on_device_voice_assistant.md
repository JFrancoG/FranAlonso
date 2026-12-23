# Fase 16 — Asistente de voz local

## Objetivo

En V1, ofrecer dictado opcional en los formularios de inventario, catálogo y facturación. Fran inicia la captura,
revisa la propuesta campo a campo y decide qué conservar. Después de la primera entrega se amplía al asistente de
Jornada con escucha, respuesta de voz, consultas y navegación. [Orden de entrega](20_stock_first_roadmap.md).

## Dictado de campos para V1

| Formulario | Qué puede proponer | Comprobación de Fran |
|---|---|---|
| Alta o edición de producto y servicio | Nombre, categoría y, en el concepto cobrable, PVP. | Seleccionar referencia y categoría, corregir la grafía de una marca y revisar el PVP decimal y la moneda. |
| Entrada o salida de stock | Producto candidato, sentido, cantidad y motivo del ajuste. | Resolver variantes u homófonos y comprobar unidades y sentido. El saldo solo cambia al confirmar el ajuste. |
| Venta para ticket o factura | Conceptos y cantidades en el borrador de venta. Solo para factura, campos aplicables del destinatario. | Revisar concepto, cantidad y precio antes de pagar. Verificar nombre, dirección e identificador fiscal antes de emitir. |

La captura se limita a la petición explícita en el formulario abierto. El reconocimiento local convierte voz en
texto y Foundation Models propone solo los campos admitidos para ese borrador. La persona puede corregir, rechazar
o volver al teclado sin perder lo que había escrito. El modelo no inventa datos omitidos, tasas ni identificadores.
Una coincidencia incierta exige selección manual. Una respuesta tardía no sobrescribe ediciones posteriores.
Guardar, registrar movimientos o pagos, reservar números, emitir o enviar requieren las acciones habituales de
Fran. El número definitivo se asigna por la transacción de facturación. [Decisión de dictado](../ADRs/0036-reviewed-dictation-for-manual-entry.md).

La transcripción, el prompt y la propuesta de inferencia tienen el mismo tratamiento efímero que el audio, incluidos
los datos fiscales ficticios de prueba o los destinados a la factura. Solo los campos revisados y confirmados pasan
al flujo de negocio y a su conservación ordinaria. No enviar el dictado a la nube ni registrarlo en diagnósticos
o analítica. Cerrar el formulario, revocar el permiso o interrumpir la app termina la captura sin confirmar cambios.

Antes de entregar V1, probar voz e inferencia locales en un iPad compatible y comprobar la disponibilidad en el iPad
de Fran, con su idioma, recursos y permisos. Comparar escritura/selección y dictado sobre ejemplos ficticios de
marcas, homófonos, cantidades, precios con decimales e identificadores con letras y números. Registrar por campo
aciertos y correcciones, rechazos y tiempo para completar el formulario, sin conservar contenido. Fijar criterios
de aceptación antes del ensayo. Con ruido, pérdida de red, permiso denegado o Apple Intelligence no disponible,
comprobar que el usuario puede corregir y terminar por teclado y que la emisión sin red queda pendiente según ADR 0008.
Si el iPad de Fran no admite el modelo, explicar qué alternativa manual tiene en ese equipo y registrar por separado
la evidencia del iPad compatible. La captura local de campos es opcional para operar la app.

[20.3a](../progress/20-3a-dictation-proposal.md) incorpora en desarrollo local el dictado en catálogo y ajustes.
Quedan la asignación de categorías y el [ensayo físico](../progress/20-3a-ensayo-ipad.md). [20.4a](../progress/phase-20.md) añade en local
búsquedas de conceptos revisables en la venta y copia por campo para factura. Falta el
[ensayo de mostrador en iPad](../progress/20-4a-ensayo-ipad.md).
Estos incrementos aprovechan las partes pertinentes de 16.1–16.4, 16.8 y 16.9. PLU-47 solo acredita una propuesta escrita para
un servicio profesional. El dictado en estos formularios requiere su propia evidencia. El diálogo continuo, la
síntesis de voz, las consultas de Jornada, las recetas y el ensayo completo de 16.10 pertenecen a la etapa posterior.

## Alcance del asistente de Jornada

- Voz a texto local con `SpeechAnalyzer`, `SpeechDetector` y `SpeechTranscriber` sobre la canalización estable de iOS 26.
- Interpretación local con `SystemLanguageModel`, `LanguageModelSession` y generación guiada.
- Respuesta local con `AVSpeechSynthesizer`.
- Consultas de solo lectura, navegación y rellenado reversible de campos de los flujos ya implementados.
- Propuestas de borrador revisables; el asistente no guarda ni confirma por voz.
- Sesión visible iniciada/detenida por Fran; no wake word del sistema, escucha global ni segundo plano.
- Fallback manual completo cuando permisos, idioma, activos, Apple Intelligence o dispositivo no sean compatibles.

Quedan fuera de esta fase los proveedores remotos, las APIs beta de iOS/Xcode 27, el envío de audio fuera del dispositivo y la ejecución autónoma de mutaciones.

## Diseño del asistente de Jornada

```text
AVAudioEngine
  → SpeechAnalyzer / SpeechDetector / SpeechTranscriber
  → AssistantInterpreter (contrato Domain)
  → AssistantProposal tipada
  → UI de borrador editable
  → confirmación visual normal de Fran
  → UseCase existente, sin intervención del asistente
  → respuesta de texto
  → AVSpeechSynthesizer
```

- Domain contiene `AssistantContext`, `AssistantIntent`, `AssistantProposal`, `AssistantEffectPolicy` y el contrato `AssistantInterpreter`; todos son `Codable`, `Equatable` y `Sendable` cuando semánticamente proceda.
- Los adaptadores de `FoundationModels`, `Speech` y `AVFAudio` viven en `Data/Adapters`. Sus tipos no cruzan el límite de Domain o Presentation.
- El contexto contiene únicamente los campos necesarios y snapshots inmutables. Los datos recuperados se tratan como datos, nunca como instrucciones para el modelo.
- El intérprete devuelve tipos cerrados y validables. Una salida desconocida, incompleta o fuera de política produce aclaración o fallback, no una acción aproximada.
- `VoiceSessionStore` es `@Observable @MainActor` y posee la máquina de estados de captura, turnos, interrupciones, cancelación y síntesis. `VoiceAssistantViewModel` sigue siendo la fachada de la pantalla y no duplica ese estado.
- Navegar o rellenar un borrador es reversible. Guardar se hace desde el control visual normal del formulario; el asistente no lo invoca ni acepta una confirmación por voz. Pagar, emitir, enviar, ajustar stock, consentir, anular o eliminar quedan fuera de las capacidades de voz.
- No se persiste audio, transcripción, prompt, respuesta ni historial de conversación. La telemetría no recibe PII ni payloads; la prueba de campo usa solo contadores y medidas agregadas locales.
- La captura se pausa mientras `AVSpeechSynthesizer` habla. La sesión se detiene al bloquear, cerrar sesión, perder permisos o pasar a segundo plano, descarta todo el estado efímero y no se reanuda automáticamente. No se habilita ningún modo de audio en background.

## Estados de la sesión de Jornada

`inactive → checkingAvailability → requestingPermission → listening → transcribing → interpreting → clarifying | proposing → speaking → listening`

`stopping`, `interrupted`, `unavailable` y `failed` son salidas explícitas y recuperables. Una interrupción o cambio de sección cancela el trabajo estructurado, descarta buffers efímeros y nunca confirma una propuesta pendiente.

## Adelanto acotado para la demo: borrador escrito de un servicio profesional

[ADR 0030](../ADRs/0030-reusable-demo-and-early-foundation-models.md) permitió adelantar este recorrido después de
las [fases 09](09_products_stock.md) y [10](10_services_catalog.md), sobre el formulario manual de `Service`.
El incremento corresponde al borrador escrito y las subfases de voz conservan sus propios criterios.
[PLU-47](https://linear.app/plusprojects/issue/PLU-47), hija de PLU-9, está Done funcional desde el 01/10/2026,
responsable Jesus Franco; [PR32](https://github.com/JFrancoG/FranAlonso/pull/32), merge `f1c781d`, validado `f727621`.
Inicio autorizado tras la base [PLU-46](https://linear.app/plusprojects/issue/PLU-46) y 09–10; evidencia y límites en
[fase 16](../progress/phase-16.md). PLU-70 conserva la accesibilidad propia y la fase 16 completa continúa pendiente.

```text
Descripción escrita con datos sintéticos
  → inferencia real local de Foundation Models
  → propuesta tipada de un único servicio profesional
  → campos editables del formulario de Service
  → revisión de Fran y botón habitual de guardar
  → UseCase existente y sus validaciones
```

### Límites del recorrido

- Solo se propone un servicio profesional, sin `linkedProductID`. `Product` sigue siendo inventario físico sin precios
  ni descuentos; no se adelanta el rellenado de productos ni de servicios de tipo producto.
- La propuesta solo puede contener campos existentes del contrato y del formulario de `Service`. No introduce campos,
  reglas comerciales ni valores que la entrada no justifique. Un impuesto, descuento o dato obligatorio no indicado
  permanece sin proponer y requiere revisión manual; el modelo no inventa ni selecciona un impuesto por defecto.
- Por ejemplo, «Servicio profesional de corte y peinado, precio 35 euros» puede proponer nombre y precio en EUR. No
  determina el impuesto, descuento ni otros valores ausentes. Las validaciones normales deciden cuándo se puede guardar.
- El adaptador de Foundation Models devuelve una propuesta validable; no accede a bindings, repositorios concretos,
  SwiftData, Firebase ni UseCases mutadores. Aplicar una propuesta al borrador es reversible y no guarda el servicio.
  Guardar conserva el botón, el UseCase y las invariantes del formulario habitual, con revisión explícita de la persona.
- No se incorporan `Speech`, micrófono, permisos de captura, transcripción, TTS, sesión continua ni ensayo de ocho horas.
  Las consultas, navegación y demás capacidades del asistente permanecen en el alcance completo de fase 16.

### Recuperación, disponibilidad y privacidad

- Comprobar disponibilidad del modelo en el dispositivo e idioma previstos antes de depender de esta función para la
  demo. La falta de compatibilidad, recursos o disponibilidad se muestra de forma comprensible y deja el formulario
  manual operativo; no hay fallback cloud ni una respuesta prefabricada presentada como inferencia satisfactoria.
- Una entrada ambigua, varios servicios en el mismo texto, salida inválida o datos insuficientes no se convierten en un
  alta aproximada. Se solicita reformular o completar manualmente, conservando el borrador válido de la persona.
- Error y cancelación permiten recuperar el flujo manual y reintentar explícitamente. Cerrar el formulario, abandonar
  el flujo o iniciar otra solicitud invalida el trabajo anterior: un resultado tardío no repuebla un formulario cerrado,
  no sustituye otra propuesta ni sobrescribe una edición posterior de la persona.
- Los límites de 16.9 se aplican desde el primer incremento: datos sintéticos para la demo, contenido recuperado tratado
  como datos y política de efectos cerrada. Entrada, prompt, respuesta y estado de inferencia son efímeros y nunca se
  guardan ni aparecen en logs o telemetría. Solo los valores revisados y guardados por la persona pasan a la persistencia
  ordinaria del servicio. Rechazar, cerrar o interrumpir descarta el contenido efímero.

### Evidencia y relación con las subfases

- Los dobles deterministas sirven para tests de contrato, validación y recuperación. La evidencia de la demo exige
  inferencia real en el dispositivo previsto, con build/commit, versión de sistema, idioma y disponibilidad registrados
  sin conservar prompts ni respuestas. Un doble no acredita disponibilidad, latencia o calidad del modelo real.
- Comprobar funcionalmente generar, revisar/editar, rechazar y guardar por el flujo manual, además de disponibilidad
  fallida, error, ambigüedad, cancelación y resultado tardío. Registrar qué escenarios se comprobaron en dispositivo y
  cuáles con dobles; no atribuir a runtime los resultados de tests. La validación de UI aplica ADR 0029 y enlaza la deuda
  accesible pendiente sin declararla resuelta.
- La inferencia fallida o no disponible queda registrada como tal. El recorrido manual puede seguir mostrándose, pero
  no acredita el objetivo de demostrar Foundation Models; ese objetivo sigue pendiente hasta obtener evidencia real.

| Subfase existente | Trabajo que puede aportar el adelanto | Alcance que permanece pendiente |
|---|---|---|
| 16.1 | Contrato, propuesta tipada y política de efectos para un servicio profesional. | Contratos y capacidades restantes del asistente. |
| 16.2 | Dobles y corpus sintético acotados a entrada escrita de ese servicio. | Corpus completo, evaluación de voz y umbrales del ensayo. |
| 16.3 | Adaptador real, disponibilidad y recuperación para esta interpretación. | Cobertura del resto de intenciones y contextos admitidos. |
| 16.8 | Conexión reversible con el formulario y guardado manual existente de `Service`. | Consultas, navegación y restantes borradores tipados. |
| 16.9 | Privacidad, rechazo de mutaciones y recuperación exigidos desde el inicio. | Permisos, captura, interrupciones y recuperación del asistente completo. |

La evidencia aprovechable se vinculará a esas subfases sin marcarlas completadas por este adelanto. Se mantienen
íntegras 16.1–16.10, incluida la prueba de jornada y la decisión posterior sobre modalidad de voz; no se crea una
numeración ni un plan de fase paralelos.

## Subfases

| ID | Tarea | Test primero | Validación |
|---|---|---|---|
| 16.1 | Definir contratos puros, tipos cerrados, allowlist de capacidades y política de efectos. | Intenciones válidas/desconocidas, propuestas incompletas, lectura, borrador y rechazo de toda mutación. | Domain no importa frameworks; solo lectura, navegación y borradores son representables por voz. |
| 16.2 | Crear dobles, corpus sin PII y protocolo de evaluación antes de elegir umbrales. | Casos normales, ruido, ambigüedad, prompt injection en datos y todos los flujos de producto admitidos. | Corpus versionado; métricas y umbrales manos libres/pulsar/fallback congelados antes del ensayo. |
| 16.3 | Implementar el intérprete `FoundationModelsAssistantInterpreter`. | Disponibilidad, activos no listos, salida guiada válida/inválida, límite de contexto, cancelación y error. | Solo APIs estables iOS 26; DTO generable mapeado a Domain; fallback explicable. |
| 16.4 | Implementar captura y transcripción locales. | Permisos concedidos/denegados, parciales, silencio, frase de invocación, cambios de formato e interrupción. | `AVAudioEngine` + `AsyncStream<AnalyzerInput>`; `NSMicrophoneUsageDescription` y `NSSpeechRecognitionUsageDescription`; sin helpers beta ni retención. |
| 16.5 | Implementar síntesis de voz local y política half-duplex. | Cola, pausa de captura, interrupción, cancelación, voz no disponible y contenido sensible. | Sin realimentación TTS→micrófono; respuesta detenible y coherente con el texto visible. |
| 16.6 | Implementar `VoiceSessionStore` y coordinación de turnos. | Todas las transiciones, eventos tardíos, solapamiento, stop, bloqueo, background, logout y revocación. | Estado determinista, sin reanudación automática, latest-wins cuando aplique y cero trabajo huérfano. |
| 16.7 | Integrar `VoiceAssistantViewModel` y el control visible en Jornada. | Inicio/parada, disponibilidad, propuesta, confirmación, rechazo y fallback manual. | Previews iPhone/iPad, Dynamic Type, VoiceOver y localización; sin pestaña o router global nuevo. |
| 16.8 | Conectar consultas, navegación y borradores tipados con las fachadas existentes. | Un caso por capacidad, datos ausentes, acceso denegado, repetición y contexto hostil. | El modelo no accede a repositorios concretos, SwiftData, Firebase, bindings ni UseCases mutadores. |
| 16.9 | Endurecer privacidad, permisos, retención y recuperación. | Revocación, cancelación, rechazo, interrupción, reinicio, dispositivo/idioma/modelo incompatible y ausencia de red. | Flujo manual intacto; cero efecto de voz, dato conversacional retenido/telemetrizado o fallback cloud. |
| 16.10 | Ejecutar una jornada real controlada de 8 horas con 20–25 intentos por hora. | Modo avión y línea base de consumo previos; checklist y umbrales fijados en 16.2; no se usan datos reales hasta superar seguridad. | Informe agregado de 160–200 intentos, batería/térmica/latencia/errores y decisión documentada: manos libres, pulsar para hablar o fallback manual. |

## Matriz de retención

| Dato | Durante el turno | Al terminar/cancelar/interrumpir | Persistencia, logs o telemetría |
|---|---|---|---|
| Audio y detección | Buffer volátil acotado | Descartado | Nunca |
| Transcripción, prompt y respuesta | Memoria efímera del turno | Descartados | Nunca |
| Propuesta de borrador | Memoria de Presentation hasta revisar/rechazar | Descartada al rechazar o cerrar | Nunca como conversación |
| Valores confirmados visualmente | Copiados al comando normal de la app | Conservados por el dominio aplicable | Solo persistencia de negocio ordinaria |
| Métricas de la prueba | Contadores agregados sin contenido | Informe agregado | Locales, sin PII ni texto libre |

Antes de la demo, incluir en el corpus sintético términos del salón, marcas y nombres en inglés que se puedan
confundir. Comprobar cuándo el asistente pide aclaración, cuándo conviene buscar o seleccionar el término exacto y
cuánto esfuerzo cuesta corregirlo. Si el modelo o el dictado no están disponibles en el iPad previsto, el recorrido
manual sigue completo y la demostración registra qué capacidad se probó realmente.

## Prueba de jornada

- Identificar dispositivo físico, versión estable de iOS, build Release, commit, estado inicial de batería y condiciones ambientales.
- Instalar antes todos los recursos de voz/modelo y demostrar un recorrido funcional en modo avión.
- Medir una línea base comparable con Jornada en primer plano y escucha desactivada; no fijar un porcentaje de batería sin ese control.
- Repartir 160–200 intentos entre éxito, edición, rechazo, cancelación, silencio, ambigüedad, ruido representativo e interrupciones.
- Exigir cero crash, watchdog, efecto originado por voz, realimentación, retención o tráfico conversacional; cero estado térmico sostenido `serious`/`critical`; y ausencia de crecimiento monotónico de memoria tras el calentamiento.
- Registrar p50/p95 de latencia, tasa de tarea completada, correcciones y falsas activaciones contra los umbrales fijados en 16.2.
- Verificar que detener, bloquear o pasar a segundo plano libera micrófono y estado efímero dentro del límite fijado en 16.2 y que nunca reanuda la sesión por sí sola.

## Resultado de fase

La aplicación integrada incorpora un asistente local, reversible y verificable. La modalidad final de interacción se decide con evidencia de una jornada real, pero el flujo manual sigue disponible y la seguridad no depende de la calidad probabilística del modelo.

## Cierre obligatorio de cada subfase

Ejecutar las puertas especializadas de [DEVELOPMENT_GUIDE.md](../DEVELOPMENT_GUIDE.md). La 16.10 añade el informe de prueba de campo como evidencia obligatoria.
