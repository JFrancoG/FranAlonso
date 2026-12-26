# 20.7 · Preparar Fran Práctica para iPad

26 de diciembre de 2026 · [ADR 0037](../ADRs/0037-standalone-counter-practice.md).
Base 9ce7d14. PLU-112 y PLU-25 abiertos. Entrega parcial de demo, sin distribución.
Referencia de Xcode MCP, Swift 6 estricto, mínimo 27.0, iPad mini A20 Pro simulado 27.2.
Regresión anterior 3500/3500. No hay un iPad de destino conectado.

## Propuesta

- Proyecto de iPad en Practice, un esquema, un producto Debug-Develop y un archivo de firma
  local opcional ignorado. Resolver paquetes con el mismo bloqueo de versiones. Incluir los
  archivos de FranAlonso mediante grupos sincronizados, salvo el nombre localizado del producto.
  Conservar los permisos locales y el icono de Develop. Sin modificar el proyecto original,
  sus argumentos ni su catálogo de InfoPlist. No copiar los plist de Firebase.
- En ApplicationLaunchPlan, separar por compilación la selección de práctica. Usar una
  comprobación de compilación en una fuente propia del proyecto. Rechazar cualquier argumento
  reservado, identificador o entorno incorrectos y configuración Firebase incluso sin argumentos.
  Mantener el rechazo en Debug-Develop ordinario de una identidad exclusiva de práctica.
  No cambiar ni omitir la autenticación sintética. Usar la misma composición de 20.7.
- TDD con Swift Testing en el target habitual. Probar identidad, entorno, argumentos,
  Firebase y bootstrap. Verificar estáticamente el producto, compilación y esquema, los paquetes
  y la exclusión de firma privada. Ejecutar regresión y compilar para pruebas en los dos esquemas
  habituales. En el proyecto independiente, construir en simulador y arm64 con Xcode MCP, verificar
  Info.plist, ausencia de GoogleService-Info, firma y perfil si existen. Ensayar el lanzamiento
  sin argumentos y la reapertura en simulador. Sin alta automática, cambios de portal ni instalación física.
- PLU-101 y PLU-91. BillingScreen mostró Cerrar con un marco de 74 × 36 pt. Hacer explícito
  el mínimo de 44 × 44 pt en el contenido del botón de barra como en BillingArchiveScreen.
  Conservar Cancelar o Cerrar, rol, posición, acciones y retorno. Revisar contraste de títulos
  de la misma hoja y corregir muestras insuficientes con textPrimary. Comprobar Large, XXX Large
  y AX 5, localización, jerarquía, desplazamiento al total y cierre efectivo donde sea posible.
  No inferir el área operable de un marco ni certificar ayudas sin medición física.
- Reversión retirando la variante y el ajuste localizado de presentación. Riesgos de deriva de
  paquetes, perfil incompatible, identidad ambigua y confundir el ensayo con datos de negocio.
  Ver [decisión y alternativas](../ADRs/0037-standalone-counter-practice.md). Sin dependencias nuevas,
  cambios de datos, cuentas, facturación, TestFlight, Git remoto ni cambios de estado.

## Ajuste de firma y recursos de instalación

El intento manual no admite el perfil local gestionado por Xcode. Jesús autorizó el 26 de diciembre
la firma automática solo para esta demo en el equipo actual con destino genérico. Permite consultar
Apple Developer y crear o actualizar el identificador y perfil de la demo. Se mantiene la exclusión de
registro de dispositivos, instalación física, distribución y servicios de la app. Usar el equipo en
LocalSigning.xcconfig ignorado. No almacenar identificadores privados de perfil en el proyecto.
El simulador confirmó que Xcode actualiza el nombre en el catálogo InfoPlist compartido. Separar
ese catálogo mediante excepción de pertenencia. Probar igualdad de los permisos ES/EN, nombres
independientes y configuración de firma. Conservar los tres cambios locales del proyecto normal.

## Preparación local para Jesús

1. Abrir [FranPractica.xcodeproj](../../Practice/FranPractica.xcodeproj) en Xcode con esquema
   FranPractica, único Debug-Develop. Para simulador elegir un iPad con iPadOS 27 o posterior.
   No heredar los argumentos de Jornada ni del ensayo de copias.
2. Para preparar el binario de desarrollo usar en el Mac el archivo privado
   `Practice/LocalSigning.xcconfig`, ignorado por Git. Definir solo
   `DEVELOPMENT_TEAM[sdk=iphoneos*]` con el equipo autorizado. Comprobar el nombre, la identidad
   y el destino genérico **Any iOS Device (arm64)** antes de compilar. Detenerse ante registros
   de dispositivos o cambios en otros productos. No compartir perfil, identificadores ni paquete.
