import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/app_config.dart';

/// Thrown when a feature requiring Supabase or an Edge Function is invoked in
/// a build where credentials were not supplied via `--dart-define`.
class BackendNotConfiguredException implements Exception {
  const BackendNotConfiguredException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Thin wrapper around [Supabase] so the rest of the app never crashes when
/// credentials are absent.
class SupabaseService {
  const SupabaseService._();

  static bool _initialized = false;

  static bool get isConfigured => AppConfig.isSupabaseConfigured;
  static bool get isReady => _initialized && isConfigured;

  static SupabaseClient? get client {
    if (!isReady) return null;
    return Supabase.instance.client;
  }

  static Future<void> initializeIfConfigured() async {
    if (!isConfigured || _initialized) return;
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabaseAnonKey,
    );
    _initialized = true;
  }

  static SupabaseClient requireClient() {
    final SupabaseClient? c = client;
    if (c == null) {
      throw const BackendNotConfiguredException(
        AppConfig.notConfiguredMessage,
      );
    }
    return c;
  }
}
