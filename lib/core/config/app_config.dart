/// Build-time configuration. Only the public Supabase anon key belongs in the
/// client; private AI provider keys are stored as Supabase Function secrets.
class AppConfig {
  AppConfig._();

  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY');
  static const String redirectUri = 'ieltsmasterai://login-callback';

  static String get supabaseBaseUrl =>
      supabaseUrl.trim().replaceFirst(RegExp(r'/+$'), '');

  static bool get hasSupabase =>
      supabaseBaseUrl.startsWith('https://') && supabaseAnonKey.isNotEmpty;

  static Uri get aiFunctionUri =>
      Uri.parse('$supabaseBaseUrl/functions/v1/ai-tutor');
}
