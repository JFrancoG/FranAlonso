# 20.7 · Práctica completa del mostrador con datos ficticios

26 de diciembre de 2026. A petición de Jesús, sobre dbb9c06. PLU-112 y PLU-25 en curso.
Develop previo 3490/3490, ambos esquemas compilados para pruebas con dos avisos AppIntents.
Xcode MCP, SDK 27.3, Swift 6 estricto, mínimo de app 27. iPad mini A20 Pro simulado 27.2.

- Añadir a ApplicationLaunchPlan y DevelopDemoComposition una variante explícita
  `--franalonso-demo-counter-practice` limitada a Debug-Develop con identidad exacta y sin mezclas.
  Perfil de mostrador, autenticación de demo, sin clientes, ventas ni grupos. Reutilizar la composición
  en memoria y las fuentes de alta locales. En App/Development preparar 2 envases de Champú Brisa 250 ml
  con servicio vinculado a 15,50 €, Corte a 24,20 €, Mechas y Baño de brillo a precios de ejemplo.
  La guía permite crear categorías sin tener que dar de alta los artículos. Mantener intactos el mostrador
  de copias de 8 y 2, Jornada y las demás demos. No usar la carga de previews como catálogo de ensayo.
- En AppBillingDocumentReservationRepository mantener identidad de demostración y solo preparación
  para esta variante. Sin capacidad de Mail, numeración, PDF o subida. Evitar tanto la reserva simulada
  de Jornada como perder el aislamiento del archivo al pasar una autoridad normal no disponible.
  Sin exportación desde esta práctica. Para copias sigue existiendo el modo específico original.
- En FranAlonsoApp y DevelopDemoBanner identificar la práctica y el reinicio al relanzar sin añadir
  una fila permanente. Mensaje agrupado, legible y localizado ES/EN. Previews con acceso y mostrador,
  Large, XXX Large y AX 5. Revisar jerarquía, orden, nombres, objetivos, contraste y límites en la hoja real
  del simulador. Corregir obstáculos reproducibles del recorrido en su superficie y registrar deuda.
- Swift Testing RED/GREEN en ApplicationLaunchPlanTests y CounterCheckoutTests. Preparar con la composición
  real del ensayo, sin inyectar catálogo desde la prueba. Verificar selección, categorías, 2 → 6 → 5,
  descuentos de prueba reversibles, cancelar y volver, dos pagos por 70,70 €, solicitudes de ticket
  y factura sin ficha, saldo 2. Interrumpir y reabrir operaciones dentro de la sesión, comprobar reintentos
  y conciliación con otra lectura y restauración en memoria. Comprobar relanzamiento limpio por separado.
  Foco, regresión Develop, ambos builds de pruebas, diagnósticos, validadores y POST independientes.
- Reversión retirando el argumento y su variante aislada. No cambiar datos reales, esquema, configuración,
  reglas de descuentos o series, motores live, firma ni distribución. Sin cierre, Git ni mutación de Linear.
  La práctica no prueba persistencia al finalizar el proceso ni sustituye el ensayo físico.

[Spec 20](../specs/20_stock_first_roadmap.md), [guía](20-7-guia-fran.md), ADR 0001–5, 0008, 0011,
0021–23, 0025–26, 0029–30, 0032 y 0035–36. Sin dependencias ni API nueva. Apple
[configuración en memoria](https://developer.apple.com/documentation/swiftdata/modelconfiguration/isstoredinmemoryonly)
y [agrupación de accesibilidad](https://developer.apple.com/documentation/swiftui/view/accessibilityelement(children:)).

## Ajuste de lectura de la fila de inventario

02_42_52_567 de «Practica Mostrador Fran» reproduce el mismo nombre dos veces en pantalla y en el
botón combinado al coincidir el único concepto con el producto. En ProductRow representar el nombre
una sola vez cuando haya un único precio con el mismo texto. Mantener el PVP localizado y su énfasis,
el saldo, el nombre si difiere y todos los nombres cuando hay varios precios. Sin normalizar mayúsculas
o acentos. Evitar ocultar todos los conceptos o cambiar la muestra para enmascarar el problema.
Solo presentación, sin modificar el índice ni el catálogo. Validar visualmente en los tres tamaños,
comparar la jerarquía al relanzar y ejecutar InventoryListTests. Actualizar la matriz de inventario.

## Texto del selector, la línea y el documento

El ensayo reproduce «Retirar servicio Champú Brisa 250 ml» y, tras guardar el ticket, vuelve a
mostrar «Seleccionar documento» (02_46_37_678). El mismo botón permite acceder a la solicitud guardada.
Ajustar solo los recursos ES/EN de estas superficies de venta. Nombrar servicio o producto en el
selector, retirar una línea del borrador y mostrar los descuentos por línea. Tras el pago indicar
que se puede preparar o consultar el documento sin insinuar que haya que repetir la solicitud.
No inferir emisión ni cambiar el estado de la venta. Se descarta añadir un estado en memoria que
podría desincronizarse de la solicitud guardada. Revisar variantes y repetir el recorrido afectado.

## Contraste y etiquetas tras el ensayo

Mantener el botón de retirada destructivo, su tamaño y el nombre completo. Usar errorInk en su
texto y textPrimary para las cabeceras de catálogo, descuento global e importes. El rojo nativo y
los títulos secundarios en Large claro no alcanzaban 4,5 a 1. Medir los tres tamaños tras el ajuste
y comprobar el detalle de Historial que comparte los importes. Corregir también el reintento del
selector y el aviso al descartar una venta entera para incluir las líneas de producto.

En el detalle de Historial, 030306 dejó otra cabecera a 3,67 a 1 que solo mencionaba servicios.
Para las ventas cerradas y anuladas reutilizar el mismo título de servicios y productos del mostrador
y textPrimary. Mantener el rasgo de cabecera y el orden del formulario. Revisar ambos estados en
los tres tamaños y repetir las pruebas de historial. PLU-84 conserva la validación física.
