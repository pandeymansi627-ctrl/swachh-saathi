-- =====================================================================
-- Swachh Saathi: Supabase database setup
-- Paste this whole file into Supabase -> SQL Editor -> New query -> Run.
-- Safe to run again: it drops and recreates the app's tables.
-- =====================================================================

drop table if exists sensor_readings, tickets, inspections, complaints, profiles, toilets cascade;

-- ---------- Tables ----------
create table toilets (
  id     text primary key,
  name   text not null,
  sec    text,
  level  text check (level in ('High','Medium','Low')),
  lat    double precision,
  lng    double precision,
  kind   text,
  area   text
);

create table profiles (
  user_id  uuid primary key references auth.users on delete cascade,
  staff_id text unique not null,
  name     text not null,
  role     text not null check (role in ('Cleaner','Supervisor','Admin'))
);

create table complaints (
  id          bigint generated always as identity primary key,
  toilet_id   text not null references toilets(id),
  category    text not null check (category in ('No water','Bad smell','Dirty toilet','No soap/tissue','Wet floor','Broken lock','No light','Bin full')),
  mode        text not null,
  phone       text,
  client_ref  text,
  status      text not null default 'open' check (status in ('open','fixed')),
  created_at  timestamptz not null default now(),
  fixed_at    timestamptz
);

create table inspections (
  id            bigint generated always as identity primary key,
  toilet_id     text not null references toilets(id),
  cleaner_id    text,
  cleaner_name  text,
  visit_type    text,
  reason        text,
  started_at    timestamptz,
  ended_at      timestamptz,
  duration_min  int,
  photos        int,
  ppe           boolean,
  rating_before int,
  rating_after  int,
  checklist     jsonb,
  result        text,
  remarks       text,
  client_ref    text,
  created_at    timestamptz not null default now()
);

create table tickets (
  id          bigint generated always as identity primary key,
  toilet_id   text not null references toilets(id),
  issue       text not null,
  status      text not null default 'Open',
  level       text not null default 'Maintenance team',
  client_ref  text,
  created_at  timestamptz not null default now(),
  fixed_at    timestamptz
);

create table sensor_readings (
  id          bigint generated always as identity primary key,
  toilet_id   text not null references toilets(id),
  uses        int,
  smell       int  check (smell between 0 and 100),
  water       int  check (water between 0 and 100),
  bin         int  check (bin between 0 and 100),
  humidity    int,
  wet         boolean,
  light       boolean,
  created_at  timestamptz not null default now()
);

-- ---------- Real Pune toilet locations ----------
insert into toilets (id,name,sec,level,lat,lng,kind,area) values
 ('T-12','Swargate Bus Station (MSRTC)','Gents & Ladies','High',18.4990,73.8583,'Bus station','Jedhe Chowk, Swargate'),
 ('T-07','Pune Railway Station','Gents & Ladies','High',18.5286,73.8743,'Railway station','Agarkar Nagar'),
 ('T-21','Shivajinagar Bus Station (Wakdewadi)','Gents & Ladies','High',18.5336,73.8521,'Bus station','Wakdewadi, Shivajinagar'),
 ('T-03','Katraj Chowk smart toilet','Accessible','High',18.4575,73.8676,'PMC smart toilet','Katraj Chowk, Satara Road'),
 ('T-18','Ti bus, Shaniwar Wada','Ladies · Ti bus','Medium',18.5195,73.8553,'Ti women''s toilet bus','Shaniwar Peth'),
 ('T-24','Ti bus, Sambhaji Park','Ladies · Ti bus','Medium',18.5207,73.8476,'Ti women''s toilet bus','JM Road, Deccan'),
 ('T-26','Ti bus, Shivajinagar','Ladies · Ti bus','Medium',18.5296,73.8495,'Ti women''s toilet bus','Shivajinagar bus stop'),
 ('T-33','Ti bus, Vishrantwadi','Ladies · Ti bus','Medium',18.5726,73.8784,'Ti women''s toilet bus','Vishrantwadi bus stop'),
 ('T-15','Ti bus, Aundh','Ladies · Ti bus','Low',18.5602,73.8075,'Ti women''s toilet bus','Aundh'),
 ('T-31','Ti bus, Baner','Ladies · Ti bus','Low',18.5590,73.7868,'Ti women''s toilet bus','Baner Road');

-- ---------- Helper: is the logged-in user staff? ----------
create or replace function is_staff() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from profiles where user_id = auth.uid());
$$;

-- ---------- Public functions (no login needed) ----------
-- Users report a problem. Runs with owner rights, so the public cannot read other people's reports or phone numbers.
create or replace function report_problem(p_toilet text, p_category text, p_mode text, p_phone text default null, p_ref text default null)
returns bigint language plpgsql security definer set search_path = public as $$
declare new_id bigint;
begin
  if p_phone is not null and length(p_phone) > 20 then raise exception 'Phone number too long'; end if;
  insert into complaints (toilet_id, category, mode, phone, client_ref)
  values (p_toilet, p_category, left(p_mode, 40), p_phone, left(p_ref, 20))
  returning id into new_id;
  return new_id;
end; $$;

-- Users check the status of their own reports by id. Returns no phone numbers.
create or replace function complaint_status(ids bigint[])
returns table (id bigint, status text, fixed_at timestamptz)
language sql stable security definer set search_path = public as $$
  select c.id, c.status, c.fixed_at from complaints c where c.id = any(ids[1:50]);
$$;

grant execute on function report_problem(text,text,text,text,text) to anon, authenticated;
grant execute on function complaint_status(bigint[]) to anon, authenticated;

-- ---------- Row level security ----------
alter table toilets         enable row level security;
alter table profiles        enable row level security;
alter table complaints      enable row level security;
alter table inspections     enable row level security;
alter table tickets         enable row level security;
alter table sensor_readings enable row level security;

-- Anyone can see the list of toilets
create policy "toilets readable by all" on toilets for select using (true);

-- Staff can read their own profile
create policy "own profile" on profiles for select using (user_id = auth.uid());

-- Complaints: only staff can read and update (public reports go through report_problem)
create policy "staff read complaints"   on complaints for select using (is_staff());
create policy "staff update complaints" on complaints for update using (is_staff());

-- Inspections and tickets: staff only
create policy "staff read inspections"   on inspections for select using (is_staff());
create policy "staff add inspections"    on inspections for insert with check (is_staff());
create policy "staff update inspections" on inspections for update using (is_staff());
create policy "staff read tickets"       on tickets for select using (is_staff());
create policy "staff add tickets"        on tickets for insert with check (is_staff());
create policy "staff update tickets"     on tickets for update using (is_staff());

-- Sensor boxes send readings with the public key; anyone may read readings (no personal data)
create policy "sensors can send"      on sensor_readings for insert with check (true);
create policy "readings readable"     on sensor_readings for select using (true);

-- ---------- Live updates ----------
alter publication supabase_realtime add table complaints, inspections, tickets, sensor_readings;

-- Next: create the 3 staff users (see the guide), then run swachh_saathi_staff.sql
