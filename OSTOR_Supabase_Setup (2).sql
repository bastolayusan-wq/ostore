-- Run this in Supabase Dashboard > SQL Editor.
-- Creates the app catalogue and secure Row Level Security policies.
create table if not exists public.apps (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 1 and 45),
  developer_name text not null check (char_length(developer_name) between 1 and 50),
  category text not null check (category in ('Games','Education','Tools','Entertainment','Social','Other')),
  version text not null,
  description text not null check (char_length(description) <= 500),
  apk_url text not null check (apk_url like 'https://%'),
  icon_url text,
  developer_id uuid not null references auth.users(id) on delete cascade,
  status text not null default 'published' check (status in ('published')),
  created_at timestamptz not null default now()
);

alter table public.apps enable row level security;

drop policy if exists "Anyone can view published apps" on public.apps;
create policy "Anyone can view published apps"
on public.apps for select
to anon, authenticated
using (status = 'published');

drop policy if exists "Developers can publish their own apps" on public.apps;
create policy "Developers can publish their own apps"
on public.apps for insert
to authenticated
with check (auth.uid() = developer_id);

drop policy if exists "Developers can delete their own apps" on public.apps;
create policy "Developers can delete their own apps"
on public.apps for delete
to authenticated
using (auth.uid() = developer_id);

-- No service_role key belongs in browser HTML.
