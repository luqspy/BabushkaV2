/// Mirrors the `user_role` enum in supabase/migrations.
enum UserRole {
  senior,
  caregiver,
  admin;

  static UserRole fromName(String value) =>
      UserRole.values.firstWhere((r) => r.name == value);

  String get homePath => '/$name';
}
