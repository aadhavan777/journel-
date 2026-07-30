import 'package:go_router/go_router.dart';
import '../features/home/screens/home_dashboard_screen.dart';
import '../features/settings/screens/settings_screen.dart';
import '../features/search/screens/search_filter_screen.dart';
import '../features/calendar/screens/calendar_view_screen.dart';
import '../features/recycle_bin/screens/recycle_bin_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeDashboardScreen(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/search',
      builder: (context, state) => const SearchFilterScreen(),
    ),
    GoRoute(
      path: '/calendar',
      builder: (context, state) => const CalendarViewScreen(),
    ),
    GoRoute(
      path: '/recycle-bin',
      builder: (context, state) => const RecycleBinScreen(),
    ),
  ],
);
