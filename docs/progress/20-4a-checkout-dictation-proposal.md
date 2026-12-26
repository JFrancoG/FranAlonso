# 20.4a · Dictar conceptos y destinatario para revisión

Jesús pide continuar en local mientras contesta Fran. Base de trabajo en main, 4552837, con cambios locales
previos de 20.1–20.4 que se conservan. [20.4](phase-20.md) dejó 3206 pruebas verdes, builds Develop y
Production y los avisos del extractor de AppIntents. Xcode MCP disponible en Develop, simulador de iPad Air
11 M4 con 27.2, app 27.0, Swift 6 estricto. Linear consultado sin cambios, PLU-112 en curso, PLU-47 y
PLU-100 Done, PLU-9 en backlog y sin tarea específica de 20.4a localizada.

## Implementación propuesta

1. Reutilizar la hoja y la sesión acotada de 20.3a en Assistant. Ampliar sus valores de Domain y la extracción
   en Data para los dos contextos nuevos. Sesión local sin herramientas, sin facilitar catálogo, borrador ni
   datos guardados al modelo. Exigir fragmentos literales ordenados que expliquen la frase, sin comandos,
   importes ni valores inventados. Fallar de forma conservadora. Proponer hasta seis conceptos con cantidad
   explícita entera por turno. Para factura separar campos por sus etiquetas, con nombre inicial opcional sin
   etiqueta. Conservar ceros de CP y NIF en texto y admitir deletreo inequívoco. Si algo es dudoso, repetir o
   corregir por teclado. No validar fiscalmente ni incluir serie, número, email o pago.
2. En Sales/Presentation ofrecer dictado en el selector de servicios y productos de un borrador de mostrador.
   Marcar qué propuestas copiar como búsquedas editables, elegir expresamente cada coincidencia activa y revisar
   cantidad, tipo y PVP antes de pulsar Añadir. Nada preseleccionado. No tomar una búsqueda por una identidad.
   Revalidar la vigencia del selector, la venta y la oferta. Descartar sin afectar líneas previas. En App y Sales
   adaptar el envío de una línea del selector para aceptar también varias con una sola edición de SaleDraftStore,
   usando SaleLine.capturing, la política existente, SaleCalculator y el repositorio. Reintento de la misma
   intención con las identidades y términos congelados. Mantener el selector manual y el resto de la demo.
3. En Billing/Presentation, únicamente con factura editable, permitir copiar datos confirmados por campo a
   los seis campos del formulario. Nada marcado inicialmente. Preservar omitidos, invalidar por edición,
   cambio de familia, cierre, pérdida de acceso o solicitud preparada. Validación y guardado siguen manuales.
   El ticket no pide datos de destinatario. Proteger los valores revisados y descartar la captura y las
   propuestas no aceptadas al interrumpir. Ninguna acción de negocio desde el modelo o la hoja.
4. App/Previews, localización ES/EN, Swift Testing, registros de avance y matriz accesible. Ampliar el ensayo a
   diez frases ficticias por formulario nuevo. No probar con voz ni datos reales.

## Alternativas, riesgos y evidencia

El dictado de teclado aislado no distribuye una frase en varios campos. Añadir una línea por vez al reconocerla
podría guardar media propuesta. Se conserva la confirmación manual aunque implique más pulsaciones. La pérdida de
foco, una respuesta tardía, marcas parecidas, errores en cifras y cambios de precio requieren pruebas específicas.
TDD con dobles, frases ES/EN y persistencia local en memoria. Comprobar rechazo, revisión parcial, reintento,
edición concurrente, total y ausencia de efectos laterales. Ambos esquemas y suite mediante Xcode MCP, previews
Large, XXX Large y AX 5, catálogos, estilo y revisiones independientes. Ensayo físico pendiente.

Sin cambios de esquema, permisos, dependencias, backend, sincronización, precios, emisión, distribución ni apertura
de 20.5. Reversible retirando la entrada opcional sin migrar datos. Fuentes primarias del proyecto en
[hoja de ruta](../specs/20_stock_first_roadmap.md), [asistente](../specs/16_on_device_voice_assistant.md),
[venta](../specs/11_sales_engine.md), [documentos](../specs/13_billing_pdf_email_counters.md),
[ejemplos de 20.1](20-1-counter-workflow.md), ADR 0008, 0010, 0011, 0022, 0029, 0031–0036 y rutas anteriores.
Se conserva la [generación guiada](https://developer.apple.com/documentation/foundationmodels/generating-swift-data-structures-with-guided-generation)
consultada en la documentación de Xcode y la captura ya implementada en AppleFormVoiceInput.
