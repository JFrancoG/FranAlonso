# 20.7 · Accesibilidad de inventario, catálogo y facturación

17 de diciembre de 2026. Jesús pide continuar el QA local. Base main 4552837, trabajo anterior preservado.
108 tareas en Linear en lectura. PLU-112 en curso, sin tarea propia de 20.7. PLU-54, 57, 65, 67 y 101
siguen pendientes. Develop 3289/3289 dos veces, ambos esquemas para pruebas con dos avisos AppIntents
cada uno. Xcode MCP 27.3, destino de la app 27.0, Swift 6 estricto. Simuladores 27.2.

## Propuesta acotada

Las muestras AX 5 ES beforeproduct2 y beforeservice2 muestran «Nuevo» en las dos altas.
beforelink2 muestra «Editar» y beforeservice2 recorta el ejemplo del nombre. El ajuste y el
documento solo muestran la opción elegida. Cambiar a ticket limpia el destinatario fiscal
y pasar al tipo profesional retira el vínculo del borrador, sin explicación previa en el selector.

1. En ProductFormScreen y ServiceFormScreen conservar el título completo existente y usar la barra
   compacta cuando el tamaño sea accesible o el espacio estrecho lo exija. Comprobar alta y edición.
   Conservar iconos, etiquetas, ayudas y acciones. En ServiceFormContent evitar el ejemplo truncado
   con texto accesible, dejando el nombre de campo persistente y etiqueta accesible.
2. En StockAdjustmentContent, ServiceFormContent y BillingSelectionContent mostrar las dos opciones
   de sentido, tipo, moneda y documento en filas nativas de Picker inline con nombres completos,
   encabezados, 44 pt mínimos y ajuste multilínea. Conservar los valores tipados, bindings,
   desactivación, orden de campos y semántica. Si es necesario separar las secciones o mantener
   el menú en tamaños estándar. No replicar los roles con gestos ni depender solo del color.
   Mantener la navegación al catálogo de productos vinculables. Añadir previews deterministas
   de las secciones de selección cuando queden fuera del encuadre de pantalla.
3. Explicar en ES/EN que la salida por consumo compartido se registra al terminar el envase.
   Hacer visible antes del cambio la pérdida del vínculo al pasar a profesional y la limpieza
   del destinatario al pasar a ticket, solo en los estados de edición relevantes. Reutilizar el
   estado actual de presentación. No cambiar las transiciones ni emitir anuncios en cada pulsación.
   Localizable.xcstrings y LocalizationInventory.json. Alternativas descartadas por alcance o riesgo
   de ocultar información, reducir letra, menús nuevos a medida, diálogos que cambien las operaciones
   y retener datos después de cambiar a ticket. Revisar crecimiento vertical y desplazamiento.
4. Caracterizar primero con Swift Testing la retirada de un solo envase y la transición factura
   a ticket en StockAdjustmentViewModelTests y BillingSelectionViewModelTests. Reutilizar pruebas
   de vínculo de servicio y de formularios. Comprobar fallo de inventario antes de añadir textos.
   Validar con Xcode MCP las muestras Large, XXX Large y AX 5, ES/EN, claros y oscuros, regresión
   focalizada y completa Develop, compilación para pruebas de ambos esquemas, diagnóstico y logs.
   Estilo, localización, gobernanza, POST técnico y accesible independientes. Documentar evidencia
   por flujo y los límites manuales en la matriz y en fase 20.

Revertir solo los cambios de esta continuación. No modificar Domain, Data, operaciones, activación
live, configuración, dependencias, facturación real ni distribución. Incorporar el feedback de Fran
a las guías de 20.1 y 20.7 y al plan. Sin introducir categorías protegidas, editor o cambios de
esquema. Sin entrega Git, cambio de estado ni cierre de 20.7.

[18](../specs/18_qa_release.md), [20](../specs/20_stock_first_roadmap.md), ADR 0001, 0003, 0005,
0011, 0022, 0026, 0029, 0035 y 0036. Apple vía Cupertino,
[InlinePickerStyle](https://developer.apple.com/documentation/swiftui/inlinepickerstyle)
y [título de navegación](https://developer.apple.com/documentation/swiftui/view/navigationbartitledisplaymode(_:)).
En la primera iteración la fila del Picker repitió el encabezado. Mantener el rótulo y ocultar la
repetición visual con [labelsHidden](https://developer.apple.com/documentation/swiftui/view/labelshidden())
según la consulta complementaria en Cupertino. Confirmar la lectura en dispositivo.
Precedente local en SaleWorkflowSection. Capturas iniciales en FranAlonso-20.7-areas fuera de Git.

## Ajuste incremental tras operar el simulador

Fran QA Forms de Jornada en iPad Air M4 11, 27.2. En las jerarquías 23_26_50_663 y 23_26_54_851
Factura cambia de centro de y 659 a 711 al aparecer la advertencia y el centro anterior pasa a
Ticket. En 23_26_00_614 y 23_26_04_571 sucede a la inversa con Profesional y Producto. Dos toques
consecutivos en el mismo punto pueden cambiar de opción. Cada fila mide 74 pt y se desplaza 52.

Mantener en ServiceFormContent y BillingSelectionContent una explicación breve y estable antes
del selector durante la edición, con ambos valores. Texto condicional en ES/EN que describa la
transición de Producto a Profesional y de Factura a Ticket sin presuponer que hay datos. Sin aviso
al recuperar un documento existente. Reutilizar canEdit e isEditing y las claves de esta propuesta.
Evitar huecos vacíos, retrasos o colocar el aviso después de la acción. El consejo de consumo ya
aparece debajo y se conserva. Mismas fuentes y límites. No modificar ViewModels ni las operaciones.
Repetir previews de estados afectados, jerarquía y toques repetidos en cada selector en la demo
sintética sin guardar, pruebas y compilaciones antes de POST. Cobertura previa de las transiciones
en las 52 pruebas de caracterización. La selección por coordenadas se comprueba en simulador.
