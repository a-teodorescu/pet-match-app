import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/pet_match_app.dart';
import 'core/config/env.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  bool supabaseReady = false;

  try {
    await dotenv.load(fileName: '.env');

    if (Env.hasSupabaseConfig) {
      await Supabase.initialize(
        url: Env.supabaseUrl,
        anonKey: Env.supabaseKey,
      );
      supabaseReady = true;
    } else {
      debugPrint(
        'Supabase config lipsește sau este placeholder. Completează .env pentru conectare reală.',
      );
    }
  } catch (error) {
    debugPrint('Nu am putut încărca .env sau inițializa Supabase: $error');
  }

  runApp(PetMatchApp(supabaseReady: supabaseReady));
}
