import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:travel_planner_app/core/services/auth_service.dart';
import 'package:travel_planner_app/main.dart';

import 'feat/auth/provider/auth_provider_test.dart';

void main() {
  late FakeAuthService fakeAuthService;

  setUp(() {
    fakeAuthService = FakeAuthService();
  });

  tearDown(() async {
    await fakeAuthService.dispose();
  });

  testWidgets('unauthenticated launch redirects to AuthScreen', (tester) async {
    await tester.pumpWidget(TravelPlannerApp(authService: fakeAuthService));
    await tester.pumpAndSettle();

    expect(find.text('Travel Planner'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Continue as Guest'), findsOneWidget);
  });

  testWidgets('guest sign-in navigates to HomeScreen and sign-out returns', (
    tester,
  ) async {
    await tester.pumpWidget(TravelPlannerApp(authService: fakeAuthService));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();

    expect(find.text('Guest Traveler'), findsOneWidget);
    expect(find.text('Guest Session'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.logout));
    await tester.pumpAndSettle();

    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Continue as Guest'), findsOneWidget);
  });

  testWidgets('failed sign-in shows error SnackBar and stays on AuthScreen', (
    tester,
  ) async {
    fakeAuthService.anonymousSignInError = const AuthFailureException(
      'Unable to sign in right now.',
    );

    await tester.pumpWidget(TravelPlannerApp(authService: fakeAuthService));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();

    expect(find.text('Unable to sign in right now.'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
  });

  testWidgets('cancelled Google sign-in shows no SnackBar', (tester) async {
    fakeAuthService.googleSignInError = const AuthCancelledException();

    await tester.pumpWidget(TravelPlannerApp(authService: fakeAuthService));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();

    expect(find.byType(SnackBar), findsNothing);
    expect(find.text('Continue with Google'), findsOneWidget);
  });

  testWidgets('tapping HomeScreen FAB navigates to TripPlannerScreen', (
    tester,
  ) async {
    await tester.pumpWidget(TravelPlannerApp(authService: fakeAuthService));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.travel_explore));
    await tester.pumpAndSettle();

    expect(find.text('Trip Planner'), findsOneWidget);
    expect(find.text('Where do you want to go?'), findsOneWidget);
    expect(find.text('When are you travelling?'), findsOneWidget);
    expect(find.text('Select travel dates'), findsOneWidget);
    expect(find.text('What is your budget?'), findsOneWidget);
    expect(find.text('Low'), findsOneWidget);
    expect(find.text('Moderate'), findsOneWidget);
    expect(find.text('High'), findsOneWidget);
    expect(find.text('Generate Itinerary with AI'), findsOneWidget);
  });
}
