import 'package:go_router/go_router.dart';
import 'package:travel_planner_app/feat/auth/provider/auth_provider.dart';
import 'package:travel_planner_app/feat/auth/screens/auth_screen.dart';
import 'package:travel_planner_app/feat/home/screens/home_screen.dart';
import 'package:travel_planner_app/feat/trip_planner/screens/trip_planner_screen.dart';

import '../feat/home/screens/trip_detail_screen.dart';
import '../feat/trip_planner/model/trip_plan.dart';

abstract final class AppRoutes {
  static const String auth = '/auth';
  static const String home = '/home';
  static const String tripPlanner = '/trip-planner';
  static const String tripDetail = '/trip-detail';
}

GoRouter createAppRouter(AuthProvider authProvider) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: authProvider,
    redirect: (context, state) {
      final isAuthenticated = authProvider.isAuthenticated;
      final isOnAuthRoute = state.matchedLocation == AppRoutes.auth;

      if (!isAuthenticated && !isOnAuthRoute) {
        return AppRoutes.auth;
      }
      if (isAuthenticated && isOnAuthRoute) {
        return AppRoutes.home;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.auth,
        name: 'auth',
        builder: (context, state) => const AuthScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.tripPlanner,
        name: 'tripPlanner',
        builder: (context, state) => const TripPlannerScreen(),
      ),
      GoRoute(
        path: AppRoutes.tripDetail,
        name: 'tripDetail',
        redirect: (context, state) {
          if (state.extra is! TripPlan) {
            return AppRoutes.home;
          }
          return null;
        },
        builder: (context, state) =>
            TripDetailScreen(tripPlan: state.extra! as TripPlan),
      ),
    ],
  );
}
