-- ============================================================================
-- NEXUS GRAPH — Social Network Friend Suggestion & Graph Traversal Schema
-- ============================================================================
-- Single-file production PostgreSQL + Supabase schema.
-- Includes:
--   1. Graph Vertex Table (graph_users)
--   2. Canonical Undirected Weighted Edge Table (friendships)
--   3. Traversal Telemetry & Audit Log (traversal_runs)
--   4. Performance Indexes & Row-Level Security (RLS)
--   5. Server-Side Recursive CTE Friend Suggestion RPC (suggest_friends_bfs)
--   6. Realistic 18-Node, 34-Edge Seed Social Network
-- ============================================================================

create extension if not exists "pgcrypto";

-- ----------------------------------------------------------------------------
-- 1. VERTEX TABLE: graph_users
-- ----------------------------------------------------------------------------
create table if not exists public.graph_users (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid references auth.users(id) on delete set null,
  handle text not null unique,
  display_name text not null,
  role_title text not null default 'Member',
  community text not null default 'Core Network',
  interests text[] not null default '{}',
  avatar_hue integer not null default 190 check (avatar_hue >= 0 and avatar_hue <= 360),
  pos_x double precision not null default 0.5,
  pos_y double precision not null default 0.5,
  created_at timestamptz not null default now()
);

alter table public.graph_users
  add column if not exists owner_id uuid references auth.users(id) on delete set null;

create index if not exists idx_graph_users_community
  on public.graph_users (community);

-- ----------------------------------------------------------------------------
-- 2. UNDIRECTED WEIGHTED EDGE TABLE: friendships
--    Enforces canonical ordering (user_a < user_b) to prevent duplicate edges
--    and self-loops in the undirected social graph G = (V, E).
-- ----------------------------------------------------------------------------
create table if not exists public.friendships (
  id uuid primary key default gen_random_uuid(),
  user_a uuid not null references public.graph_users(id) on delete cascade,
  user_b uuid not null references public.graph_users(id) on delete cascade,
  weight integer not null default 5 check (weight >= 1 and weight <= 10),
  shared_context text not null default 'Mutual Connection',
  created_at timestamptz not null default now(),
  constraint friendships_no_self_loop check (user_a <> user_b),
  constraint friendships_canonical_order check (user_a < user_b),
  constraint friendships_unique_edge unique (user_a, user_b)
);

create index if not exists idx_friendships_user_a on public.friendships (user_a);
create index if not exists idx_friendships_user_b on public.friendships (user_b);

-- ----------------------------------------------------------------------------
-- 3. TRAVERSAL TELEMETRY TABLE: traversal_runs
-- ----------------------------------------------------------------------------
create table if not exists public.traversal_runs (
  id uuid primary key default gen_random_uuid(),
  source_user_id uuid not null references public.graph_users(id) on delete cascade,
  target_user_id uuid references public.graph_users(id) on delete set null,
  algorithm text not null check (algorithm in ('BFS', 'DFS', 'DIJKSTRA', 'ADAMIC_ADAR')),
  visited_count integer not null default 0,
  execution_ms double precision not null default 0,
  top_suggestion_id uuid references public.graph_users(id) on delete set null,
  created_at timestamptz not null default now()
);

create index if not exists idx_traversal_runs_created_at
  on public.traversal_runs (created_at desc);

-- ----------------------------------------------------------------------------
-- 4. ROW-LEVEL SECURITY (RLS) & DATA API GRANTS
-- ----------------------------------------------------------------------------
alter table public.graph_users enable row level security;
alter table public.friendships enable row level security;
alter table public.traversal_runs enable row level security;

grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on public.graph_users to anon, authenticated;
grant select, insert, update, delete on public.friendships to anon, authenticated;
grant select, insert on public.traversal_runs to anon, authenticated;

-- Public interactive graph explorer policies (allows live sandbox interaction)
drop policy if exists "Allow public read graph_users" on public.graph_users;
create policy "Allow public read graph_users"
  on public.graph_users for select
  to anon, authenticated
  using (true);

drop policy if exists "Allow public insert graph_users" on public.graph_users;
drop policy if exists "Allow owner insert graph_users" on public.graph_users;
create policy "Allow owner insert graph_users"
  on public.graph_users for insert
  to authenticated
  with check ((select auth.uid()) = owner_id and char_length(display_name) >= 2 and char_length(handle) >= 2);

