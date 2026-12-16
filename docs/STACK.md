# Stack tecnológico

Ubicación de este archivo: `docs/STACK.md`. Define las tecnologías, los servicios y la base de datos. El comportamiento de la app está en `CLAUDE.md` y en las HU de `docs/hu/`.

## 1. Requisitos del enunciado

No se modifican.

- **T1.** Flutter.
- **T2.** Supabase como base de datos, y Supabase Realtime para el chat en tiempo real.
- **T3.** No se usa Supabase Auth. Los dos roles están definidos en la aplicación, con datos quemados y sin gestión completa de usuarios.
- **T4.** Un mapa sin costo de uso que no requiera activar facturación.
- **T5.** Una API de clima gratuita que permita demostrar la app el día de la defensa: sin límites muy restrictivos, sin pruebas que vencen y sin tarjeta de crédito.
- **T6.** Una arquitectura que separe responsabilidades. La interfaz no accede directamente al sensor, a Supabase ni a la API externa.
- **T7.** Supabase guarda al menos los mensajes del chat, las posiciones enviadas y los eventos detectados.

## 2. Tecnologías elegidas

| Necesidad | Elección | Paquete |
|---|---|---|
| App | Flutter y Dart | — |
| Arquitectura | Clean Architecture con Vertical Slicing | — |
| Estado | BLoC | `flutter_bloc` |
| Base de datos y tiempo real | Supabase | `supabase_flutter` |
| Mapa | OpenStreetMap | `flutter_map`, `latlong2` |
| Clima | Open-Meteo | `dio` |
| Acelerómetro | Sensor del teléfono, con gravedad | `sensors_plus` |
| Ubicación | GPS del teléfono | `geolocator` |
| Cola local de envíos pendientes | SQLite | `sqflite` |
| ID únicos generados en el teléfono | UUID | `uuid` |

- Los paquetes de esta tabla están aprobados.
- Agrega cada paquete cuando lo necesite la HU en curso, no todos al inicio.
- Dio se usa solo para Open-Meteo. Supabase usa su propio cliente.
- Cualquier paquete fuera de esta tabla requiere aprobación.

## 3. Separación de responsabilidades

```text
Pantalla ──> BLoC ──> Caso de uso ──> Repositorio (contrato)
                                            ▲
                                            │ implementa
                         Repositorio (data) ──> DataSource ──> Sensor / Supabase / Open-Meteo
```

- Solo los DataSources importan `supabase_flutter`, `dio`, `sensors_plus`, `geolocator` y `sqflite`.
- La inicialización de Supabase y de Dio va en `core/`.
- `flutter_map` es un widget, así que sí se usa en `presentation`.

## 4. Usuarios quemados

Se definen como constantes en un solo archivo de `core/`. No hay tabla de usuarios, registro ni contraseñas.

| ID | Rol | Nombre visible |
|---|---|---|
| `climber-1` | `climber` | Andinista |
| `rescuer-1` | `rescuer` | Rescatista |

La primera vez se elige el rol con los botones "Entrar como andinista" y "Entrar como rescatista". La app recuerda el rol hasta que el usuario presiona "Salir". Así, la misma app sirve para los dos teléfonos de la demostración.

## 5. Base de datos

Se ejecuta en el SQL Editor de Supabase. Guárdalo también en `supabase/schema.sql`.

```sql
create table public.positions (
  id uuid primary key,
  climber_id text not null,
  latitude double precision not null check (latitude between -90 and 90),
  longitude double precision not null check (longitude between -180 and 180),
  altitude_m double precision,
  accuracy_m double precision,
  recorded_at timestamptz not null,
  created_at timestamptz not null default now()
);

create table public.messages (
  id uuid primary key,
  climber_id text not null,
  sender_role text not null check (sender_role in ('climber', 'rescuer', 'system')),
  body text not null check (char_length(trim(body)) between 1 and 1000),
  sent_at timestamptz not null,
  created_at timestamptz not null default now()
);

create table public.fall_events (
  id uuid primary key,
  climber_id text not null,
  outcome text not null check (outcome in ('dismissed', 'alerted')),
  is_simulated boolean not null,
  detected_at timestamptz not null,
  resolved_at timestamptz not null,
  latitude double precision check (latitude between -90 and 90),
  longitude double precision check (longitude between -180 and 180),
  position_recorded_at timestamptz,
  created_at timestamptz not null default now(),
  check ((latitude is null) = (longitude is null))
);

create index positions_climber_idx on public.positions (climber_id, recorded_at desc);
create index messages_climber_idx on public.messages (climber_id, sent_at);
create index fall_events_climber_idx on public.fall_events (climber_id, detected_at desc);

-- Sin Supabase Auth, la app entra siempre con el rol anon.
alter table public.positions enable row level security;
alter table public.messages enable row level security;
alter table public.fall_events enable row level security;

grant select, insert on public.positions, public.messages, public.fall_events to anon;

create policy "anon lee posiciones" on public.positions for select to anon using (true);
create policy "anon crea posiciones" on public.positions for insert to anon with check (true);
create policy "anon lee mensajes" on public.messages for select to anon using (true);
create policy "anon crea mensajes" on public.messages for insert to anon with check (true);
create policy "anon lee eventos" on public.fall_events for select to anon using (true);
create policy "anon crea eventos" on public.fall_events for insert to anon with check (true);

-- Sin esto, Realtime no entrega cambios y tampoco muestra error.
alter publication supabase_realtime
  add table public.positions, public.messages, public.fall_events;
```

