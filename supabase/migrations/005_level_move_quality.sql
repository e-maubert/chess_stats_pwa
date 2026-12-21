-- Qualité des coups de chaque camp (carte « Qualité des coups ») dans
-- game_scores, et sa moyenne pour les joueurs du même niveau (anneau
-- « Joueurs de ton niveau »).
--
-- `qualities` : {"v": version, "q": [11 entiers]}, le nombre de coups du camp
-- par qualité, dans l'ordre de MoveQuality (théorie, génial, très bon, seul
-- coup, parfait, excellent, correct, imprécis, erreur, occasion manquée,
-- gaffe) ; v = MoveClassificationService.version (règles de classement).
-- Facultatif : les lignes enregistrées avant restent sans (null) et se
-- complètent quand un visiteur relit la partie. Comme les composantes, tout
-- se recalcule depuis les positions de game_evals : un visiteur qui relit
-- une partie vérifie aussi ces nombres et signale la ligne s'ils diffèrent.
--
-- À exécuter une fois dans le SQL Editor du projet Supabase, après
-- 004_level_profile.sql. Sans elle, l'app fonctionne comme avant : la carte
-- compare aux adversaires.

alter table public.game_scores add column if not exists qualities jsonb;

-- Forme attendue de `qualities` (voir plus haut) ; [stats] : composantes de
-- la même ligne, dont le nombre de coups joués (m[6]) borne le total.
create or replace function public.valid_side_qualities(qualities jsonb, stats jsonb)
returns boolean
language plpgsql
immutable
set search_path = ''
as $$
declare
  i int;
  v jsonb;
  total int := 0;
