import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:travel_planner_app/core/route.dart';
import 'package:travel_planner_app/core/services/firestore_service.dart';
import 'package:travel_planner_app/feat/auth/provider/auth_provider.dart';
import 'package:travel_planner_app/feat/home/model/home_trip_summary.dart';
import 'package:travel_planner_app/feat/home/provider/home_provider.dart';
import 'package:travel_planner_app/feat/home/widgets/trip_plan_card.dart';
import 'package:travel_planner_app/feat/home/widgets/user_profile_header.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.firestoreService});

  final StoreService? firestoreService;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    return ChangeNotifierProvider<HomeProvider>(
      key: ValueKey(user?.uid),
      create: (context) => HomeProvider(
        firestoreService: firestoreService ?? context.read<StoreService>(),
        userId: user?.uid,
      )..loadTrips(),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  Future<void> _handleSignOut(BuildContext context) async {
    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.signOut();
    if (!context.mounted) return;
    if (!success) {
      final message = authProvider.errorMessage;
      if (message != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
        authProvider.clearError();
      }
    }
  }

  Future<void> _openTripPlanner(BuildContext context) async {
    final homeProvider = context.read<HomeProvider>();
    await context.push(AppRoutes.tripPlanner);
    if (!context.mounted) return;
    await homeProvider.loadTrips(silent: true);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final home = context.watch<HomeProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Travel Planner'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: auth.isLoading ? null : () => _handleSignOut(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => context.read<HomeProvider>().loadTrips(silent: true),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      UserProfileHeader(user: auth.user, stats: home.stats),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Text(
                            'Your Trips',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (home.isRefreshing) ...[
                            const SizedBox(width: 10),
                            SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: colorScheme.primary,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (home.isLoading && !home.hasTrips)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 48),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (home.status == HomeLoadStatus.error &&
                          !home.hasTrips)
                        _ErrorStateCard(
                          message:
                              home.errorMessage ??
                              'Could not load your trips. Please try again.',
                          onRetry: () =>
                              context.read<HomeProvider>().loadTrips(),
                        )
                      else if (!home.hasTrips)
                        _EmptyTripsCard(
                          onPlanTrip: () => _openTripPlanner(context),
                        )
                      else ...[
                        if (home.errorMessage != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _InlineErrorBanner(
                              message: home.errorMessage!,
                              onDismiss: () =>
                                  context.read<HomeProvider>().clearError(),
                            ),
                          ),
                        for (var i = 0; i < home.trips.length; i++)
                          Padding(
                            key: ValueKey(
                              home.trips[i].id ??
                                  '${home.trips[i].destination}-${home.trips[i].createdAt.toIso8601String()}',
                            ),
                            padding: EdgeInsets.only(
                              bottom: i == home.trips.length - 1 ? 0 : 12,
                            ),
                            child: TripPlanCard(
                              trip: home.trips[i],
                              onTap: () => context.push(
                                AppRoutes.tripDetail,
                                extra: home.trips[i].tripPlan,
                              ),
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Plan a trip',
        onPressed: () => _openTripPlanner(context),
        child: const Icon(Icons.travel_explore),
      ),
    );
  }
}

class _EmptyTripsCard extends StatelessWidget {
  const _EmptyTripsCard({required this.onPlanTrip});

  final VoidCallback onPlanTrip;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
        child: Column(
          children: [
            Icon(
              Icons.luggage_outlined,
              size: 48,
              color: colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'No trips planned yet',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'Your trips and itineraries will appear here.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onPlanTrip,
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Plan Your First Trip'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorStateCard extends StatelessWidget {
  const _ErrorStateCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.cloud_off_outlined, size: 40, color: colorScheme.error),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.tonal(
              onPressed: onRetry,
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}

class _InlineErrorBanner extends StatelessWidget {
  const _InlineErrorBanner({required this.message, required this.onDismiss});

  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            size: 18,
            color: colorScheme.onErrorContainer,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onErrorContainer,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Dismiss',
            visualDensity: VisualDensity.compact,
            onPressed: onDismiss,
            icon: Icon(
              Icons.close,
              size: 18,
              color: colorScheme.onErrorContainer,
            ),
          ),
        ],
      ),
    );
  }
}
