import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:travel_planner_app/core/route.dart';
import 'package:travel_planner_app/core/services/ai_service.dart';
import 'package:travel_planner_app/core/services/firestore_service.dart';
import 'package:travel_planner_app/feat/auth/provider/auth_provider.dart';
import 'package:travel_planner_app/feat/trip_planner/model/trip_plan_request.dart';
import 'package:travel_planner_app/feat/trip_planner/provider/trip_planner_provider.dart';
import 'package:travel_planner_app/feat/trip_planner/widgets/itinerary_overview_card.dart';
import 'package:travel_planner_app/feat/trip_planner/widgets/itinerary_view.dart';

class TripPlannerScreen extends StatelessWidget {
  const TripPlannerScreen({
    super.key,
    this.aiService,
    this.firestoreService,
    this.userId,
    this.nowProvider,
  });

  final AiService? aiService;
  final StoreService? firestoreService;
  final String? userId;
  final DateTime Function()? nowProvider;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<TripPlannerProvider>(
      create: (context) => TripPlannerProvider(
        aiService: aiService ?? context.read<AiService>(),
        firestoreService: firestoreService ?? context.read<StoreService>(),
        userId: userId ?? context.read<AuthProvider>().user?.uid,
      ),
      child: _TripPlannerView(nowProvider: nowProvider),
    );
  }
}

class _TripPlannerView extends StatelessWidget {
  const _TripPlannerView({this.nowProvider});

  final DateTime Function()? nowProvider;

  Future<void> _pickDateRange(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final provider = context.read<TripPlannerProvider>();
    final now = (nowProvider ?? DateTime.now)();
    final today = DateTime(now.year, now.month, now.day);
    final lastDate = DateTime(today.year + 2, today.month, today.day);
    final initialDateRange = provider.hasDateRange
        ? DateTimeRange(start: provider.startDate!, end: provider.endDate!)
        : null;

    final picked = await showDateRangePicker(
      context: context,
      firstDate: today,
      lastDate: lastDate,
      currentDate: today,
      initialDateRange: initialDateRange,
    );

    if (!context.mounted || picked == null) return;
    provider.setDateRange(picked.start, picked.end);
  }

  String? _formatDateRange(
    BuildContext context,
    TripPlannerProvider provider,
  ) {
    if (!provider.hasDateRange) return null;
    final loc = MaterialLocalizations.of(context);
    final startLabel = loc.formatMediumDate(provider.startDate!);
    final days = provider.dayCount!;
    if (days == 1) {
      return '$startLabel (1 day)';
    }
    final endLabel = loc.formatMediumDate(provider.endDate!);
    return '$startLabel – $endLabel ($days days)';
  }

  void _showSaveFailureSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: SnackBarAction(
            label: 'Retry',
            onPressed: () => _handleRetrySave(context),
          ),
        ),
      );
  }

  Future<void> _handleGenerate(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final provider = context.read<TripPlannerProvider>();
    final success = await provider.generateTripPlan();
    if (!context.mounted) return;
    if (!success) {
      final message = provider.errorMessage;
      if (message != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
        provider.clearError();
      }
      return;
    }

    final saveError = provider.saveErrorMessage;
    if (saveError != null) {
      _showSaveFailureSnackBar(context, saveError);
      provider.clearSaveError();
    }
  }

  Future<void> _handleRetrySave(BuildContext context) async {
    final provider = context.read<TripPlannerProvider>();
    final saved = await provider.retrySaveTripPlan();
    if (!context.mounted) return;

    if (saved) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Itinerary saved!')));
      return;
    }

    final saveError = provider.saveErrorMessage;
    if (saveError != null) {
      _showSaveFailureSnackBar(context, saveError);
      provider.clearSaveError();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TripPlannerProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final formattedRange = _formatDateRange(context, provider);
    final hasRouter = GoRouter.maybeOf(context) != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Trip Planner')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    enabled: !provider.isLoading,
                    textInputAction: TextInputAction.done,
                    onChanged: context
                        .read<TripPlannerProvider>()
                        .setDestination,
                    decoration: InputDecoration(
                      labelText: 'Where do you want to go?',
                      hintText: 'e.g., Kyoto, Japan',
                      prefixIcon: const Icon(Icons.place_outlined),
                      border: const OutlineInputBorder(),
                      errorText: provider.destinationError,
                    ),
                  ),
                  const SizedBox(height: 16),
                  InkWell(
                    borderRadius: BorderRadius.circular(4),
                    onTap: provider.isLoading
                        ? null
                        : () => _pickDateRange(context),
                    child: InputDecorator(
                      isEmpty: false,
                      decoration: InputDecoration(
                        labelText: 'When are you travelling?',
                        prefixIcon: const Icon(Icons.calendar_today_outlined),
                        suffixIcon: const Icon(Icons.date_range_outlined),
                        border: const OutlineInputBorder(),
                        enabled: !provider.isLoading,
                        errorText: provider.dateRangeError,
                      ),
                      child: Text(
                        formattedRange ?? 'Select travel dates',
                        style: formattedRange != null
                            ? textTheme.bodyLarge
                            : textTheme.bodyLarge?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'What is your budget?',
                    style: textTheme.bodyMedium?.copyWith(
                      color: provider.budgetError != null
                          ? colorScheme.error
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<TripBudget>(
                    segments: const [
                      ButtonSegment<TripBudget>(
                        value: TripBudget.low,
                        label: Text('Low'),
                      ),
                      ButtonSegment<TripBudget>(
                        value: TripBudget.moderate,
                        label: Text('Moderate'),
                      ),
                      ButtonSegment<TripBudget>(
                        value: TripBudget.high,
                        label: Text('High'),
                      ),
                    ],
                    selected: provider.budget == null
                        ? const <TripBudget>{}
                        : <TripBudget>{provider.budget!},
                    emptySelectionAllowed: true,
                    multiSelectionEnabled: false,
                    onSelectionChanged: provider.isLoading
                        ? null
                        : (selection) => context
                              .read<TripPlannerProvider>()
                              .setBudget(
                                selection.isEmpty ? null : selection.first,
                              ),
                  ),
                  if (provider.budgetError != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 12, top: 8),
                      child: Text(
                        provider.budgetError!,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.error,
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 52,
                    child: FilledButton.icon(
                      onPressed: provider.isLoading
                          ? null
                          : () => _handleGenerate(context),
                      icon: provider.isLoading
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: colorScheme.onPrimary,
                              ),
                            )
                          : const Icon(Icons.auto_awesome),
                      label: const Text('Generate Itinerary with AI'),
                    ),
                  ),
                  if (provider.itinerary != null) ...[
                    const SizedBox(height: 24),
                    ItineraryView(
                      tripPlan: provider.itinerary!,
                      saveStatus: provider.saveStatus,
                      onRetrySave: provider.saveStatus == TripSaveStatus.failed
                          ? () => _handleRetrySave(context)
                          : null,
                      onOpenDetail: hasRouter
                          ? () => context.push(
                              AppRoutes.tripDetail,
                              extra: provider.itinerary!,
                            )
                          : null,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
