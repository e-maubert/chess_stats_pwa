/// Projet Supabase partagé par tous les visiteurs (voir
/// supabase/migrations). Valeurs publiques, faites pour être dans l'app :
/// ce sont les règles d'accès de la base qui la protègent. Ne jamais mettre
/// ici la clé « service_role » / « secret ».
///
/// URL ou clé vide : l'app fonctionne sans Supabase (cache local puis
/// chess.com).
class SupabaseConfig {
  /// URL du projet (https://xxxx.supabase.co).
  static const String url = 'https://qnyspdmrxhpgxvlnktwl.supabase.co';

  /// Clé publique (« anon » ou « publishable »).
  static const String publicKey = 'sb_publishable_VQVBLg0nX6Px8LWE8t8ONQ_RPEr1sC1';

  static bool get enabled => url.isNotEmpty && publicKey.isNotEmpty;
}
