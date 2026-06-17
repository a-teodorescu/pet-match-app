import 'package:flutter/material.dart';

import 'app_router.dart';
import 'app_theme.dart';

class PetMatchApp extends StatelessWidget {
  const PetMatchApp({
    super.key,
    required this.supabaseReady,
  });

  final bool supabaseReady;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'PetMatch',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: createAppRouter(supabaseReady: supabaseReady),
    );
  }
}
