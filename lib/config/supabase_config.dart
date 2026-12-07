/// Projet Supabase partagé par tous les visiteurs (voir
/// supabase/migrations).
///
/// L'URL et la clé publique ne sont pas dans le dépôt (public) : elles sont
/// lues à la compilation dans `supabase.json`, fichier local non versionné
/// (modèle : `supabase.example.json`), avec
/// `--dart-define-from-file=supabase.json`. Elles restent visibles dans le
/// site compilé : c'est normal pour une clé publique, ce sont les règles
/// d'accès de la base qui la protègent. Ne jamais y mettre la clé secrète
/// (« service_role » / « secret »).
///
/// URL ou clé vide (fichier absent ou vide) : l'app fonctionne sans
/// Supabase (cache local puis chess.com).
class SupabaseConfig {
  /// URL du projet (https://xxxx.supabase.co).
  static const String url = String.fromEnvironment('SUPABASE_URL');

  /// Clé publique (« publishable » ou « anon »).
  static const String publicKey = String.fromEnvironment('SUPABASE_PUBLIC_KEY');

  static bool get enabled => url.isNotEmpty && publicKey.isNotEmpty;
}
