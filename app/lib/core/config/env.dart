/// Build-time configuration passed with `--dart-define-from-file=env/dev.json`.
/// See env/example.json.
class Env {
  const Env._();

  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');

  /// Supabase publishable (anon) key. Safe to ship in the app: all access is
  /// governed by row-level security.
  static const supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  /// True when no SMS provider is connected and only the demo phone numbers
  /// in supabase/seed.sql can sign in. The sign-in screens then say so.
  static const smsIsDemo = bool.fromEnvironment('SMS_DEMO');

  /// Google Maps key (free tier: Maps SDK for Android/iOS and the Maps
  /// JavaScript API). Without it the app still works and says the map is not
  /// set up; places and times are shown in words instead.
  static const mapsApiKey = String.fromEnvironment('MAPS_API_KEY');

  /// True when the app was built with backend credentials.
  static bool get hasBackend =>
      supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;
}
