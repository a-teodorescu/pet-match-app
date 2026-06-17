-- PetMatch v0.1 - Initial Supabase schema
-- Rulează acest script în Supabase SQL Editor.
-- Recomandare: rulează pe un proiect Supabase nou, gol.

create extension if not exists pgcrypto;

-- 1. ENUM TYPES

do $$ begin
  create type public.user_role as enum ('user', 'breeder', 'shelter', 'admin');
exception
  when duplicate_object then null;
end $$;

do $$ begin
  create type public.pet_listing_type as enum ('adoption', 'sale', 'breeding');
exception
  when duplicate_object then null;
end $$;

do $$ begin
  create type public.pet_status as enum ('pending', 'approved', 'rejected', 'archived');
exception
  when duplicate_object then null;
end $$;

do $$ begin
  create type public.pet_gender as enum ('male', 'female', 'unknown');
exception
  when duplicate_object then null;
end $$;

do $$ begin
  create type public.swipe_action as enum ('like', 'dislike', 'super_like');
exception
  when duplicate_object then null;
end $$;

do $$ begin
  create type public.report_status as enum ('open', 'reviewing', 'resolved', 'dismissed');
exception
  when duplicate_object then null;
end $$;

-- 2. HELPER FUNCTIONS

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create or replace function public.is_admin()
returns boolean
language sql
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.profiles
    where id = auth.uid()
      and role = 'admin'
  );
$$;

-- 3. TABLES

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null,
  city text,
  avatar_url text,
  role public.user_role not null default 'user',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.user_entitlements (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  daily_likes_limit int not null default 30,
  daily_likes_used int not null default 0,
  super_likes_balance int not null default 1,
  premium_until timestamptz,
  last_daily_reset date not null default current_date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.pets (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles(id) on delete cascade,
  name text not null,
  species text not null,
  breed text,
  gender public.pet_gender not null default 'unknown',
  birth_date date,
  city text not null,
  listing_type public.pet_listing_type not null,
  status public.pet_status not null default 'pending',
  description text,
  main_photo_url text,
  is_vaccinated boolean not null default false,
  is_microchipped boolean not null default false,
  is_sterilized boolean not null default false,
  has_pedigree boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint pets_name_min_len check (char_length(trim(name)) >= 2),
  constraint pets_species_min_len check (char_length(trim(species)) >= 2),
  constraint pets_city_min_len check (char_length(trim(city)) >= 2)
);

create table if not exists public.pet_photos (
  id uuid primary key default gen_random_uuid(),
  pet_id uuid not null references public.pets(id) on delete cascade,
  photo_url text not null,
  sort_order int not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists public.swipes (
  id uuid primary key default gen_random_uuid(),
  from_user_id uuid not null references public.profiles(id) on delete cascade,
  from_pet_id uuid references public.pets(id) on delete set null,
  target_pet_id uuid not null references public.pets(id) on delete cascade,
  action public.swipe_action not null,
  created_at timestamptz not null default now(),
  unique (from_user_id, target_pet_id)
);

create table if not exists public.matches (
  id uuid primary key default gen_random_uuid(),
  pet_a_id uuid not null references public.pets(id) on delete cascade,
  pet_b_id uuid not null references public.pets(id) on delete cascade,
  user_a_id uuid not null references public.profiles(id) on delete cascade,
  user_b_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  constraint matches_different_users check (user_a_id <> user_b_id),
  constraint matches_different_pets check (pet_a_id <> pet_b_id)
);

create unique index if not exists matches_unique_pet_pair_idx
on public.matches (least(pet_a_id, pet_b_id), greatest(pet_a_id, pet_b_id));

create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(),
  match_id uuid not null references public.matches(id) on delete cascade,
  sender_id uuid not null references public.profiles(id) on delete cascade,
  body text not null,
  created_at timestamptz not null default now(),
  constraint messages_body_not_empty check (char_length(trim(body)) > 0)
);

create table if not exists public.reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references public.profiles(id) on delete cascade,
  reported_user_id uuid references public.profiles(id) on delete cascade,
  reported_pet_id uuid references public.pets(id) on delete cascade,
  reason text not null,
  details text,
  status public.report_status not null default 'open',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint reports_has_target check (reported_user_id is not null or reported_pet_id is not null)
);

create table if not exists public.blocked_users (
  blocker_id uuid not null references public.profiles(id) on delete cascade,
  blocked_user_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (blocker_id, blocked_user_id),
  constraint blocked_users_no_self_block check (blocker_id <> blocked_user_id)
);

-- 4. INDEXES

create index if not exists profiles_city_idx on public.profiles(city);
create index if not exists pets_owner_id_idx on public.pets(owner_id);
create index if not exists pets_status_idx on public.pets(status);
create index if not exists pets_listing_type_idx on public.pets(listing_type);
create index if not exists pets_city_idx on public.pets(city);
create index if not exists pet_photos_pet_id_idx on public.pet_photos(pet_id);
create index if not exists swipes_from_user_id_idx on public.swipes(from_user_id);
create index if not exists swipes_target_pet_id_idx on public.swipes(target_pet_id);
create index if not exists matches_user_a_id_idx on public.matches(user_a_id);
create index if not exists matches_user_b_id_idx on public.matches(user_b_id);
create index if not exists messages_match_id_created_at_idx on public.messages(match_id, created_at);
create index if not exists reports_status_idx on public.reports(status);

