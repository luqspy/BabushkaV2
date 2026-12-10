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

  /// True when the app was built with backend credentials.
  static bool get hasBackend =>
      supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;
}
