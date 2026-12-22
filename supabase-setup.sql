-- Z3 Coupé Garage: einmalig im Supabase SQL Editor ausführen.
-- Gespeichert wird nur Verschlüsseltes (iv + ct). Supabase sieht keine Inhalte.

create table if not exists public.records (
  k text primary key,              -- z. B. "maengel/<zufalls-id>"
  u text not null,                 -- Änderungszeitpunkt (vom Handy)
  d smallint not null default 0,   -- 1 = gelöscht
  iv text not null,
  ct text not null,                -- verschlüsselter Inhalt
  updated_at timestamptz not null default clock_timestamp()
);
create index if not exists records_updated_at on public.records (updated_at);

create table if not exists public.kv (
  k text primary key,
  v jsonb not null                 -- nur Salz + verschlüsselter Prüfwert
);

alter table public.records enable row level security;
alter table public.kv enable row level security;

-- Nur angemeldete Nutzer (euer gemeinsamer Zugang) dürfen lesen/schreiben.
drop policy if exists "records_auth" on public.records;
create policy "records_auth" on public.records for all to authenticated using (true) with check (true);
drop policy if exists "kv_auth" on public.kv;
create policy "kv_auth" on public.kv for all to authenticated using (true) with check (true);

-- Hochladen mit "neuerer gewinnt": überschreibt nur, wenn der Eintrag neuer ist.
create or replace function public.put_records(rows jsonb) returns void
language sql security invoker as $$
  insert into public.records (k, u, d, iv, ct, updated_at)
  select r->>'k', r->>'u', coalesce((r->>'d')::smallint, 0), r->>'iv', r->>'ct', clock_timestamp()
  from jsonb_array_elements(rows) r
  on conflict (k) do update
    set u = excluded.u, d = excluded.d, iv = excluded.iv, ct = excluded.ct, updated_at = clock_timestamp()
    where public.records.u < excluded.u;
$$;
revoke all on function public.put_records(jsonb) from anon, public;
grant execute on function public.put_records(jsonb) to authenticated;

-- Privater Speicher für verschlüsselte Fotos/PDFs.
insert into storage.buckets (id, name, public) values ('files', 'files', false)
  on conflict (id) do nothing;
drop policy if exists "files_auth_all" on storage.objects;
create policy "files_auth_all" on storage.objects for all to authenticated
  using (bucket_id = 'files') with check (bucket_id = 'files');
