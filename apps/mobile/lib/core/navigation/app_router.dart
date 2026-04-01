import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/map/presentation/screens/map_shell_screen.dart';
import '../../features/navigation/presentation/screens/navigation_session_screen.dart';
import '../../features/places/presentation/screens/saved_places_screen.dart';
import '../../features/search/presentation/screens/search_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/trips/presentation/screens/trip_history_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const MapShellScreen(),
      ),
      GoRoute(
        path: '/search',
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        path: '/navigation',
        builder: (context, state) => const NavigationSessionScreen(),
      ),
      GoRoute(
        path: '/places',
        builder: (context, state) => const SavedPlacesScreen(),
      ),
      GoRoute(
        path: '/trips',
        builder: (context, state) => const TripHistoryScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
});

