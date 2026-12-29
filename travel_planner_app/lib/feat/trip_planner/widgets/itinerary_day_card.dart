import 'package:material_ui/material_ui.dart';
import 'package:travel_planner_app/feat/trip_planner/model/trip_plan.dart';

class ItineraryDayCard extends StatelessWidget {
  const ItineraryDayCard({
    super.key,
    required this.day,
    this.initiallyExpanded = true,
  });

  final ItineraryDay day;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card.outlined(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        initiallyExpanded: initiallyExpanded,
        shape: const Border(),
        collapsedShape: const Border(),
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        leading: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            'Day ${day.dayNumber}',
            style: textTheme.labelLarge?.copyWith(
              color: colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        title: Text(
          day.title,
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: day.date.isNotEmpty
            ? Text(
                day.date,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              )
            : null,
        children: [
          if (day.activities.isNotEmpty) ...[
            const Divider(height: 1),
            const SizedBox(height: 14),
            for (var i = 0; i < day.activities.length; i++)
              _ActivityTimelineRow(
                key: ValueKey('day-${day.dayNumber}-activity-$i'),
                activity: day.activities[i],
                isLast: i == day.activities.length - 1,
              ),
          ],
          if (day.meals.isNotEmpty) ...[
            if (day.activities.isNotEmpty) ...[
              const SizedBox(height: 6),
              const Divider(height: 1),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                Icon(
                  Icons.restaurant_menu_outlined,
                  size: 16,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  'Meals',
                  style: textTheme.labelLarge?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (var i = 0; i < day.meals.length; i++)
              Padding(
                key: ValueKey('day-${day.dayNumber}-meal-$i'),
                padding: EdgeInsets.only(
                  bottom: i == day.meals.length - 1 ? 0 : 10,
                ),
                child: _MealSuggestionRow(meal: day.meals[i]),
              ),
          ],
        ],
      ),
    );
  }
}

class _ActivityTimelineRow extends StatelessWidget {
  const _ActivityTimelineRow({
    super.key,
    required this.activity,
    required this.isLast,
  });

  final ItineraryActivity activity;
  final bool isLast;

  IconData _categoryIcon(String? category) {
    return switch (category?.toLowerCase()) {
      'sightseeing' => Icons.camera_alt_outlined,
      'food' => Icons.restaurant_outlined,
      'culture' => Icons.museum_outlined,
      'nature' => Icons.park_outlined,
      'shopping' => Icons.shopping_bag_outlined,
      'transport' => Icons.directions_transit_outlined,
      'relaxation' => Icons.spa_outlined,
      'nightlife' => Icons.nightlife_outlined,
      _ => Icons.explore_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: colorScheme.secondaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _categoryIcon(activity.category),
                  size: 16,
                  color: colorScheme.onSecondaryContainer,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: colorScheme.outlineVariant,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 4 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (activity.time.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer.withValues(
                          alpha: 0.65,
                        ),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        activity.time,
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    activity.title,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (activity.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      activity.description,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                  if (activity.location != null ||
                      activity.estimatedCost != null) ...[
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        if (activity.location != null)
                          _MetaChip(
                            icon: Icons.location_on_outlined,
                            label: activity.location!,
                          ),
                        if (activity.estimatedCost != null)
                          _MetaChip(
                            icon: Icons.payments_outlined,
                            label: activity.estimatedCost!,
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MealSuggestionRow extends StatelessWidget {
  const _MealSuggestionRow({required this.meal});

  final MealSuggestion meal;

  IconData _mealIcon(String mealType) {
    return switch (mealType.toLowerCase()) {
      'breakfast' => Icons.free_breakfast_outlined,
      'lunch' => Icons.lunch_dining_outlined,
      'dinner' => Icons.dinner_dining_outlined,
      'snack' => Icons.bakery_dining_outlined,
      _ => Icons.restaurant_outlined,
    };
  }

  String _mealLabel(String mealType) {
    if (mealType.isEmpty) return 'Meal';
    return mealType[0].toUpperCase() + mealType.substring(1).toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            _mealIcon(meal.mealType),
            size: 20,
            color: colorScheme.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      _mealLabel(meal.mealType),
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (meal.estimatedCost != null)
                      Text(
                        meal.estimatedCost!,
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  meal.name,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (meal.description.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    meal.description,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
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

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: colorScheme.onSurfaceVariant),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
