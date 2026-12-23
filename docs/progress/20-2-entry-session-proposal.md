# 20.2 · Entrada y sesión del mostrador

17 de diciembre de 2026. El propietario pide avanzar con 20.2 en paralelo a las respuestas pendientes de
[20.1](20-1-counter-workflow.md). La [spec 20](../specs/20_stock_first_roadmap.md) y el
[plan de entrega](20-plan-entrega-fran.md) ya fijan el objetivo. La clasificación, las unidades y la
numeración del salón no condicionan estas decisiones.

## Alcance propuesto

1. **Entrada.** En composición normal, tras autorizar al titular, abrir Inventario. Cuatro pestañas adaptables
   en orden Inventario, Cobrar, Histórico y Servicios. Acceso directo a las listas actuales de productos y
   servicios, Jornada para registrar ventas y el histórico de ventas. Mantener el cierre de sesión en cada pila
   sin desplazar el alta. Histórico aún muestra referencias, el PDF recuperable pertenece a 20.5.
2. **Límites.** Un perfil explícito de App determina las secciones posibles y la capacidad de consultar
   clientes. Conservar la navegación integrada de cinco pestañas con inicio en Jornada en las demos y fixtures
   aisladas de Develop. La composición normal en ambos esquemas usa el mostrador. No añadir argumentos
   ni permitir que una selección inválida active Clientes, Catálogo integrado o Informes. Mantener
   inaccesibles agenda, consentimientos y asistente general. No iniciar dictado, micrófono o motores remotos.
   En la venta, histórico, detalle y prellenado de facturación del mostrador, omitir la consulta opcional de
   fichas incluso si una venta conserva un ID antiguo. No borrar el vínculo ni alterar documentos existentes.
3. **Arranque.** Sustituir el aborto de `FranAlonsoApp.init` ante un error de composición por una única instancia
   observable compartida por las ventanas, aislada al actor principal. Abrir una vez y, solo ante fallo, ofrecer
   reintento explícito de la misma composición. Mostrar error neutro localizado, sin exponer errores internos.
   Nunca sustituir el contenedor fallido por uno vacío o de demo, ni borrar, reclamar o regenerar datos.
   Inyectar contenedor y dependencias únicamente tras éxito. Conservar el plan inmutable de lanzamiento y
   separar la configuración de Firebase del reintento local. El delegado sigue configurando Firebase una vez
   en la ruta normal, incluso si falla la composición. Solo con contenedor y configuración correcta se enlazan
   Auth y los motores inactivos. El reintento local no repite el bootstrap ni cambia de ruta.
   Conservar el fallo cerrado de configuración inválida.
4. **Sesión.** Mantener la raíz autenticada y su identidad protegida. Login, restauración, biometría, denegación
   y logout siguen bajo 06 y ADR 0021. Una sesión nueva parte de Inventario sin reutilizar pestaña o modal del
   titular anterior. Las comprobaciones de almacén vacío abarcan el esquema actual, no una lista histórica fija.

## Cambios mínimos y alternativas

- App y composición. `FranAlonsoApp`, modelo de arranque y estado de fallo, `ApplicationComposition` si se necesita
  para la inyección de pruebas, `AppDependencies`, fábricas de ventas y facturación y `BillingDocumentComposition`.
  Pasar la capacidad de consulta opcional a los ViewModels existentes sin duplicar repositorios ni modificar
  Domain o Data. Las dependencias compartidas de la demo se mantienen separadas del perfil normal.
- Navegación. `AppSection`, `AppShellViewModel`, `AppShellScreen`, punto de entrada autenticado si procede,
  previews sintéticas, textos EN/ES de `Localizable.xcstrings`, pruebas y matriz de accesibilidad del flujo.
  Reutilizar las pantallas con su propia pila. Ocultar pestañas dejando las consultas secundarias conservaría
  acceso innecesario. Un router global o una segunda app duplicarían el flujo de sesión.
- Un fallo recuperable de apertura debe conservar el original. Un reinicio automático en bucle o un almacén
  alternativo harían difícil distinguir un fallo de una instalación nueva. Reversión mediante retirada de
  estos cambios locales, sin migración, modificaciones del esquema, despliegue ni cambios de configuración.

## Pruebas y riesgos

