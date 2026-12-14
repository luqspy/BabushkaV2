import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// The web map needs Google's Maps JavaScript API on the page before the
/// first map is drawn. Loading it here, with the key from the build, keeps
/// the key out of web/index.html (and out of git). Returns false when there
/// is no key or the script cannot load, so the app shows its "no map" panel.
Future<bool> loadGoogleMaps(String apiKey) async {
  if (apiKey.isEmpty) return false;
  final done = Completer<bool>();
  final script = web.HTMLScriptElement()
    ..src =
        'https://maps.googleapis.com/maps/api/js'
        '?key=${Uri.encodeQueryComponent(apiKey)}&v=weekly'
    ..async = true;
  script.onload = ((web.Event _) => done.complete(true)).toJS;
  script.onerror = ((web.Event _) => done.complete(false)).toJS;
  web.document.head!.append(script);
  return done.future.timeout(
    const Duration(seconds: 10),
    onTimeout: () => false,
  );
}
