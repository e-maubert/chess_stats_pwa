import 'package:web/web.dart' as web;

/// Nouvel onglet sans accès à cette page (`noopener`).
void openInNewTab(String url) => web.window.open(url, '_blank', 'noopener');
