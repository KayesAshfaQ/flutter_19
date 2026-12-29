import 'package:material_ui/material_ui.dart';
import 'package:travel_planner_app/feat/trip_planner/model/trip_plan.dart';
import 'package:travel_planner_app/feat/trip_planner/widgets/itinerary_view.dart';

class TripDetailScreen extends StatelessWidget {
  const TripDetailScreen({super.key, required this.tripPlan});

  final TripPlan tripPlan;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tripPlan.destination)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: ItineraryView(tripPlan: tripPlan),
            ),
          ),
        ),
      ),
    );
  }
}
