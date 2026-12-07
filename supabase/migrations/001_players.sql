-- Pays des joueurs chess.com, partagés entre tous les visiteurs de l'app.
--
-- chess.com ne donne le pays que dans le profil de chaque joueur (un appel
-- par adversaire). L'app regarde d'abord son cache local, puis cette table,
-- et n'interroge chess.com que pour les joueurs absents ou périmés, qu'elle
-- enregistre ensuite ici pour les visiteurs suivants.
--
-- À exécuter une fois dans le SQL Editor du projet Supabase.
-- Aucune donnée sur les visiteurs de l'app : seulement l'identifiant, le
-- pseudo et le pays de joueurs chess.com, tous publics sur chess.com.

create table if not exists public.players (
  -- Identifiant chess.com du joueur (champ `uuid` des joueurs dans les
  -- parties) : contrairement au pseudo, il ne change jamais.
  player_id uuid primary key,
  -- Dernier pseudo connu, en minuscules (l'API des profils chess.com ne
  -- connaît que lui).
  username text not null
    check (username = lower(username) and username ~ '^[a-z0-9_-]{1,50}$'),
  -- Code pays chess.com (FR, US, XE pour l'Angleterre, XX international…).
  -- Pas de « inconnu » : un compte introuvable peut n'être qu'un ancien
  -- pseudo, l'app le garde pour elle.
  country text not null
    check (country ~ '^[A-Z]{2}$'),
  -- Dernière vérification auprès de chess.com, fixée par la base (voir
  -- save_player_countries) : un client ne peut pas l'antidater.
  country_checked_at timestamptz not null default now()
);

-- Aucun accès direct à la table : tout passe par les deux fonctions
-- ci-dessous, qui fixent les règles (lecture des pays valides, ajout, mise
-- à jour seulement d'un pays périmé).
alter table public.players enable row level security;
revoke all on table public.players from anon, authenticated;

-- Durée de validité d'un pays : 90 jours (même durée que le cache local,
-- PlayerCountryCacheService.validity).

-- Pays encore valides parmi les joueurs [ids] (500 au plus par appel).
create or replace function public.get_player_countries(ids uuid[])
returns table (player_id uuid, country text)
language sql
stable
security definer
set search_path = ''
as $$
  select p.player_id, p.country
  from public.players p
  where p.player_id = any (ids[1:500])
    and p.country_checked_at > now() - interval '90 days';
$$;

-- Enregistre des pays lus sur chess.com :
-- [{ "id": "<uuid>", "username": "pseudo", "country": "FR" }, ...]
-- (500 au plus par appel). Un joueur inconnu est ajouté ; un joueur connu
-- n'est mis à jour (pays et pseudo) que si son pays est périmé. Les entrées
-- mal formées sont ignorées.
create or replace function public.save_player_countries(entries jsonb)
returns void
language sql
volatile
security definer
set search_path = ''
as $$
  insert into public.players as p (player_id, username, country, country_checked_at)
  select e.id::uuid, e.username, e.country, now()
  from (
    -- Un identifiant en double ferait échouer tout l'envoi : on n'en garde qu'un.
    select distinct on (x->>'id') x->>'id' as id, x->>'username' as username, x->>'country' as country
    from jsonb_array_elements(case when jsonb_typeof(entries) = 'array' then entries else '[]'::jsonb end) x
    limit 500
  ) e
  where e.id ~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
    and e.username ~ '^[a-z0-9_-]{1,50}$'
    and e.country ~ '^[A-Z]{2}$'
  on conflict (player_id) do update
    set username = excluded.username,
        country = excluded.country,
        country_checked_at = now()
    where p.country_checked_at <= now() - interval '90 days';
$$;

revoke all on function public.get_player_countries(uuid[]) from public;
revoke all on function public.save_player_countries(jsonb) from public;
grant execute on function public.get_player_countries(uuid[]) to anon, authenticated;
grant execute on function public.save_player_countries(jsonb) to anon, authenticated;
