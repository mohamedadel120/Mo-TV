-- Cloud sync tables for signed-in users. user_id holds the Firebase UID
-- (the `sub` claim of the JWT issued via Supabase's Firebase third-party
-- auth integration) rather than a Supabase-native uuid, since auth.uid()
-- is not guaranteed to be castable to uuid for third-party providers.
--
-- These mirror LocalStorageService 1:1 so the sync layer stays a thin
-- translation, not a redesign: watchlist, watch_history (with an embedded
-- last-watched-episode pointer, since the two are always read together to
-- resume a show), progress (movies and tv episodes unified via a 0/0
-- season/episode sentinel for movies), and favorite_genres.

create table if not exists public.watchlist (
  user_id text not null,
  movie_id integer not null,
  media_type text not null,
  movie_json jsonb not null,
  added_at timestamptz not null default now(),
  primary key (user_id, movie_id)
);

create table if not exists public.watch_history (
  user_id text not null,
  movie_id integer not null,
  media_type text not null,
  movie_json jsonb not null,
  last_season integer,
  last_episode integer,
  watched_at timestamptz not null default now(),
  primary key (user_id, movie_id)
);

create table if not exists public.progress (
  user_id text not null,
  content_id integer not null,
  media_type text not null check (media_type in ('movie', 'tv')),
  season integer not null default 0,
  episode integer not null default 0,
  progress double precision not null default 0 check (progress >= 0 and progress <= 1),
  updated_at timestamptz not null default now(),
  primary key (user_id, content_id, media_type, season, episode)
);

create table if not exists public.favorite_genres (
  user_id text not null,
  genre_id integer not null,
  primary key (user_id, genre_id)
);

alter table public.watchlist enable row level security;
alter table public.watch_history enable row level security;
alter table public.progress enable row level security;
alter table public.favorite_genres enable row level security;

-- Wrapping auth.jwt() in a subquery lets Postgres evaluate it once per
-- statement instead of once per row (Supabase's documented RLS perf
-- pattern), and (select auth.jwt()->>'sub') is what carries the Firebase
-- UID once the Firebase third-party auth integration is linked.
create policy "Users manage their own watchlist"
  on public.watchlist for all
  using ((select auth.jwt()->>'sub') = user_id)
  with check ((select auth.jwt()->>'sub') = user_id);

create policy "Users manage their own watch history"
  on public.watch_history for all
  using ((select auth.jwt()->>'sub') = user_id)
  with check ((select auth.jwt()->>'sub') = user_id);

create policy "Users manage their own progress"
  on public.progress for all
  using ((select auth.jwt()->>'sub') = user_id)
  with check ((select auth.jwt()->>'sub') = user_id);

create policy "Users manage their own favorite genres"
  on public.favorite_genres for all
  using ((select auth.jwt()->>'sub') = user_id)
  with check ((select auth.jwt()->>'sub') = user_id);
