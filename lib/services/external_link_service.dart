import 'external_link_stub.dart' if (dart.library.js_interop) 'external_link_web.dart' as platform;

/// Ouvre [url] (page d'un autre site) dans un nouvel onglet.
void openExternalLink(String url) => platform.openInNewTab(url);
