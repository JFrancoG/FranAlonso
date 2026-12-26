# ADR 0037 — Práctica local de mostrador desde el icono del iPad

## Estado

Aceptado por el propietario el 26 de diciembre de 2026 para 20.7. Excepción limitada al
arranque de la práctica independiente. Sin autorización de distribución, alta de dispositivos
ni servicios live.

## Contexto y alternativas

En el producto normal, [ADR 0025](0025-develop-only-auth-root-error-fixtures.md) conserva el
arranque ordinario sin argumentos. Abrir la app desde el icono no reproduce los argumentos de
Xcode. Confiar en un esquema obligaría a mantener el Mac y abrir después el icono normal podría
iniciar el entorno habitual. Cambiar el comportamiento por defecto de Develop, guardar una
preferencia o aceptar un enlace externo mezclaría los dos usos.

## Decisión

- Mantener la selección actual de [ADR 0030](0030-reusable-demo-and-early-foundation-models.md)
  en los productos ordinarios. Añadir un proyecto pequeño de iPad, con un solo producto y una
  sola configuración Debug-Develop. Comparte las fuentes, los recursos de negocio y las versiones
  de paquetes de la app. Icono de Develop con nombre **Fran Práctica**. Identificador exclusivo
  `com.plusprojects.FranAlonso.develop.practice`.
- Solo para este producto, la intención es explícita en la compilación. Se exige DEBUG,
  FRANALONSO_AUTH_FIXTURE y FRANALONSO_COUNTER_PRACTICE, entorno develop, identidad exacta,
  ausencia del plist de Firebase y ausencia de opciones reservadas de lanzamiento. Una discrepancia
  de configuración impide compilar o selecciona el error de arranque antes del bootstrap. Nunca
  recurre a live. No se habilita mediante ajustes de usuario ni argumentos del producto normal.
- ApplicationLaunchPlan sigue siendo la única decisión del proceso. Permitir exclusivamente el
  ensayo en memoria `counterPractice`, con acceso sintético, sin ficha, credenciales reales,
  telemetría, sincronización, Mail, emisión, reserva, exportación ni persistencia del salón. Cada
  nuevo proceso empieza de cero. El perfil de copias se mantiene independiente.
- Sin matriz de Release, fases de configuración Firebase, subida de símbolos ni archivo de
  distribución. El propietario autorizó la firma automática de desarrollo para este identificador y
  el equipo actual con destino genérico, incluido gestionar su perfil. Sin registrar dispositivos.
  La prueba en destino requiere comprobar la inclusión del iPad en el perfil y su compatibilidad.

## Consecuencias y recuperación

El producto separado evita reemplazar las apps habituales. Hay que vigilar la paridad de paquetes,
ajustes y recursos compartidos. Verificar los dos binarios, el lanzamiento desde cero, los casos
ambiguos y la exclusión de la variante en las configuraciones normales. La firma por sí sola no
acredita instalación. Retirar el proyecto y su ruta exclusiva no requiere migrar datos. Mantener
las pruebas del producto normal. [Propuesta y validación](../progress/20-7-demo-ipad.md).

## Fuentes

- [Apple, ejecución en simulador y dispositivo y firma de desarrollo](https://developer.apple.com/documentation/xcode/running-your-app-on-simulated-or-physical-devices).
- [Apple, configuración de compilación](https://developer.apple.com/documentation/xcode/adding-a-build-configuration-file-to-your-project).
- [ADR 0023](0023-develop-only-non-live-auth-fixture.md), [ADR 0035](0035-stock-and-manual-billing-first.md)
  y [spec de la fase 20](../specs/20_stock_first_roadmap.md).
