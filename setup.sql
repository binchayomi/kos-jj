-- KOS J&J: jalankan sekali di Supabase → SQL Editor → New query → Run

-- 1. Tabel data (bill, agenda, anggota, foto, dll.)
create table if not exists public.items (
  col text not null,
  id text not null,
  data jsonb not null,
  updated_at timestamptz default now(),
  primary key (col, id)
);
alter table public.items enable row level security;
alter table public.items replica identity full;
grant select, insert, update, delete on public.items to anon, authenticated;
drop policy if exists "kos boleh semua" on public.items;
create policy "kos boleh semua" on public.items
  for all to anon, authenticated using (true) with check (true);

-- 2. Sinkron langsung antar HP
do $$ begin
  alter publication supabase_realtime add table public.items;
exception when duplicate_object then null; end $$;

-- 3. Tempat simpan foto album
insert into storage.buckets (id, name, public)
values ('photos', 'photos', true)
on conflict (id) do nothing;
drop policy if exists "foto lihat" on storage.objects;
drop policy if exists "foto upload" on storage.objects;
drop policy if exists "foto hapus" on storage.objects;
create policy "foto lihat" on storage.objects for select to anon, authenticated using (bucket_id = 'photos');
create policy "foto upload" on storage.objects for insert to anon, authenticated with check (bucket_id = 'photos');
create policy "foto hapus" on storage.objects for delete to anon, authenticated using (bucket_id = 'photos');
