# ADR 0036 — Catálogo con categorías y PVP; dictado para rellenar los formularios de V1

## Estado y alcance

Aceptado para planificación el 4 de noviembre de 2026. El propietario precisa que Fran podrá escribir o dictar
productos, servicios, precios, movimientos y datos de facturación para revisarlos antes de aceptar. En V1 quiere
**solo precio de venta al público (PVP)**, sin coste de compra en ficha ni por entrada de almacén. Complementa y
sustituye parcialmente [0035](0035-stock-and-manual-billing-first.md): se adelanta el dictado de formularios, no el
asistente general. De [0010](0010-on-device-assistant-provider-strategy.md) se amplían las familias de borrador:
ahora caben los campos de un ajuste y de un destinatario fiscal. Siguen excluidas las acciones de registrar stock,
pagar, numerar, emitir o enviar. No es autorización de código, servicios reales ni distribución.

## Contexto y alternativas

El problema al dictar no es solo transcribir una marca extranjera. «Han entrado tres» describe un movimiento; «se
vende a quince con cincuenta» describe un precio. Mezclarlos puede descuadrar el stock o alterar un cobro. Con los
datos fiscales sucede algo parecido: una transcripción plausible puede equivocarse en un dígito.

El dictado del teclado ayuda a rellenar un campo cada vez. Un asistente general que ejecutase órdenes añadiría
autoridad innecesaria. Se adopta una opción intermedia: un botón de dictado en el formulario en uso, sin escucha
continua. El formulario delimita qué campos puede proponer el modelo; Fran los puede editar y guarda con la acción
habitual. Escribir, buscar y seleccionar siguen disponibles de principio a fin.

## Decisión

- **Catálogo.** V1 incluye categorías para productos y servicios y un PVP para todo concepto cobrable, incluidos
  los artículos vendidos. Un producto de consumo interno se puede inventariar sin fijarle PVP. El tipo «profesional»
  o «producto» no es la categoría comercial. Mantener un único PVP en el servicio cobrable y, cuando se vende un
  artículo, su vínculo con el producto físico. El precio se representa con moneda e impuesto como hoy; el stock
  procede de movimientos, no de ese precio. Acordar categorías, cómo se eligen y cómo clasificar el catálogo existente;
  la decisión de migración debe conservar IDs, saldos, precios históricos y documentos emitidos.
- **Entrada asistida.** Captura explícita en primer plano → transcripción local → propuesta de campos con Foundation
  Models en el dispositivo → revisión editable → acción manual. No se solicita micrófono hasta elegir dictar. Proponer
  sólo valores respaldados por lo dicho o una selección explícita; no inventar categorías, nombres, precios ni datos
  fiscales. Las coincidencias dudosas de catálogo requieren elegir o buscar. No usar una marca aproximada como
  identidad. Un valor ausente no borra un campo existente; descartar, un error o una respuesta tardía no altera un
  borrador corregido ni un registro.
- **Stock y precios.** Proponer nombre, categoría y PVP según el formulario. Para un ajuste, proponer producto,
  entrada o salida, cantidad y motivo. Mostrar a Fran el producto y el cambio en unidades antes de registrar un
  único movimiento. Cambiar un PVP no cambia cantidades ni revaloriza ventas anteriores.
- **Ticket y factura.** En una venta aún editable se pueden proponer conceptos del catálogo y cantidades para
  cualquiera de los dos documentos. Importes e impuestos se calculan con los contratos de venta. Después del pago no
  se reescriben las líneas. La factura acepta destinatario dictado o escrito: nombre/razón social, identificación
  fiscal, calle, código postal, población y provincia. El ticket ordinario no exige esa ficha de destinatario.
  Número y serie quedan fuera del modelo y del teclado de emisión: [0008](0008-atomic-billing-numbering.md).
  Revisar una propuesta no cobra, emite, envía, modifica una serie ni da de alta un cliente.
- **Privacidad y disponibilidad.** Audio, transcripción, instrucciones y respuesta son efímeros; no van a un servicio
  remoto, a logs ni a telemetría. Los campos que Fran confirma siguen el ciclo normal del registro o documento.
  Al cancelar, salir, bloquear o perder permisos se detiene la captura y se descarta el material conversacional;
  se conservan las ediciones manuales. Si faltan permisos, idioma, modelo o dispositivo compatible, el formulario
  sigue operativo por teclado y selección, sin cambiar de proveedor.

## Consecuencias y comprobación

En [20.3a y 20.4a](../specs/20_stock_first_roadmap.md) se validan casos sintéticos con marcas parecidas, cantidades,
precios decimales, identificador fiscal deletreado y direcciones incompletas. En 20.7 se repiten en el iPad previsto,
con ruido habitual y sin modelo. Registrar resultados agregados, correcciones y tiempos frente al teclado; no conservar
lo dicho. Acordar antes de probar los criterios por campo. Si no supera la prueba, no ofrecer esa ayuda como validada
ni confundir el fallback manual con evidencia de dictado; acordar con el propietario el alcance que se entrega.

La base entregada ([PLU-47](../progress/phase-16.md)) interpreta **texto escrito de un servicio profesional** en demo.
Las categorías comerciales, las propuestas en estos otros formularios y la captura de voz son trabajo pendiente.
El asistente de Jornada, síntesis, navegación por voz y ensayo de jornada completa conservan su lugar posterior.
Se puede desactivar la ayuda por formulario sin cambiar el significado de los registros aceptados.

Referencias Apple: [SpeechTranscriber](https://developer.apple.com/documentation/speech/speechtranscriber) para
audio a texto; [generación de campos estructurados](https://developer.apple.com/documentation/foundationmodels/generating-swift-data-structures-with-guided-generation)
y [disponibilidad del modelo local](https://developer.apple.com/documentation/foundationmodels/systemlanguagemodel/availability-swift.enum/unavailablereason).
Una salida bien formada no acredita que el valor transcrito sea correcto.
