-- MORXGAN FLOW — SUPABASE SCHEMA (IDEMPOTENT)
-- Jalankan seluruh script ini di Supabase Dashboard > SQL Editor > New query.
-- Aman dijalankan ulang: policy dibuat ulang setelah dihapus.

create extension if not exists pgcrypto;

-- 1. TABLES
create table if not exists public.methods (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  body text default '',
  media_url text,
  created_at timestamptz not null default now()
);
alter table public.methods add column if not exists title text;
alter table public.methods add column if not exists body text default '';
alter table public.methods add column if not exists media_url text;
alter table public.methods add column if not exists created_at timestamptz not null default now();

create table if not exists public.apps (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  url text not null,
  created_at timestamptz not null default now()
);
alter table public.apps add column if not exists title text;
alter table public.apps add column if not exists url text;
alter table public.apps add column if not exists created_at timestamptz not null default now();

create table if not exists public.tutorials (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  body text default '',
  media_url text,
  thumbnail_url text,
  created_at timestamptz not null default now()
);
alter table public.tutorials add column if not exists title text;
alter table public.tutorials add column if not exists body text default '';
alter table public.tutorials add column if not exists media_url text;
alter table public.tutorials add column if not exists thumbnail_url text;
alter table public.tutorials add column if not exists created_at timestamptz not null default now();

create table if not exists public.site_settings (
  key text primary key,
  value text not null default ''
);
alter table public.site_settings add column if not exists value text not null default '';

insert into public.site_settings(key, value)
values ('warning_text', 'Silakan baca peringatan sebelum melanjutkan.')
on conflict (key) do nothing;

-- 2. ENABLE RLS
alter table public.methods enable row level security;
alter table public.apps enable row level security;
alter table public.tutorials enable row level security;
alter table public.site_settings enable row level security;

-- 3. RESET POLICIES (agar script bisa dijalankan ulang tanpa error policy already exists)
drop policy if exists "public read methods" on public.methods;
drop policy if exists "public submit methods" on public.methods;
drop policy if exists "public read apps" on public.apps;
drop policy if exists "public submit apps" on public.apps;
drop policy if exists "public read tutorials" on public.tutorials;
drop policy if exists "public submit tutorials" on public.tutorials;
drop policy if exists "public read warning" on public.site_settings;
drop policy if exists "admin update settings" on public.site_settings;

create policy "public read methods"
on public.methods for select to anon, authenticated
using (true);

create policy "public submit methods"
on public.methods for insert to anon, authenticated
with check (
  char_length(title) between 1 and 100
  and coalesce(char_length(body), 0) <= 20000
);

create policy "public read apps"
on public.apps for select to anon, authenticated
using (true);

create policy "public submit apps"
on public.apps for insert to anon, authenticated
with check (
  char_length(title) between 1 and 100
  and url ~* '^https?://'
);

create policy "public read tutorials"
on public.tutorials for select to anon, authenticated
using (true);

create policy "public submit tutorials"
on public.tutorials for insert to anon, authenticated
with check (
  char_length(title) between 1 and 100
  and coalesce(char_length(body), 0) <= 20000
);

create policy "public read warning"
on public.site_settings for select to anon, authenticated
using (key = 'warning_text');

-- Admin update: token user harus punya app_metadata.role = 'admin'.
create policy "admin update settings"
on public.site_settings for update to authenticated
using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

-- 4. TABLE PERMISSIONS
grant select, insert on public.methods to anon, authenticated;
grant select, insert on public.apps to anon, authenticated;
grant select, insert on public.tutorials to anon, authenticated;
grant select on public.site_settings to anon, authenticated;
grant update on public.site_settings to authenticated;

-- 5. STORAGE BUCKETS
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'method-media', 'method-media', true, 104857600,
  array['video/mp4', 'video/webm', 'video/quicktime']::text[]
)
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'tutorial-media', 'tutorial-media', true, 104857600,
  array['video/mp4', 'video/webm', 'video/quicktime', 'image/jpeg', 'image/png', 'image/webp']::text[]
)
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

-- 6. STORAGE POLICIES
drop policy if exists "public read media" on storage.objects;
drop policy if exists "public upload media" on storage.objects;

create policy "public read media"
on storage.objects for select to anon, authenticated
using (bucket_id in ('method-media', 'tutorial-media'));

create policy "public upload media"
on storage.objects for insert to anon, authenticated
with check (bucket_id in ('method-media', 'tutorial-media'));

-- Catatan:
-- Upload publik terbuka untuk semua pengunjung. Tambahkan CAPTCHA/rate limit/moderasi
-- sebelum website dipublikasikan luas agar storage tidak disalahgunakan.
