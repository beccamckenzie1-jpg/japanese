-- Run this in your Supabase SQL editor (Dashboard → SQL Editor → New query)

-- Progress table: one row per user per key
create table if not exists progress (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references auth.users(id) on delete cascade,
  key         text not null,
  value       text,
  updated_at  timestamptz default now(),
  unique(user_id, key)
);

-- Row Level Security: users can only read/write their own rows
alter table progress enable row level security;

create policy "Users can read own progress"
  on progress for select
  using (auth.uid() = user_id);

create policy "Users can upsert own progress"
  on progress for insert
  with check (auth.uid() = user_id);

create policy "Users can update own progress"
  on progress for update
  using (auth.uid() = user_id);

create policy "Users can delete own progress"
  on progress for delete
  using (auth.uid() = user_id);

-- Index for fast lookups
create index if not exists progress_user_id_idx on progress(user_id);
