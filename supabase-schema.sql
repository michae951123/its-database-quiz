-- ITS 資料庫證照練習：Supabase 雲端帳號與同步資料表
-- 在 Supabase Dashboard > SQL Editor 貼上整份並執行一次。

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.user_state (
  user_id uuid primary key references auth.users(id) on delete cascade,
  state jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

create table if not exists public.attempts (
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  client_id text not null,
  question_id integer not null check (question_id between 1 and 69),
  topic text not null,
  correct boolean not null,
  selected text[] not null default '{}',
  mode text not null default 'sequence',
  created_at timestamptz not null default now(),
  unique (user_id, client_id)
);

create index if not exists attempts_user_created_idx
  on public.attempts (user_id, created_at);
create index if not exists attempts_user_question_idx
  on public.attempts (user_id, question_id);

alter table public.profiles enable row level security;
alter table public.user_state enable row level security;
alter table public.attempts enable row level security;

drop policy if exists "profiles_select_own" on public.profiles;
drop policy if exists "profiles_insert_own" on public.profiles;
drop policy if exists "profiles_update_own" on public.profiles;
drop policy if exists "profiles_delete_own" on public.profiles;

create policy "profiles_select_own" on public.profiles
  for select to authenticated using ((select auth.uid()) = id);
create policy "profiles_insert_own" on public.profiles
  for insert to authenticated with check ((select auth.uid()) = id);
create policy "profiles_update_own" on public.profiles
  for update to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);
create policy "profiles_delete_own" on public.profiles
  for delete to authenticated using ((select auth.uid()) = id);

drop policy if exists "user_state_select_own" on public.user_state;
drop policy if exists "user_state_insert_own" on public.user_state;
drop policy if exists "user_state_update_own" on public.user_state;
drop policy if exists "user_state_delete_own" on public.user_state;

create policy "user_state_select_own" on public.user_state
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "user_state_insert_own" on public.user_state
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "user_state_update_own" on public.user_state
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
create policy "user_state_delete_own" on public.user_state
  for delete to authenticated using ((select auth.uid()) = user_id);

drop policy if exists "attempts_select_own" on public.attempts;
drop policy if exists "attempts_insert_own" on public.attempts;
drop policy if exists "attempts_update_own" on public.attempts;
drop policy if exists "attempts_delete_own" on public.attempts;

create policy "attempts_select_own" on public.attempts
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "attempts_insert_own" on public.attempts
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "attempts_update_own" on public.attempts
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
create policy "attempts_delete_own" on public.attempts
  for delete to authenticated using ((select auth.uid()) = user_id);

-- 讓登入使用者能透過 Data API 存取自己的資料（實際範圍仍由上方 RLS 限制）
grant select, insert, update, delete on public.profiles, public.user_state, public.attempts to authenticated;
grant usage, select on sequence public.attempts_id_seq to authenticated;
