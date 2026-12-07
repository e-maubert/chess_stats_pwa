-- Composantes du profil (« Ton profil ») de chaque camp des parties
-- analysées, partagées entre tous les visiteurs : base des futures
-- comparaisons avec les joueurs du même niveau (même cadence, même tranche de
-- classement).
--
-- Pas des notes, mais ce qui sert à les calculer et s'additionne d'une
-- partie à l'autre (sommes des précisions des coups par phase, coups,
-- moments décisifs…). Tout se recalcule exactement, sans moteur, depuis les
-- positions de la partie dans game_evals : un visiteur qui relit une partie
-- vérifie ses lignes et les signale si elles ne correspondent pas ; 2
-- signalements les effacent. Effacer l'analyse d'une partie (game_evals)
-- efface aussi ses lignes ici.
--
-- À exécuter une fois dans le SQL Editor du projet Supabase, après
-- 002_game_evals.sql. Aucune donnée sur les visiteurs de l'app : seulement
-- des joueurs et des parties chess.com, publics.

create table if not exists public.game_scores (
  game_id text not null,
  engine text not null,
  -- Version du calcul des composantes (PlayerProfileService.statsVersion) :
  -- des composantes calculées autrement ne se mélangent pas.
  version smallint not null check (version between 1 and 1000),
  -- Camp : 'w' (blancs) ou 'b' (noirs).
  color text not null check (color in ('w', 'b')),
  -- Joueur de ce camp : identifiant chess.com (uuid).
  player_id uuid not null,
  -- Son classement après la partie et la cadence (publics sur chess.com).
  rating integer check (rating between 100 and 4000),
  time_class text not null check (time_class in ('bullet', 'blitz', 'rapid', 'daily')),
  rated boolean not null,
  played_on date not null,
  -- Composantes, voir valid_side_stats.
  stats jsonb not null,
  reports smallint not null default 0,
  created_at timestamptz not null default now(),
  primary key (game_id, engine, version, color),
  foreign key (game_id, engine) references public.game_evals (game_id, engine) on delete cascade
);

-- Comptes et moyennes par niveau : cadence, version, classement.
create index if not exists game_scores_level on public.game_scores (time_class, version, rating);

-- Aucun accès direct à la table : tout passe par les fonctions ci-dessous.
alter table public.game_scores enable row level security;
revoke all on table public.game_scores from anon, authenticated;

-- Forme attendue de `stats` :
-- {"s": [3 sommes], "n": [3 nombres de coups], "ps": somme, "pn": coups,
--  "c": pendule connue, "m": [8 entiers]}
--   s, n : précisions des coups (0 à 100) additionnées et coups notés, par
--          phase (ouverture, milieu de jeu, finale) ;
--   ps, pn : idem pour les coups joués sous pression du temps ;
--   c : pendule connue pour au moins un coup (true / false) ;
--   m : a eu une position gagnante (0/1), l'a gagnée (0/1), a eu une
--       position perdante (0/1), l'a sauvée (0/1), erreurs de l'adversaire,
--       erreurs punies, coups joués, gaffes.
create or replace function public.valid_side_stats(stats jsonb)
returns boolean
language plpgsql
immutable
set search_path = ''
as $$
declare
  i int;
  v jsonb;
