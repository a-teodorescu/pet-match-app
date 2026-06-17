import 'package:flutter_dotenv/flutter_dotenv.dart';

class Env {
  static String get supabaseUrl => dotenv.maybeGet('SUPABASE_URL') ?? '';

  static String get supabaseKey {
    final publishableKey = dotenv.maybeGet('SUPABASE_PUBLISHABLE_KEY') ?? '';
    if (publishableKey.isNotEmpty) return publishableKey;

    return dotenv.maybeGet('SUPABASE_ANON_KEY') ?? '';
  }

  static bool get hasSupabaseConfig {
    final url = supabaseUrl.trim();
    final key = supabaseKey.trim();

    return url.isNotEmpty &&
        key.isNotEmpty &&
        !url.contains('your-project-ref') &&
        !key.contains('your-publishable-or-anon-key');
  }
}