- Swift Testing RED antes de implementar. Comprobar perfil, orden y rechazo de selecciones ajenas, independencia
  por sesión, demo preservada, cero consultas de ficha en ventas y documentos del mostrador. Inyectar fallo
  de apertura, reintento fallido, éxito y reintento posterior ignorado. Comprobar identidad de contenedor y
  ausencia de sustitución. Añadir o reutilizar pruebas de almacén vacío, datos previos, error de lectura,
  cuenta distinta, resultado tardío, revocación y logout. Simular bootstrap ya configurado antes del reintento
  local y verificar que no se repite. Suspender el inspector de almacén vacío, cancelar antes de resolverlo y
  comprobar con un doble que no se escribe el vínculo en Keychain. No prometer deshacer una escritura ya
  aceptada. Sin credenciales, servicios ni datos de salón.
- Xcode MCP para GREEN, regresión de composición, sesión, ventas y facturación, builds Develop y Production,
  diagnósticos y suite completa. Revisar iPad en anchuras regular y compacta, controles de alta y salida,
  Dynamic Type Large, XXX Large y AX 5, RTL, contraste, foco de error y lectura con ayudas. Separar evidencia
  estática, previews, pruebas y dispositivo. El simulador no acredita el iPad de Fran ni restauración real.
- Fuera de alcance quedan 20.3–20.8, rediseño de Jornada, nuevos permisos, fixtures, publicación, cambios de
  configuración previos y activación de Firebase, sync, correo o numeración. No cerrar 20.1 ni 20.2 con la propuesta.

## Evidencia y autoridad

En `main` local, HEAD `4552837`, se preservan cambios previos de planificación, nombre y demo activa en el
esquema Develop. [PLU-112](https://linear.app/plusprojects/issue/PLU-112) y [PLU-25](https://linear.app/plusprojects/issue/PLU-25)
siguen In Progress. Sin issue 20.2 al consultar. Xcode 27.3 (27C47), SDK 27.3, mínimo 27.0, Swift 6, concurrencia
completa. Baseline Develop en iPad Air de 11 pulgadas M4 simulado, iPadOS 27.2. Build para pruebas correcta,
dos avisos conocidos AppIntents en el log, 117/117 ejecuciones focales previas sin omisiones.

Se aplican [sesión](../specs/06_auth_session.md), [navegación](../specs/07_design_system_navigation.md),
ADR 0011, 0019–0023, 0029, 0030 y 0035–0036. Fuentes de Apple sobre
[selección de pestañas](https://developer.apple.com/documentation/swiftui/tabview),
[identidad de vistas](https://developer.apple.com/documentation/swiftui/view/id%28_%3A%29) y
[apertura de ModelContainer](https://developer.apple.com/documentation/swiftdata/modelcontainer).

## Revisión focal de 20.2 · Identidad sustituida durante la inspección

La [raíz](../../FranAlonso/App/Presentation/Authentication/AuthenticationRootViewModel.swift) ya descarta
resultados tardíos, pero [Keychain](../../FranAlonso/Features/Authentication/Data/Adapters/KeychainLocalPrincipalDataSource.swift)
podría recibir el alta antes de que SwiftUI cancele la tarea. [ADR 0021](../ADRs/0021-local-store-principal-authorization.md)
exige prueba vigente. La [cancelación de tareas](https://developer.apple.com/documentation/swift/task/checkcancellation%28%29)
por sí sola no comprueba el estado del proveedor.

- Primero reproducir con la raíz y el adaptador reales, proveedor y Keychain sintéticos. Suspender el inspector
  al reclamar A. Consumir B o sesión vacía sin cancelar la tarea de autorización ni depender de la vista.
  Reanudar y exigir cero altas y acceso cerrado. Control positivo con la misma identidad vigente.
- Solo si falla, pasar desde la raíz un predicado Sendable asíncrono que consulte en MainActor la revisión,
  prueba y sesión actuales y descarte logout. Propagarlo mediante `AuthorizeLocalPrincipalUseCase`,
  `LocalPrincipalAuthorizer` y la composición de `AppRuntime` al adaptador. Tras la inspección y antes de
  iniciar el alta exigir predicado vigente y tarea activa. Denegar la reclamación por defecto en simples
  revalidaciones de acceso documental. Preservar comprobaciones posteriores y la comparación ante duplicado.
  La autorización para iniciar el alta delimita la decisión. No existe rollback de una operación ya iniciada.
- Evitar temporizadores, depender de la entrega de cambios de la vista o eliminar un vínculo al cancelar.
  Sin mover Keychain al actor principal, sin alterar esquema ni permisos, sin dependencias ni nuevas rutas.
  Repetir pruebas de sesión, autorización, documentos y suite. La corrección se limita a la condición de
  identidad tardía de 20.2. Retirarla reabriría el riesgo sin modificar datos ya vinculados.
