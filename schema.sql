-- GeoMonitor tables (PostgreSQL / Supabase).
create table if not exists vessels (
  vessel          text primary key,
  principal       text,
  pic             text,
  last_approved   text,
  issue           text,
  issue_type      text,
  biofuel         text,
  biofuel_onboard text,
  issue_month     text,
  resolved_month  text,
  year_end        text,
  note            text
);

create table if not exists audit_log (
  id        bigint generated always as identity primary key,
  vessel    text not null,
  principal text,
  field     text not null,
  old_val   text,
  new_val   text,
  "by"      text,
  ts        timestamptz not null default now()
);

-- Locked by default. Add policies that match your sign-in before connecting the page.
alter table vessels   enable row level security;
alter table audit_log enable row level security;
