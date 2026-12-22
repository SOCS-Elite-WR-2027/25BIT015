/// Compile-time configuration for Festivo.
///
/// Supabase credentials are supplied at build time with `--dart-define`:
///
/// ```sh
/// flutter build apk --release \
///   --dart-define=FESTIVO_SUPABASE_URL=https://xxxx.supabase.co \
///   --dart-define=FESTIVO_SUPABASE_ANON_KEY=<anon-key>
/// ```
///
/// The anon key is a *public* client key (safe to ship in an app bundle).
/// The service-role key must NEVER be passed to the app.
///
/// When the values are absent the app runs in offline/local mode: festival
/// content, checklists and preferences all work from bundled data and no
/// account or backend is required for any feature.
class AppConfig {
  const AppConfig._();

  static const String supabaseUrl =
      String.fromEnvironment('FESTIVO_SUPABASE_URL');
  static const String supabaseAnonKey =
      String.fromEnvironment('FESTIVO_SUPABASE_ANON_KEY');

  /// True when a real Supabase project URL + anon key were supplied.
  static bool get isSupabaseConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  static const String appName = 'Festivo';
  static const String appVersion = '1.1.0';
  static const String supportEmail = 'support@festivo.app';

  static const String notConfiguredMessage =
      'This feature needs a Supabase project. Set FESTIVO_SUPABASE_URL and '
      'FESTIVO_SUPABASE_ANON_KEY with --dart-define. See BUILD_INSTRUCTIONS.md.';
}
