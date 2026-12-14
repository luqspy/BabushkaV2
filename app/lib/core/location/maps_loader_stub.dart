/// Phones read the Maps key from the build (AndroidManifest / Info.plist),
/// so there is nothing to load here.
Future<bool> loadGoogleMaps(String apiKey) async => apiKey.isNotEmpty;