begin
  if jsonb_typeof(qualities) is distinct from 'object' then return false; end if;
  if coalesce(qualities->>'v', '') !~ '^[0-9]{1,4}$' then return false; end if;
  if jsonb_typeof(qualities->'q') is distinct from 'array' or jsonb_array_length(qualities->'q') <> 11 then
    return false;
  end if;
  for i in 0..10 loop
    v := qualities->'q'->i;
    if jsonb_typeof(v) is distinct from 'number' or (v #>> '{}') !~ '^[0-9]{1,4}$' then return false; end if;
    total := total + (v #>> '{}')::int;
  end loop;
  return total <= coalesce((stats->'m'->>6)::int, 0);
end;
$$;

-- Comme dans 003_game_scores.sql, avec en plus "qualities" (facultatif ;
-- mal formé = ignoré). Une ligne déjà présente n'est jamais remplacée, mais
-- reçoit ses qualities si elle n'en avait pas.
create or replace function public.save_game_scores(entries jsonb)
returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  e jsonb;
begin
  delete from public.game_scores s where s.created_at < now() - interval '1 year';
  if jsonb_typeof(entries) is distinct from 'array' then return; end if;
  for e in select value from jsonb_array_elements(entries) limit 200 loop
    if jsonb_typeof(e) is distinct from 'object'
       or coalesce(e->>'game_id', '') !~ '^(live|daily)/[0-9]{1,15}$'
       or coalesce(e->>'engine', '') !~ '^[a-z0-9./-]{1,40}$'
       or coalesce(e->>'version', '') !~ '^[0-9]{1,4}$'
       or coalesce(e->>'color', '') not in ('w', 'b')
       or coalesce(e->>'player_id', '') !~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
       or (jsonb_typeof(e->'rating') <> 'null' and coalesce(e->>'rating', '') !~ '^[0-9]{3,4}$')
       or coalesce(e->>'time_class', '') not in ('bullet', 'blitz', 'rapid', 'daily')
       or jsonb_typeof(e->'rated') is distinct from 'boolean'
       or coalesce(e->>'played_on', '') !~ '^20[0-9]{2}-[01][0-9]-[0-3][0-9]$'
       or not public.valid_side_stats(e->'stats') then
      continue;
    end if;
    begin
      insert into public.game_scores
        (game_id, engine, version, color, player_id, rating, time_class, rated, played_on, stats, qualities)
      select e->>'game_id', e->>'engine', (e->>'version')::smallint, e->>'color', (e->>'player_id')::uuid,
             (e->>'rating')::int, e->>'time_class', (e->>'rated')::boolean, (e->>'played_on')::date, e->'stats',
             case when public.valid_side_qualities(e->'qualities', e->'stats') then e->'qualities' end
      where exists (
        select 1 from public.game_evals g where g.game_id = e->>'game_id' and g.engine = e->>'engine'
      )
      on conflict (game_id, engine, version, color) do update
        set qualities = excluded.qualities
        where public.game_scores.qualities is null and excluded.qualities is not null;
    exception when others then
      -- Valeur hors limites (classement, date impossible…) : ligne ignorée.
      null;
    end;
  end loop;
end;
$$;

-- Comme dans 003_game_scores.sql, avec les qualities (null si absentes).
drop function if exists public.get_game_scores(text[], text, smallint);
create function public.get_game_scores(ids text[], engine text, version smallint)
returns table (game_id text, color text, player_id uuid, stats jsonb, qualities jsonb)
language sql
stable
security definer
set search_path = ''
as $$
  select s.game_id, s.color, s.player_id, s.stats, s.qualities
  from public.game_scores s
  where s.game_id = any (ids[1:100])
    and s.engine = get_game_scores.engine
    and s.version = get_game_scores.version
    and s.reports < 2;
$$;

-- Qualité des coups additionnée des joueurs du même niveau : mêmes règles
-- que level_profile (004_level_profile.sql) pour choisir les joueurs, puis
-- les [per_player] parties les plus récentes de chacun qui ont des
-- qualities de la version [quality_version]. Rien d'identifiant : le
-- nombre de joueurs et de parties, et les 11 sommes.
create or replace function public.level_move_quality(
  time_class text,
  version smallint,
  quality_version smallint,
  rating integer,
  width integer,
  days integer,
  per_player integer,
  exclude uuid default null
)
returns table (players bigint, games bigint, counts bigint[])
language sql
stable
security definer
set search_path = ''
as $$
  with period as (
    select distinct on (s.game_id, s.color) s.player_id, s.rating, s.played_on, s.created_at, s.qualities
    from public.game_scores s
    where s.time_class = level_move_quality.time_class
      and s.version = level_move_quality.version
      and s.rated
      and s.reports < 2
      and s.rating is not null
      and s.played_on >= current_date - least(greatest(level_move_quality.days, 1), 365)
      and (level_move_quality.exclude is null or s.player_id <> level_move_quality.exclude)
    order by s.game_id, s.color, s.created_at desc
  ),
  levels as (
    select p.player_id, percentile_cont(0.5) within group (order by p.rating) as median
    from period p
    group by p.player_id
  ),
  picked as (
    select p.player_id, p.qualities,
           row_number() over (partition by p.player_id order by p.played_on desc, p.created_at desc) as rank
    from period p
    join levels l on l.player_id = p.player_id
    where abs(l.median - level_move_quality.rating) <= least(greatest(level_move_quality.width, 0), 300)
      and (p.qualities->>'v')::int = level_move_quality.quality_version
  ),
  kept as (
    select k.player_id, k.qualities
    from picked k
    where k.rank <= least(greatest(level_move_quality.per_player, 1), 100)
  )
  select
    (select count(distinct k.player_id) from kept k),
    (select count(*) from kept k),
    array(
      select coalesce(sum((k.qualities->'q'->>i)::bigint), 0)
      from generate_series(0, 10) as i
      left join kept k on true
      group by i
      order by i
    );
$$;

-- Supabase donne d'office le droit d'exécuter les nouvelles fonctions à anon
-- et authenticated : valid_side_qualities ne sert qu'à save_game_scores.
revoke all on function public.valid_side_qualities(jsonb, jsonb) from public, anon, authenticated;
revoke all on function public.save_game_scores(jsonb) from public;
grant execute on function public.save_game_scores(jsonb) to anon, authenticated;
revoke all on function public.get_game_scores(text[], text, smallint) from public;
grant execute on function public.get_game_scores(text[], text, smallint) to anon, authenticated;
revoke all on function public.level_move_quality(text, smallint, smallint, integer, integer, integer, integer, uuid) from public;
grant execute on function public.level_move_quality(text, smallint, smallint, integer, integer, integer, integer, uuid) to anon, authenticated;
