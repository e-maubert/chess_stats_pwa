-- Profil moyen des joueurs du même niveau (courbe « Joueurs de ton niveau »
-- du diagramme « Ton profil »), tiré de game_scores.
--
-- Niveau d'un joueur : la médiane de ses classements sur la période (parties
-- classées de la cadence), qui résiste aux pointes et aux chutes de forme.
-- Sont comparés les joueurs dont la médiane tombe à [width] points au plus de
-- [rating] (la médiane du visiteur, calculée par l'app de la même façon).
--
-- Renvoie les composantes additionnées de leurs parties (les [per_player]
-- plus récentes de chacun, pour qu'un joueur très présent dans la base ne
-- pèse pas plus que les autres) : l'app en tire les notes avec les mêmes
-- règles que pour le joueur (PlayerProfileService). Rien d'identifiant :
-- seulement des sommes et le nombre de joueurs et de parties.
--
-- À exécuter une fois dans le SQL Editor du projet Supabase, après
-- 003_game_scores.sql.

create or replace function public.level_profile(
  time_class text,
  version smallint,
  rating integer,
  width integer,
  days integer,
  per_player integer,
  exclude uuid default null
)
returns table (
  players bigint,
  games bigint,
  s0 numeric, s1 numeric, s2 numeric,
  n0 bigint, n1 bigint, n2 bigint,
  ps numeric, pn bigint,
  timed bigint, pressured bigint,
  winning bigint, converted bigint, losing bigint, saved bigint,
  chances bigint, taken bigint, moves bigint, blunders bigint
)
language sql
stable
security definer
set search_path = ''
as $$
  with period as (
    -- Une ligne par camp de partie (la plus récente si la partie a été
    -- analysée par plusieurs moteurs).
    select distinct on (s.game_id, s.color) s.player_id, s.rating, s.played_on, s.created_at, s.stats
    from public.game_scores s
    where s.time_class = level_profile.time_class
      and s.version = level_profile.version
      and s.rated
      and s.reports < 2
      and s.rating is not null
      and s.played_on >= current_date - least(greatest(level_profile.days, 1), 365)
      and (level_profile.exclude is null or s.player_id <> level_profile.exclude)
    order by s.game_id, s.color, s.created_at desc
  ),
  levels as (
    select p.player_id, percentile_cont(0.5) within group (order by p.rating) as median
    from period p
    group by p.player_id
  ),
  picked as (
    select p.player_id, p.stats,
           row_number() over (partition by p.player_id order by p.played_on desc, p.created_at desc) as rank
    from period p
    join levels l on l.player_id = p.player_id
    where abs(l.median - level_profile.rating) <= least(greatest(level_profile.width, 0), 300)
  )
  select
    count(distinct k.player_id),
    count(*),
    coalesce(sum((k.stats->'s'->>0)::numeric), 0),
    coalesce(sum((k.stats->'s'->>1)::numeric), 0),
    coalesce(sum((k.stats->'s'->>2)::numeric), 0),
    coalesce(sum((k.stats->'n'->>0)::int), 0),
    coalesce(sum((k.stats->'n'->>1)::int), 0),
    coalesce(sum((k.stats->'n'->>2)::int), 0),
    coalesce(sum((k.stats->>'ps')::numeric), 0),
    coalesce(sum((k.stats->>'pn')::int), 0),
    count(*) filter (where (k.stats->>'c')::boolean),
    count(*) filter (where (k.stats->>'c')::boolean and (k.stats->>'pn')::int > 0),
    coalesce(sum((k.stats->'m'->>0)::int), 0),
    coalesce(sum((k.stats->'m'->>1)::int), 0),
    coalesce(sum((k.stats->'m'->>2)::int), 0),
    coalesce(sum((k.stats->'m'->>3)::int), 0),
    coalesce(sum((k.stats->'m'->>4)::int), 0),
    coalesce(sum((k.stats->'m'->>5)::int), 0),
    coalesce(sum((k.stats->'m'->>6)::int), 0),
    coalesce(sum((k.stats->'m'->>7)::int), 0)
  from picked k
  where k.rank <= least(greatest(level_profile.per_player, 1), 100);
$$;

revoke all on function public.level_profile(text, smallint, integer, integer, integer, integer, uuid) from public;
grant execute on function public.level_profile(text, smallint, integer, integer, integer, integer, uuid) to anon, authenticated;