begin
  if jsonb_typeof(stats) is distinct from 'object' then return false; end if;
  if jsonb_typeof(stats->'s') is distinct from 'array' or jsonb_array_length(stats->'s') <> 3 then return false; end if;
  if jsonb_typeof(stats->'n') is distinct from 'array' or jsonb_array_length(stats->'n') <> 3 then return false; end if;
  if jsonb_typeof(stats->'m') is distinct from 'array' or jsonb_array_length(stats->'m') <> 8 then return false; end if;
  if jsonb_typeof(stats->'c') is distinct from 'boolean' then return false; end if;
  -- Nombres de coups : entiers de 0 à 1000 ; sommes : de 0 à 100 par coup.
  for i in 0..3 loop
    if i < 3 then
      v := stats->'n'->i;
    else
      v := stats->'pn';
    end if;
    if jsonb_typeof(v) is distinct from 'number' or (v #>> '{}') !~ '^[0-9]{1,4}$' then return false; end if;
    if (v #>> '{}')::int > 1000 then return false; end if;
    if i < 3 then
      v := stats->'s'->i;
    else
      v := stats->'ps';
    end if;
    if jsonb_typeof(v) is distinct from 'number' then return false; end if;
    if (v #>> '{}')::numeric < 0 then return false; end if;
    if i < 3 then
      if (v #>> '{}')::numeric > 100 * (stats->'n'->>i)::int then return false; end if;
    else
      if (v #>> '{}')::numeric > 100 * (stats->>'pn')::int then return false; end if;
    end if;
  end loop;
  -- Moments décisifs.
  for i in 0..7 loop
    v := stats->'m'->i;
    if jsonb_typeof(v) is distinct from 'number' or (v #>> '{}') !~ '^[0-9]{1,4}$' then return false; end if;
    if (v #>> '{}')::int > (case when i < 4 then 1 else 1000 end) then return false; end if;
  end loop;
  -- Gagnée sans position gagnante, sauvée sans position perdante, plus
  -- d'erreurs punies que d'erreurs ou plus de gaffes que de coups :
  -- impossible.
  if (stats->'m'->>1)::int > (stats->'m'->>0)::int then return false; end if;
  if (stats->'m'->>3)::int > (stats->'m'->>2)::int then return false; end if;
  if (stats->'m'->>5)::int > (stats->'m'->>4)::int then return false; end if;
  if (stats->'m'->>7)::int > (stats->'m'->>6)::int then return false; end if;
  return true;
end;
$$;

-- Enregistre des lignes (200 au plus par appel) :
-- [{"game_id", "engine", "version", "color", "player_id", "rating",
--   "time_class", "rated", "played_on", "stats"}, ...]
-- Seulement pour une partie déjà dans game_evals ; une ligne déjà présente
-- n'est jamais remplacée ; une ligne mal formée est ignorée. Efface au
-- passage les lignes de plus d'un an.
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
        (game_id, engine, version, color, player_id, rating, time_class, rated, played_on, stats)
      select e->>'game_id', e->>'engine', (e->>'version')::smallint, e->>'color', (e->>'player_id')::uuid,
             (e->>'rating')::int, e->>'time_class', (e->>'rated')::boolean, (e->>'played_on')::date, e->'stats'
      where exists (
        select 1 from public.game_evals g where g.game_id = e->>'game_id' and g.engine = e->>'engine'
      )
      on conflict do nothing;
    exception when others then
      -- Valeur hors limites (classement, date impossible…) : ligne ignorée.
      null;
    end;
  end loop;
end;
$$;

-- Lignes des parties [ids] (100 au plus par appel) pour [engine] et
-- [version], pour les vérifier.
create or replace function public.get_game_scores(ids text[], engine text, version smallint)
returns table (game_id text, color text, player_id uuid, stats jsonb)
language sql
stable
security definer
set search_path = ''
as $$
  select s.game_id, s.color, s.player_id, s.stats
  from public.game_scores s
  where s.game_id = any (ids[1:100])
    and s.engine = get_game_scores.engine
    and s.version = get_game_scores.version
    and s.reports < 2;
$$;

-- Signale une ligne que le visiteur recalcule autrement ; au 2e
-- signalement, elle est effacée.
create or replace function public.report_game_score(game_id text, engine text, version smallint, color text)
returns void
language sql
volatile
security definer
set search_path = ''
as $$
  update public.game_scores s
  set reports = s.reports + 1
  where s.game_id = report_game_score.game_id and s.engine = report_game_score.engine
    and s.version = report_game_score.version and s.color = report_game_score.color;
  delete from public.game_scores s
  where s.game_id = report_game_score.game_id and s.engine = report_game_score.engine
    and s.version = report_game_score.version and s.color = report_game_score.color and s.reports >= 2;
$$;

-- Parties classées et joueurs distincts d'un niveau : cadence [time_class],
-- classement de [rating_min] (compris) à [rating_max] (non compris).
create or replace function public.level_count(time_class text, rating_min integer, rating_max integer, version smallint)
returns table (games bigint, players bigint)
language sql
stable
security definer
set search_path = ''
as $$
  select count(*), count(distinct s.player_id)
  from public.game_scores s
  where s.time_class = level_count.time_class
    and s.version = level_count.version
    and s.rating >= level_count.rating_min
    and s.rating < level_count.rating_max
    and s.rated
    and s.reports < 2;
$$;

-- Supabase donne d'office le droit d'exécuter les nouvelles fonctions à anon
-- et authenticated : celle-ci ne sert qu'aux fonctions ci-dessus.
revoke all on function public.valid_side_stats(jsonb) from public, anon, authenticated;
revoke all on function public.save_game_scores(jsonb) from public;
revoke all on function public.get_game_scores(text[], text, smallint) from public;
revoke all on function public.report_game_score(text, text, smallint, text) from public;
revoke all on function public.level_count(text, integer, integer, smallint) from public;
grant execute on function public.save_game_scores(jsonb) to anon, authenticated;
grant execute on function public.get_game_scores(text[], text, smallint) to anon, authenticated;
grant execute on function public.report_game_score(text, text, smallint, text) to anon, authenticated;
grant execute on function public.level_count(text, integer, integer, smallint) to anon, authenticated;