3. Comprobar firma de desarrollo, caducidad, perfil, permisos de dispositivos, versión mínima, nombre
   y ausencia de GoogleService-Info.plist. La firma de simulador no sirve para instalar en el iPad.
   [Preparación de dispositivos en Xcode](https://developer.apple.com/documentation/xcode/running-your-app-on-simulated-or-physical-devices).
4. Antes de instalar con permiso, verificar en privado que es el iPad de Fran, su versión real de
   iPadOS, enlace al Mac, modo de desarrollador y pertenencia al perfil de este paquete. Si falta
   el dispositivo o ha caducado el perfil, detenerse. La autorización de firma no incluye registrarlo.
   No borrar ni reemplazar otra app. No usar la vía de TestFlight con esta variante.
5. Con el iPad ya autorizado e instalado, desconectar el Mac. Tocar **Fran Práctica**. Comprobar
   el aviso antes de iniciar sesión con el [acceso sintético de 08.8a](08-8a-demo-runbook.md).
   En caso de error no iniciar sesión en otra app. Comprobar dos envases y ninguna venta.
   Seguir la [guía](20-7-guia-fran.md), pasar a inicio, volver y comprobar que la venta sigue
   si el proceso continúa vivo. Finalizar el proceso y volver a abrir. Deben desaparecer las ventas
   y reaparecer los dos envases. La recuperación de datos reales se valida por separado.
6. Repetir con letra máxima, VoiceOver y teclado. Desplazarse hasta el total, cerrar y reabrir
   la solicitud pendiente. Verificar el foco y el área operable de Cerrar y Cancelar. Registrar
   modelo, versión, compilación, acción y resultado, sin identificadores privados ni datos del salón.

## Evidencia del paquete de desarrollo

Xcode MCP, 26 de diciembre de 2026. SDK 27.3. Compilaciones de Debug-Develop sin destino físico
seleccionado. Se comprobó el producto tras la separación de catálogos y el cambio de firma.

| Comprobación | Resultado |
|---|---|
| Producto | FranPractica.app, nombre visible Fran Práctica, 1.0.0 (1). Identificador de ADR 0037. |
| Dispositivo | BuildProject 072038 y 073231 sobre Any iOS Device (arm64), plataforma iPhoneOS, familia 2, mínimo 27.0, cuatro orientaciones. |
| Firma | Verificación estricta de codesign, identidad de app y equipo coincidentes con perfil de desarrollo. Caducidad del perfil el 14 de diciembre de 2027 UTC. Pertenencia del iPad de Fran sin comprobar. |
| Simulador | BuildProject 072106 y 073244 en iPad mini A20 Pro con iPadOS 27.2. Paquete para simulador separado. |
| Recursos | Cuatro plantillas, permisos de Face ID, micrófono y reconocimiento de voz en ES/EN. No hay un nombre localizado que oculte el del paquete. Sin GoogleService-Info.plist. |
| Dependencias | Los módulos Firebase del proyecto original siguen enlazados. La práctica no inicializa el proveedor. Sin fase de subida. Este control no mide tráfico de red. |

Los builds de la demo informan de un aviso de extracción de metadatos de AppIntents cada uno.
La segunda pareja incluye el ajuste visual del [número de documento](../accessibility/evidence/13-12-sale-closure-workday.md).
Se volvió a verificar la firma del último paquete. El recorrido del simulador corresponde a la primera
pareja. El valor ajustado solo se muestra con numeración en el flujo integrado, ajeno a la práctica.
El paquete firmado y el perfil embebido se conservan únicamente en el Mac, fuera de Git.
Los identificadores de dispositivos, perfiles y equipo local no se copian al registro.
No hay instalación, ejecución física, medición de rendimiento, prueba de dictado ni distribución.

## Recorrido del simulador

Sesión Xcode MCP «Practica Icono iPad», 26 de diciembre, iPad mini A20 Pro 27.2.
Instalación y lanzamiento del producto separado sin argumentos. Se observó el aviso de práctica
antes de usar el acceso sintético. Se conservan solo las referencias locales de las capturas.

| Operación | Resultado | Hora local |
|---|---|---|
| Inicio | Dos envases, ninguna venta | 07_22_46_629, 07_22_55_414 |
| Venta | Un champú, total de 15,50 € visible al desplazar | 07_23_08_661 |
| Registro | Efectivo, acceso al documento | 07_23_42_258 |
| Cancelación | Salir de Documento y volver al detalle pagado | 07_23_43_578, 07_23_48_192 |
| Nueva apertura | Guardar la solicitud de ticket, sin emitir | 07_23_51_048, 07_23_54_720 |
| Cierre | Volver al detalle, venta pendiente de documento y un envase | 07_24_02_063, 07_24_03_284, 07_24_04_531 |

Los avisos de respuesta háptica del teclado pertenecen al simulador. La primera captura del segundo
lanzamiento mostró la pantalla de inicio del sistema. Por sí sola no acredita el reinicio.

En una segunda sesión de simulador, «Practica Reinicio iPad», se activó por su identificador el
producto ya instalado sin argumentos adicionales ni nueva instalación. La jerarquía identificó un
proceso distinto. Tras el acceso ficticio quedaron dos envases (07_25_20_930) y ninguna venta
pendiente (07_25_21_564). La sesión sin workspace informó NotRun como estado de depuración.
La comprobación se basa en las capturas y en la identidad del proceso en la jerarquía. Se cerraron
ambas sesiones de Xcode. No se pulsó el icono en un iPad físico.
