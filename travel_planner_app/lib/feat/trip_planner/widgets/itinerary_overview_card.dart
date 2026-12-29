import 'package:material_ui/material_ui.dart';
import 'package:travel_planner_app/feat/trip_planner/model/trip_plan.dart';

enum TripSaveStatus { idle, saving, saved, failed }

class ItineraryOverviewCard extends StatelessWidget {
  const ItineraryOverviewCard({
    super.key,
    required this.tripPlan,
    this.saveStatus,
    this.onRetrySave,
    this.onOpenDetail,
  });

  final TripPlan tripPlan;
  final TripSaveStatus? saveStatus;
  final VoidCallback? onRetrySave;
  final VoidCallback? onOpenDetail;

  String _formatDateRange(BuildContext context) {
    final loc = MaterialLocalizations.of(context);
    final startLabel = loc.formatMediumDate(tripPlan.startDate);
    final days = tripPlan.dayCount;
    if (days == 1) {
      return '$startLabel · 1 day';
    }
    final endLabel = loc.formatMediumDate(tripPlan.endDate);
    return '$startLabel – $endLabel · $days days';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card.outlined(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            color: colorScheme.primaryContainer.withValues(alpha: 0.55),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                _InfoPill(
                  icon: Icons.place_outlined,
                  label: tripPlan.destination,
                  backgroundColor: colorScheme.surface.withValues(alpha: 0.85),
                  foregroundColor: colorScheme.onSurface,
                ),
                if (saveStatus != null && saveStatus != TripSaveStatus.idle)
                  _SaveStatusBadge(
                    status: saveStatus!,
                    onRetry: onRetrySave,
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tripPlan.title,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _InfoPill(
                      icon: Icons.calendar_today_outlined,
                      label: _formatDateRange(context),
                      backgroundColor: colorScheme.surfaceContainerHighest,
                      foregroundColor: colorScheme.onSurfaceVariant,
                    ),
                    _InfoPill(
                      icon: Icons.account_balance_wallet_outlined,
                      label: '${tripPlan.budget.label} Budget',
                      backgroundColor: colorScheme.secondaryContainer,
                      foregroundColor: colorScheme.onSecondaryContainer,
                    ),
                    if (tripPlan.estimatedTotalCost != null)
                      _InfoPill(
                        icon: Icons.payments_outlined,
                        label: tripPlan.estimatedTotalCost!,
                        backgroundColor: colorScheme.tertiaryContainer,
                        foregroundColor: colorScheme.onTertiaryContainer,
                      ),
                  ],
                ),
                if (tripPlan.summary.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    tripPlan.summary,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      height: 1.45,
                    ),
                  ),
                ],
                if (onOpenDetail != null) ...[
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: onOpenDetail,
                      icon: const Icon(Icons.open_in_full, size: 18),
                      label: const Text('View Full Itinerary'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: foregroundColor),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: textTheme.labelMedium?.copyWith(
                color: foregroundColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SaveStatusBadge extends StatelessWidget {
  const _SaveStatusBadge({required this.status, this.onRetry});

  final TripSaveStatus status;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final (
      Color backgroundColor,
      Color foregroundColor,
      Widget leading,
      String label,
    ) = switch (status) {
      TripSaveStatus.saving => (
        colorScheme.surface.withValues(alpha: 0.9),
        colorScheme.primary,
        SizedBox(
          width: 12,
          height: 12,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: colorScheme.primary,
          ),
        ),
        'Saving...',
      ),
      TripSaveStatus.saved => (
        colorScheme.surface.withValues(alpha: 0.9),
        colorScheme.primary,
        Icon(Icons.cloud_done_outlined, size: 15, color: colorScheme.primary),
        'Saved',
      ),
      TripSaveStatus.failed => (
        colorScheme.errorContainer,
        colorScheme.onErrorContainer,
        Icon(
          Icons.cloud_off_outlined,
          size: 15,
          color: colorScheme.onErrorContainer,
        ),
        onRetry != null ? 'Not saved · Retry' : 'Not saved',
      ),
      TripSaveStatus.idle => (
        Colors.transparent,
        Colors.transparent,
        const SizedBox.shrink(),
        '',
      ),
    };

    final badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          leading,
          const SizedBox(width: 6),
          Text(
            label,
            style: textTheme.labelMedium?.copyWith(
              color: foregroundColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );

    if (status == TripSaveStatus.failed && onRetry != null) {
      return InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onRetry,
        child: badge,
      );
    }

    return badge;
  }
}
