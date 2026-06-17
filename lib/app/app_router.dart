import 'package:go_router/go_router.dart';

import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/register_screen.dart';
import '../features/chat/presentation/chat_list_screen.dart';
import '../features/discover/presentation/discover_screen.dart';
import '../features/matches/presentation/matches_screen.dart';
import '../features/pets/presentation/add_pet_screen.dart';
import '../features/pets/presentation/my_pets_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../shared/widgets/main_shell.dart';

GoRouter createAppRouter({required bool supabaseReady}) {
  return GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => LoginScreen(supabaseReady: supabaseReady),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => RegisterScreen(supabaseReady: supabaseReady),
      ),
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: '/discover',
            builder: (context, state) => const DiscoverScreen(),
          ),
          GoRoute(
            path: '/my-pets',
            builder: (context, state) => const MyPetsScreen(),
          ),
          GoRoute(
            path: '/add-pet',
            builder: (context, state) => const AddPetScreen(),
          ),
          GoRoute(
            path: '/matches',
            builder: (context, state) => const MatchesScreen(),
          ),
          GoRoute(
            path: '/chat',
            builder: (context, state) => const ChatListScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
    ],
  );
}
