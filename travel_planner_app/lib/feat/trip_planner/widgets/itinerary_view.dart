import 'package:material_ui/material_ui.dart';
import 'package:travel_planner_app/feat/trip_planner/model/trip_plan.dart';
import 'package:travel_planner_app/feat/trip_planner/widgets/accommodation_section.dart';
import 'package:travel_planner_app/feat/trip_planner/widgets/itinerary_day_card.dart';
import 'package:travel_planner_app/feat/trip_planner/widgets/itinerary_overview_card.dart';
import 'package:travel_planner_app/feat/trip_planner/widgets/practical_tips_card.dart';

class ItineraryView extends StatelessWidget {
  const ItineraryView({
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

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ItineraryOverviewCard(
          tripPlan: tripPlan,
          saveStatus: saveStatus,
          onRetrySave: onRetrySave,
          onOpenDetail: onOpenDetail,
        ),
        if (tripPlan.days.isNotEmpty) ...[
          const SizedBox(height: 20),
          Row(
            children: [
              Icon(
                Icons.event_note_outlined,
                size: 20,
                color: colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'Daily Schedule',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < tripPlan.days.length; i++)
            Padding(
              key: ValueKey('day-${tripPlan.days[i].dayNumber}'),
              padding: EdgeInsets.only(
                bottom: i == tripPlan.days.length - 1 ? 0 : 12,
              ),
              child: ItineraryDayCard(day: tripPlan.days[i]),
            ),
        ],
        if (tripPlan.accommodations.isNotEmpty) ...[
          const SizedBox(height: 20),
          AccommodationSection(accommodations: tripPlan.accommodations),
        ],
        if (tripPlan.practicalTips.isNotEmpty) ...[
          const SizedBox(height: 20),
          PracticalTipsCard(tips: tripPlan.practicalTips),
        ],
      ],
    );
  }
}
