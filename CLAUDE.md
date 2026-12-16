# App de seguridad para andinistas (Cotopaxi y Chimborazo)

@docs/REQUISITOS.md
@docs/STACK.md

## Qué es

Aplicación móvil para una agrupación de guías, con dos roles:

- **Andinista:** persona que asciende. Comparte su posición, chatea y lleva el teléfono que detecta posibles caídas.
- **Rescatista:** persona de guardia en el refugio. Ve al andinista en un mapa, consulta el clima en ese punto, chatea con él y recibe las alertas.

Es una app de seguridad. Ante la duda entre comodidad y que una alerta llegue, gana la alerta.

## Funcionalidades

| Feature | Andinista | Rescatista |
|---|---|---|
| `ubicacion` | Comparte su posición | La ve en un mapa |
| `clima` | No aplica | Consulta el clima en la posición del andinista |
| `chat` | Envía y recibe mensajes | Envía y recibe mensajes |
| `caida` | Puede indicar que está bien antes del aviso | Recibe el aviso de posible caída |

## Cómo trabajar en este proyecto

1. Implementa solo lo que esté en la historia de usuario (HU) que se te indique, siguiendo este archivo y `docs/STACK.md`. Si algo contradice a una HU, PARA y consulta. Las HU están en `docs/hu/`, una por archivo.
   - Antes de trabajar en HU002, lee `docs/SENSOR.md`.
2. Si algo falta, es ambiguo o se contradice, detente y pregunta. No lo supongas.
3. Los criterios de aceptación de una HU no se modifican. Si uno no se puede cumplir, dilo.
4. Trabaja una HU a la vez. Antes de programar, presenta un plan corto con los archivos que vas a tocar y espera aprobación.
5. Los paquetes de `docs/STACK.md` están aprobados. Para cualquier otro, explica para qué sirve y espera aprobación.
6. No implementes nada que dependa de una decisión pendiente (ver la tabla del final). Pregunta primero.

## Stack

- **Flutter y Dart**, solo para Android. No se da soporte a iOS ni a otras plataformas.
- **flutter_bloc** para el estado compartido; `setState` solo para estado local de un widget
- **Supabase** como BaaS: base de datos y tiempo real, con su propio cliente
- **Dio** solo para la API de clima, con timeouts configurados en un solo lugar
- **Clean Architecture con Vertical Slicing**

El detalle está en `docs/STACK.md`.

## Arquitectura

```text
lib/
├── core/                  # Red, errores, permisos, tema y configuración
└── features/
    └── <feature>/         # ubicacion, clima, chat, caida
        ├── data/          # DataSources, modelos, implementación de repositorios
        ├── domain/        # Entidades, contratos de repositorios, casos de uso
        └── presentation/  # BLoC, pantallas, widgets
```

- `domain` es Dart puro: no importa Flutter, Supabase, Dio ni plugins.
- `presentation` no accede a `data` directamente; usa los casos de uso.
- Una feature no importa archivos internos de otra. Lo compartido va en `core/`.
- GPS, acelerómetro, reloj y red van detrás de interfaces, para poder cambiar la fuente sin tocar la interfaz.

## Reglas de la detección de caídas

Un teléfono que se cae de la mochila también puede parecer una caída. Por eso nunca se avisa al rescatista sin dar antes un tiempo de respuesta.

```text
monitoreando ──(posible caída)──> cuentaRegresiva
cuentaRegresiva ──("Estoy bien")──> monitoreando     (no se avisa; mensaje del sistema en el chat)
cuentaRegresiva ──(tiempo agotado)──> enviandoAlerta
enviandoAlerta ──(servidor confirma)──> alertaEnviada
enviandoAlerta ──(falla de red)──> enviandoAlerta    (reintenta)
```

- Si el andinista no responde, la alerta se envía. El silencio nunca cuenta como "estoy bien".
- La cuenta regresiva dura 20 segundos.
- El botón "Estoy bien" debe ser grande y usable con guantes.
- Calcula el tiempo restante con la hora de inicio guardada, no contando ticks de un `Timer`: el sistema puede pausarlos.
- Guarda la alerta en el dispositivo antes de enviarla. No la muestres como enviada hasta que el servidor confirme.
- Cada alerta lleva un ID único generado en el teléfono, para que los reintentos no la dupliquen.
- La alerta incluye la última posición conocida y la hora en que se obtuvo. Si no hay posición, se envía igual.
- Los textos dicen "posible caída", nunca "caída confirmada".
- Los umbrales del sensor y la duración de la cuenta regresiva son constantes con nombre, en un solo archivo. Los umbrales aprobados están en `docs/SENSOR.md`; no uses otros valores.
- Una caída simulada sigue el mismo flujo que una real, incluido el aviso al rescatista.

## Reglas de conectividad y ubicación

- La conexión es satelital: trátala como lenta e intermitente. Toda operación de red necesita timeout y manejo de error.
- Mensajes y posiciones sin enviar se guardan localmente y se envían al volver la conexión.
- Al salir del rol se dejan de enviar posiciones: las pendientes se descartan. Una alerta de caída pendiente se sigue enviando.
- El mapa necesita conexión. No descargues zonas por adelantado.
- Muestra siempre la antigüedad de la posición ("hace 4 min"). Nunca presentes una posición vieja como actual.
- Guarda las fechas en UTC y muéstralas en hora de Ecuador continental (UTC-5).
- En el chat, distingue entre mensaje pendiente, enviado y fallido.
- Compartir posición y detectar caídas funcionan con la pantalla del andinista abierta. No implementes ejecución en segundo plano ni con la pantalla apagada.
- Si se niega o revoca un permiso, o se apaga el GPS, avisa con claridad. La app no puede aparentar que protege cuando no lo hace.
- La posición se guarda cada 15 segundos.
- Consulta el clima con las coordenadas del andinista y, si la API lo permite, con su altitud.

## Privacidad

- No se usa Supabase Auth, así que los datos no son privados: quien tenga la clave pública puede leerlos. Usa solo datos de prueba.
- Las claves de API no se escriben en el código ni se suben al repositorio.
- No registres coordenadas ni mensajes en los logs.

## Convenciones

- Interfaz y documentación en español; código (clases, variables, métodos) en inglés. Los nombres de las carpetas de features son los de la tabla.
- Archivos en `snake_case`, clases en `PascalCase`.
- Cada pantalla con datos remotos cubre los estados: cargando, con datos, vacío y error.

## Comandos

```bash
flutter pub get
dart format .
flutter analyze
flutter test
```

## Cuándo una HU está terminada

- Cumple todos sus criterios de aceptación.
- `flutter analyze` no da advertencias y `flutter test` pasa.
- Los casos de uso y los BLoC nuevos tienen pruebas unitarias pocas, simples y rápidas: lo esencial de cada escenario.
- No escribas pruebas automáticas con datos del sensor (secuencias de lecturas, umbrales, caída libre o golpe), ni pruebas de integración, ni pruebas que usen GPS, Supabase o la API de clima reales. Eso lo prueba el usuario a mano.
- Al terminar, da al usuario una lista corta de qué probar en el teléfono para cada escenario.

## Supuestos

- Se asume que hay datos móviles en los refugios y en las rutas de ascenso, aunque la señal puede cortarse.

## Decisiones pendientes

Cuando se decida una, muévela a la sección que corresponda y bórrala de aquí.

| Decisión | Propuesta inicial |
|---|---|
