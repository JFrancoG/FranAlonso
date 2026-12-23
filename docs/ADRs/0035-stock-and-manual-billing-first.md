# ADR 0035 — Primera entrega: inventario y facturación manual sin fichero de clientes

## Estado

Aceptado para la **hoja de ruta** el 4 de noviembre de 2026. Tras hablar con Fran, el propietario precisó el corte:
«Inventario y facturación manual en la app». No es aceptación de un diseño técnico, de una emisión fiscal, de una
activación remota ni de una distribución. El [índice SDD](../specs/00_index.md) fija el orden de ejecución.

## Contexto

En la aplicación anterior, según el diagnóstico comunicado por el propietario, una operación lenta o fallida podía
sobrescribir una ficha válida con un usuario vacío. Fran ha vaciado aquel fichero de clientes. Lo que más le cuesta
reconstruir es la última receta de una visita: hoy la apunta en su agenda del iPad, en la fecha en que viene la persona.
Para cobrar introduce a mano los datos del ticket o de la factura. Le interesa controlar el stock; para nombres de
marcas o productos en inglés prefiere escribir o seleccionar. El incidente describe la app anterior, no un defecto
demostrado de esta reconstrucción.

## Decisión y alternativas

| Alternativa | Por qué |
|---|---|
| Mantener la demo integrada como siguiente objetivo (0030) | Reutiliza la inversión, pero vuelve a pedir confianza en las fichas antes de resolver el trabajo que Fran quiere hacer hoy. |
| Entregar solo stock y facturar fuera | Reduce dependencias; dejaría fuera la facturación manual que el propietario ha confirmado para la primera versión. |
| **Entregar stock y facturación manual; después ampliar** | Fran puede contar productos y expedir documentos en la misma app desde una base sin clientes. A cambio, numeración real, fiscalidad y recuperación pasan al camino crítico. |

1. **Primera versión de uso real (V1).** En el iPad: alta/búsqueda/selección por texto de productos, consulta y ajuste
   de existencias; venta sin ficha, cobro registrado, elección manual de ticket o factura, destinatario escrito cuando
   corresponda, PDF recuperable y entrega por el canal acordado. Reutilizar los servicios, líneas, stock y numeración
   existentes. Facturar no crea una ficha ni reutiliza los datos para futuras visitas. No se solicita firma de alta de
   cliente, acceso a la agenda, micrófono ni Foundation Models para operar. El operador sigue autenticado.
2. **La agenda del iPad sigue siendo el registro de recetas de Fran.** V1 no lee, importa, copia ni modifica sus citas
   o recetas. La ausencia de CRM elimina ese trámite de alta en este flujo; no convierte el documento fiscal en anónimo
   ni zanja la privacidad de una futura receta asociable a una persona. La política de ficha firmada de
   [ADR 0028](0028-client-signed-information-and-photo-authorization.md) sigue vigente cuando se abra esa feature.
3. **Después de entregar y escuchar a Fran**, retomar la aplicación integrada con datos sintéticos: recetas por visita
   con historial y recuperación verificable, ficha opcional para la operación, servicios, venta, stock, documentos,
   informes y agenda demo. Afinar dictado y propuestas de Foundation Models en tareas donde ayuden; Fran revisa y guarda.
   El ensayo de calidad precede a la nueva demo. La sustitución de la agenda y la incorporación de datos reales requieren
   una decisión posterior con Fran. No se migran clientes borrados ni se abandona V1 para preparar la demo.
4. Mantener una sola aplicación y sus contratos. Delimitar y probar qué rutas y operaciones se exponen en V1.
   La evidencia integral antes de uso real abarca todo lo alcanzable y sus dependencias compartidas; el resto conserva
   deuda vinculada para su propia entrega. Ocultar una pestaña sin impedir la entrada por otras vías no basta.

## Consecuencias y reversibilidad

- Se sustituye **solo el orden pendiente y el perímetro de la primera entrega** de
  [0030](0030-reusable-demo-and-early-foundation-models.md) y la adscripción de la voz a la primera entrega de
  [0010](0010-on-device-assistant-provider-strategy.md). La demo Develop aislada y su adelanto textual siguen siendo
  reutilizables. 08.9, 14, 15 y el resto de 16 conservan su alcance. 19 sigue siendo opcional tras la entrega integrada.
- Se adelantan las partes aplicables de 17 y 18; no se declaran cerradas para el producto completo. Continúan vigentes
  [0022](0022-native-ios-wcag22-accessibility.md) y [0029](0029-progressive-accessibility-validation.md).
  [0008](0008-atomic-billing-numbering.md) exige autoridad remota para número definitivo; la compensación de stock
  de [0034](0034-sale-stock-compensation.md) no sustituye una rectificación fiscal.
- La verificación fiscal con la asesoría y la recuperación real pueden retrasar V1. No sustituirlas por numeración demo
  o una promesa de copia. Si Fran cambia el corte, registrar la nueva decisión antes de modificar el plan.
- Recuperar módulos por flujo, sin renumerar tickets/subfases, borrar modelos publicados, alterar datos del piloto ni
  reescribir ADR aceptados. No se decide aquí un nuevo backend, proveedor, mecanismo de backup o importación.

## Validación

La [spec de entregas](../specs/20_stock_first_roadmap.md) define los recorridos, requisitos de salida y qué comprobar
para cada ampliación. La prueba decisiva de V1 parte de cero fichas: inventariar, cobrar y recuperar tanto un ticket
como una factura después de un corte. La demo posterior debe demostrar que una lectura fallida o respuesta tardía no
puede borrar la última receta confirmada. Ninguno de esos resultados se da por conseguido con este ADR.