-- 5. UPDATED_AT TRIGGERS

drop trigger if exists set_profiles_updated_at on public.profiles;
create trigger set_profiles_updated_at
before update on public.profiles
for each row execute function public.set_updated_at();

drop trigger if exists set_user_entitlements_updated_at on public.user_entitlements;
create trigger set_user_entitlements_updated_at
before update on public.user_entitlements
for each row execute function public.set_updated_at();

drop trigger if exists set_pets_updated_at on public.pets;
create trigger set_pets_updated_at
before update on public.pets
for each row execute function public.set_updated_at();

drop trigger if exists set_reports_updated_at on public.reports;
create trigger set_reports_updated_at
before update on public.reports
for each row execute function public.set_updated_at();

-- 6. AUTH TRIGGER: create profile + entitlements after signup

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  display_name_from_meta text;
begin
  display_name_from_meta := coalesce(
    new.raw_user_meta_data ->> 'display_name',
    split_part(new.email, '@', 1),
    'Utilizator'
  );

  insert into public.profiles (id, display_name)
  values (new.id, display_name_from_meta)
  on conflict (id) do nothing;

  insert into public.user_entitlements (user_id)
  values (new.id)
  on conflict (user_id) do nothing;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();

-- 7. STORAGE BUCKET FOR PET PHOTOS

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'pet-photos',
  'pet-photos',
  true,
  10485760,
  array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do update
set public = excluded.public,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

-- 8. ENABLE RLS

alter table public.profiles enable row level security;
alter table public.user_entitlements enable row level security;
alter table public.pets enable row level security;
alter table public.pet_photos enable row level security;
alter table public.swipes enable row level security;
alter table public.matches enable row level security;
alter table public.messages enable row level security;
alter table public.reports enable row level security;
alter table public.blocked_users enable row level security;

-- 9. DROP OLD POLICIES IF RE-RUNNING SCRIPT

drop policy if exists profiles_select_authenticated on public.profiles;
drop policy if exists profiles_insert_own on public.profiles;
drop policy if exists profiles_update_own_or_admin on public.profiles;
drop policy if exists profiles_delete_admin on public.profiles;

drop policy if exists entitlements_select_own_or_admin on public.user_entitlements;
drop policy if exists entitlements_update_admin on public.user_entitlements;

drop policy if exists pets_select_visible on public.pets;
drop policy if exists pets_insert_own on public.pets;
drop policy if exists pets_update_own_or_admin on public.pets;
drop policy if exists pets_delete_own_or_admin on public.pets;

drop policy if exists pet_photos_select_visible on public.pet_photos;
drop policy if exists pet_photos_insert_pet_owner on public.pet_photos;
drop policy if exists pet_photos_update_pet_owner_or_admin on public.pet_photos;
drop policy if exists pet_photos_delete_pet_owner_or_admin on public.pet_photos;

drop policy if exists swipes_select_own_or_target_owner on public.swipes;
drop policy if exists swipes_insert_own on public.swipes;
drop policy if exists swipes_update_own on public.swipes;
drop policy if exists swipes_delete_own on public.swipes;

drop policy if exists matches_select_participants on public.matches;
drop policy if exists matches_insert_admin_only on public.matches;

drop policy if exists messages_select_match_participants on public.messages;
drop policy if exists messages_insert_match_participants on public.messages;

drop policy if exists reports_select_own_or_admin on public.reports;
drop policy if exists reports_insert_own on public.reports;
drop policy if exists reports_update_admin on public.reports;

drop policy if exists blocked_users_select_own on public.blocked_users;
drop policy if exists blocked_users_insert_own on public.blocked_users;
drop policy if exists blocked_users_delete_own on public.blocked_users;

-- 10. RLS POLICIES

create policy profiles_select_authenticated
on public.profiles
for select
to authenticated
using (true);

create policy profiles_insert_own
on public.profiles
for insert
to authenticated
with check (id = auth.uid());

create policy profiles_update_own_or_admin
on public.profiles
for update
to authenticated
using (id = auth.uid() or public.is_admin())
with check (id = auth.uid() or public.is_admin());

create policy profiles_delete_admin
on public.profiles
for delete
to authenticated
using (public.is_admin());

create policy entitlements_select_own_or_admin
on public.user_entitlements
for select
to authenticated
using (user_id = auth.uid() or public.is_admin());

create policy entitlements_update_admin
on public.user_entitlements
for update
to authenticated
using (public.is_admin())
with check (public.is_admin());

create policy pets_select_visible
on public.pets
for select
to authenticated
using (
  status = 'approved'
  or owner_id = auth.uid()
  or public.is_admin()
);

create policy pets_insert_own
on public.pets
for insert
to authenticated
with check (owner_id = auth.uid());

