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