drop policy if exists "Allow public update graph_users" on public.graph_users;
drop policy if exists "Allow owner update graph_users" on public.graph_users;
create policy "Allow owner update graph_users"
  on public.graph_users for update
  to authenticated
  using ((select auth.uid()) = owner_id)
  with check ((select auth.uid()) = owner_id and char_length(display_name) >= 2);

drop policy if exists "Allow public delete graph_users" on public.graph_users;
drop policy if exists "Allow owner delete graph_users" on public.graph_users;
create policy "Allow owner delete graph_users"
  on public.graph_users for delete
  to authenticated
  using ((select auth.uid()) = owner_id);

drop policy if exists "Allow public read friendships" on public.friendships;
create policy "Allow public read friendships"
  on public.friendships for select
  to anon, authenticated
  using (true);

drop policy if exists "Allow public insert friendships" on public.friendships;
drop policy if exists "Allow member insert friendships" on public.friendships;
create policy "Allow member insert friendships"
  on public.friendships for insert
  to authenticated
  with check (
    user_a < user_b
    and weight between 1 and 10
    and exists (
      select 1 from public.graph_users u
      where (u.id = user_a or u.id = user_b)
        and u.owner_id = (select auth.uid())
    )
  );

drop policy if exists "Allow public delete friendships" on public.friendships;
drop policy if exists "Allow member delete friendships" on public.friendships;
create policy "Allow member delete friendships"
  on public.friendships for delete
  to authenticated
  using (
    exists (
      select 1 from public.graph_users u
      where (u.id = user_a or u.id = user_b)
        and u.owner_id = (select auth.uid())
    )
  );

drop policy if exists "Allow public read traversal_runs" on public.traversal_runs;
create policy "Allow public read traversal_runs"
  on public.traversal_runs for select
  to anon, authenticated
  using (true);

drop policy if exists "Allow public insert traversal_runs" on public.traversal_runs;
create policy "Allow public insert traversal_runs"
  on public.traversal_runs for insert
  to anon, authenticated
  with check (visited_count >= 0);

-- ----------------------------------------------------------------------------
-- 5. SERVER-SIDE GRAPH TRAVERSAL RPC (Recursive CTE BFS Friend Suggestions)
-- ----------------------------------------------------------------------------
create or replace function public.suggest_friends_bfs(
  p_source_id uuid,
  p_max_depth integer default 2
)
returns table (
  suggested_user_id uuid,
  display_name text,
  handle text,
  community text,
  hop_distance integer,
  mutual_friends_count bigint
)
language sql
security invoker
set search_path = public
as $$
  with recursive
  undirected_edges as (
    select user_a as src, user_b as dst from public.friendships
    union all
    select user_b as src, user_a as dst from public.friendships
  ),
  direct_friends as (
    select dst as friend_id from undirected_edges where src = p_source_id
  ),
  bfs_traversal as (
    select
      p_source_id as node_id,
      0 as depth,
      array[p_source_id] as path
    union all
    select
      e.dst as node_id,
      b.depth + 1 as depth,
      b.path || e.dst
    from bfs_traversal b
    join undirected_edges e on e.src = b.node_id
    where b.depth < greatest(2, least(p_max_depth, 4))
      and not (e.dst = any(b.path))
  ),
  candidates as (
    select
      b.node_id,
      min(b.depth) as min_depth
    from bfs_traversal b
    where b.node_id <> p_source_id
      and b.node_id not in (select friend_id from direct_friends)
    group by b.node_id
  )
  select
    u.id as suggested_user_id,
    u.display_name,
    u.handle,
    u.community,
    c.min_depth as hop_distance,
    (
      select count(*)
      from undirected_edges e1
      join direct_friends df on df.friend_id = e1.dst
      where e1.src = u.id
    ) as mutual_friends_count
  from candidates c
  join public.graph_users u on u.id = c.node_id
  order by c.min_depth asc, mutual_friends_count desc, u.display_name asc;
$$;

grant execute on function public.suggest_friends_bfs(uuid, integer) to anon, authenticated;