create policy pets_update_own_or_admin
on public.pets
for update
to authenticated
using (owner_id = auth.uid() or public.is_admin())
with check (owner_id = auth.uid() or public.is_admin());

create policy pets_delete_own_or_admin
on public.pets
for delete
to authenticated
using (owner_id = auth.uid() or public.is_admin());

create policy pet_photos_select_visible
on public.pet_photos
for select
to authenticated
using (
  exists (
    select 1 from public.pets p
    where p.id = pet_photos.pet_id
      and (p.status = 'approved' or p.owner_id = auth.uid() or public.is_admin())
  )
);

create policy pet_photos_insert_pet_owner
on public.pet_photos
for insert
to authenticated
with check (
  exists (
    select 1 from public.pets p
    where p.id = pet_photos.pet_id
      and p.owner_id = auth.uid()
  )
);

create policy pet_photos_update_pet_owner_or_admin
on public.pet_photos
for update
to authenticated
using (
  exists (
    select 1 from public.pets p
    where p.id = pet_photos.pet_id
      and (p.owner_id = auth.uid() or public.is_admin())
  )
)
with check (
  exists (
    select 1 from public.pets p
    where p.id = pet_photos.pet_id
      and (p.owner_id = auth.uid() or public.is_admin())
  )
);

create policy pet_photos_delete_pet_owner_or_admin
on public.pet_photos
for delete
to authenticated
using (
  exists (
    select 1 from public.pets p
    where p.id = pet_photos.pet_id
      and (p.owner_id = auth.uid() or public.is_admin())
  )
);

create policy swipes_select_own_or_target_owner
on public.swipes
for select
to authenticated
using (
  from_user_id = auth.uid()
  or exists (
    select 1 from public.pets p
    where p.id = swipes.target_pet_id
      and p.owner_id = auth.uid()
  )
  or public.is_admin()
);

create policy swipes_insert_own
on public.swipes
for insert
to authenticated
with check (from_user_id = auth.uid());

create policy swipes_update_own
on public.swipes
for update
to authenticated
using (from_user_id = auth.uid())
with check (from_user_id = auth.uid());

create policy swipes_delete_own
on public.swipes
for delete
to authenticated
using (from_user_id = auth.uid());

create policy matches_select_participants
on public.matches
for select
to authenticated
using (user_a_id = auth.uid() or user_b_id = auth.uid() or public.is_admin());

-- În MVP, match-urile vor fi create ulterior prin RPC/Edge Function, nu direct din client.
create policy matches_insert_admin_only
on public.matches
for insert
to authenticated
with check (public.is_admin());

create policy messages_select_match_participants
on public.messages
for select
to authenticated
using (
  exists (
    select 1 from public.matches m
    where m.id = messages.match_id
      and (m.user_a_id = auth.uid() or m.user_b_id = auth.uid() or public.is_admin())
  )
);

create policy messages_insert_match_participants
on public.messages
for insert
to authenticated
with check (
  sender_id = auth.uid()
  and exists (
    select 1 from public.matches m
    where m.id = messages.match_id
      and (m.user_a_id = auth.uid() or m.user_b_id = auth.uid())
  )
);

create policy reports_select_own_or_admin
on public.reports
for select
to authenticated
using (reporter_id = auth.uid() or public.is_admin());

create policy reports_insert_own
on public.reports
for insert
to authenticated
with check (reporter_id = auth.uid());

create policy reports_update_admin
on public.reports
for update
to authenticated
using (public.is_admin())
with check (public.is_admin());

create policy blocked_users_select_own
on public.blocked_users
for select
to authenticated
using (blocker_id = auth.uid() or blocked_user_id = auth.uid());

create policy blocked_users_insert_own
on public.blocked_users
for insert
to authenticated
with check (blocker_id = auth.uid());

create policy blocked_users_delete_own
on public.blocked_users
for delete
to authenticated
using (blocker_id = auth.uid());

-- 11. STORAGE POLICIES

drop policy if exists pet_photos_storage_public_read on storage.objects;
drop policy if exists pet_photos_storage_insert_own_folder on storage.objects;
drop policy if exists pet_photos_storage_update_own_folder on storage.objects;
drop policy if exists pet_photos_storage_delete_own_folder on storage.objects;

create policy pet_photos_storage_public_read
on storage.objects
for select
to public
using (bucket_id = 'pet-photos');

create policy pet_photos_storage_insert_own_folder
on storage.objects
for insert
to authenticated
with check (
  bucket_id = 'pet-photos'
  and (storage.foldername(name))[1] = auth.uid()::text
);

create policy pet_photos_storage_update_own_folder
on storage.objects
for update
to authenticated
using (
  bucket_id = 'pet-photos'
  and (storage.foldername(name))[1] = auth.uid()::text
)
with check (
  bucket_id = 'pet-photos'
  and (storage.foldername(name))[1] = auth.uid()::text
);

create policy pet_photos_storage_delete_own_folder
on storage.objects
for delete
to authenticated
using (
  bucket_id = 'pet-photos'
  and (storage.foldername(name))[1] = auth.uid()::text
);