### Reglas de uso

- El `id` se genera en el teléfono antes del primer envío. En un reintento se reutiliza y se ignora el duplicado.
- Los registros solo se crean y se leen. No hay políticas para modificar ni borrar.
- `recorded_at`, `sent_at` y `detected_at` son la hora del teléfono, en UTC. `created_at` es la hora en que llegó al servidor; si difieren mucho, el dato estuvo en cola.
- `climber_id` siempre es `climber-1` por ahora. Permite agregar andinistas sin rediseñar las tablas.

### Eventos de caída

- Se guarda una fila cuando termina la cuenta regresiva: `dismissed` si el andinista indicó que está bien, `alerted` si no respondió.
- El rescatista solo recibe aviso de los eventos `alerted`. Los `dismissed` quedan como registro y no generan alerta.
- `is_simulated` indica si la caída vino del simulador.

### Mensajes del sistema

- Se guardan en `messages` con `sender_role = 'system'`. Los crea el teléfono del andinista.
- Si el andinista presiona "Estoy bien": "El andinista indicó que está bien."
- Si la cuenta regresiva llega a cero: "Alerta: posible caída del andinista. No respondió en 20 segundos."

### Realtime

- El chat, las posiciones y las alertas se reciben escuchando `INSERT` con Postgres Changes, con filtro por `climber_id`.
- Realtime no reenvía lo ocurrido durante una desconexión. Al abrir la pantalla y en cada reconexión, consulta las tablas y combina los resultados por `id`.

## 6. Clima: Open-Meteo

- Gratuita para uso no comercial: 600 llamadas por minuto y 10.000 por día. No hay prueba que venza.
- Endpoint: `https://api.open-meteo.com/v1/forecast`
- Parámetros: `latitude`, `longitude`, `elevation` y `current=temperature_2m,wind_speed_10m`. No pidas más datos: HU004 solo muestra temperatura y viento.
- Envía `elevation` con la altitud del GPS. Si no hay altitud, omite el parámetro: la API usa su propio modelo del terreno.
- Las horas llegan en GMT y el viento en km/h.
- Son datos de un modelo meteorológico, no de una estación en la montaña. La pantalla muestra la hora del dato.
- Muestra el crédito "Datos del clima: Open-Meteo.com".
- Consulta al abrir la pantalla o al pulsar actualizar, no con cada posición nueva.

## 7. Mapa: OpenStreetMap

- URL: `https://tile.openstreetmap.org/{z}/{x}/{y}.png`. No requiere clave ni facturación.
- Configura `userAgentPackageName` con el ID real de la app. No dejes el valor por defecto.
- Muestra siempre "© OpenStreetMap contributors" sobre el mapa.
- Está prohibido descargar zonas por adelantado o para uso sin conexión. Solo se conserva en caché lo que ya se vio.
- El servicio no garantiza disponibilidad. Si el mapa no carga, muestra igual las coordenadas, la altitud y la hora de la posición.

## 8. Configuración y claves

- `SUPABASE_URL` y `SUPABASE_PUBLISHABLE_KEY` van en `env.json`, incluido en `.gitignore`. Sube un `env.example.json` sin valores.
- Ejecuta con `flutter run --dart-define-from-file=env.json`. Usa la misma opción en `flutter build`.
- Nunca pongas en la app la clave secreta de Supabase (`service_role` o `sb_secret_...`).

## 9. Limitaciones aceptadas

- **Sin autenticación**, quien tenga la clave pública puede leer y crear registros. Es válido para la demostración con datos de prueba, no para andinistas reales.
- **Supabase Realtime no es un servicio de notificaciones push.** El rescatista recibe las alertas con la app abierta.

## 10. Antes de la defensa

- [ ] Abrir el proyecto de Supabase el día anterior: el plan gratuito lo pausa tras una semana sin actividad.
- [ ] Probar chat, posición y alerta entre dos teléfonos, con la red que se usará ese día.
- [ ] Comprobar que cargan el mapa y el clima.
- [ ] Instalar la versión release en ambos teléfonos, compilada con `env.json`.
