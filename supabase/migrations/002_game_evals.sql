-- Analyses Stockfish des parties chess.com, partagées entre tous les
-- visiteurs de l'app.
--
-- Analyser une partie prend ~5 s dans le navigateur. Une partie analysée par
-- un visiteur est gardée ici : les suivants (le même joueur, son adversaire,
-- quelqu'un qui prépare une partie contre lui) la relisent aussitôt.
--
-- Seulement des données brutes : l'évaluation de chaque position par le
-- moteur, jamais les notes, coups classés ni gaffes, que l'app recalcule.
-- Chaque visiteur qui relit une partie réanalyse 2 positions au hasard et la
-- signale si le moteur n'est pas d'accord ; 2 signalements l'effacent (elle
-- sera simplement recalculée).
--
-- À exécuter une fois dans le SQL Editor du projet Supabase, après
-- 001_players.sql. Aucune donnée sur les visiteurs de l'app.

create table if not exists public.game_evals (
  -- Partie chess.com, tirée de son adresse : `live/123456789` ou
  -- `daily/123456789`.
  game_id text not null
    check (game_id ~ '^(live|daily)/[0-9]{1,15}$'),
  -- Moteur et réglages (ex. `sf19-lite/100ms/d18`) : des analyses faites
  -- avec d'autres réglages ne se mélangent pas.
  engine text not null
    check (engine ~ '^[a-z0-9./-]{1,40}$'),
  -- Une entrée par position, de la position initiale à la dernière :
  -- [éval, meilleur coup, éval du 2e coup, indicateurs]
  --   éval : centipions du point de vue des blancs, de -1000 à 1000 (mat) ;
  --   meilleur coup : UCI (`e2e4`, `e7e8q`) ou null ;
  --   éval du 2e coup : idem, ou null ;
  --   indicateurs : 1 = base d'ouvertures Lichess, 2 = mat (cumulables).
  positions jsonb not null,
  -- Signalements de visiteurs dont le moteur n'est pas d'accord.
  reports smallint not null default 0,
  -- Ajout, fixé par la base ; les analyses de plus d'un an sont effacées.
  created_at timestamptz not null default now(),
  primary key (game_id, engine)
);

create index if not exists game_evals_created_at on public.game_evals (created_at);

-- Aucun accès direct à la table : tout passe par les fonctions ci-dessous.
alter table public.game_evals enable row level security;
revoke all on table public.game_evals from anon, authenticated;

-- Forme attendue de `positions` (voir plus haut). Conditions imbriquées :
-- chaque conversion n'est faite qu'une fois la forme vérifiée.
create or replace function public.valid_game_positions(positions jsonb)
returns boolean
language plpgsql
immutable
set search_path = ''
as $$
declare
  p jsonb;
begin
  if jsonb_typeof(positions) is distinct from 'array' then return false; end if;
  if jsonb_array_length(positions) not between 2 and 1200 then return false; end if;
  for p in select value from jsonb_array_elements(positions) loop
    if jsonb_typeof(p) <> 'array' then return false; end if;
    if jsonb_array_length(p) <> 4 then return false; end if;
    -- Éval.
    if jsonb_typeof(p->0) <> 'number' or (p->>0) !~ '^-?[0-9]{1,4}$' then return false; end if;
    if abs((p->>0)::int) > 1000 then return false; end if;
    -- Meilleur coup.
    if jsonb_typeof(p->1) <> 'null' then
      if jsonb_typeof(p->1) <> 'string' or (p->>1) !~ '^[a-h][1-8][a-h][1-8][qrbn]?$' then return false; end if;
    end if;
    -- Éval du 2e coup.
    if jsonb_typeof(p->2) <> 'null' then
      if jsonb_typeof(p->2) <> 'number' or (p->>2) !~ '^-?[0-9]{1,4}$' then return false; end if;
      if abs((p->>2)::int) > 1000 then return false; end if;
    end if;
    -- Indicateurs.
    if jsonb_typeof(p->3) <> 'number' or (p->>3) not in ('0', '1', '2', '3') then return false; end if;
  end loop;
  return true;
end;
$$;

-- Analyses des parties [ids] (100 au plus par appel) faites avec [engine].
create or replace function public.get_game_evals(ids text[], engine text)
returns table (game_id text, positions jsonb)
language sql
stable
security definer
set search_path = ''
as $$
  select g.game_id, g.positions
  from public.game_evals g
  where g.game_id = any (ids[1:100])
    and g.engine = get_game_evals.engine
    and g.reports < 2;
$$;

-- Enregistre l'analyse d'une partie. Une analyse déjà présente n'est jamais
-- remplacée ; une analyse mal formée est ignorée. Efface au passage les
-- analyses de plus d'un an.
create or replace function public.save_game_eval(game_id text, engine text, positions jsonb)
returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
begin
  delete from public.game_evals g where g.created_at < now() - interval '1 year';
  if save_game_eval.game_id !~ '^(live|daily)/[0-9]{1,15}$'
     or save_game_eval.engine !~ '^[a-z0-9./-]{1,40}$'
     or not public.valid_game_positions(save_game_eval.positions) then
    return;
  end if;
  insert into public.game_evals (game_id, engine, positions)
  values (save_game_eval.game_id, save_game_eval.engine, save_game_eval.positions)
  on conflict do nothing;
end;
$$;

-- Signale une analyse que le moteur du visiteur contredit ; au 2e
-- signalement, elle est effacée.
create or replace function public.report_game_eval(game_id text, engine text)
returns void
language sql
volatile
security definer
set search_path = ''
as $$
  update public.game_evals g
  set reports = g.reports + 1
  where g.game_id = report_game_eval.game_id and g.engine = report_game_eval.engine;
  delete from public.game_evals g
  where g.game_id = report_game_eval.game_id and g.engine = report_game_eval.engine and g.reports >= 2;
$$;

-- Supabase donne d'office le droit d'exécuter les nouvelles fonctions à anon
-- et authenticated : celle-ci ne sert qu'aux fonctions ci-dessus.
revoke all on function public.valid_game_positions(jsonb) from public, anon, authenticated;
revoke all on function public.get_game_evals(text[], text) from public;
revoke all on function public.save_game_eval(text, text, jsonb) from public;
revoke all on function public.report_game_eval(text, text) from public;
grant execute on function public.get_game_evals(text[], text) to anon, authenticated;
grant execute on function public.save_game_eval(text, text, jsonb) to anon, authenticated;
grant execute on function public.report_game_eval(text, text) to anon, authenticated;
