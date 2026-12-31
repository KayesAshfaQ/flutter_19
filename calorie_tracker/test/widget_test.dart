import 'package:flutter_test/flutter_test.dart';

import 'package:calorie_tracker/app.dart';
import 'package:calorie_tracker/core/di/app_dependencies.dart';
import 'package:calorie_tracker/core/errors/result.dart';
import 'package:calorie_tracker/features/home/models/home_item.dart';

import 'features/home/providers/home_provider_test.dart';

void main() {
  testWidgets('App boots to HomeScreen via GoRouter and Provider DI', (
    tester,
  ) async {
    final repo = FakeHomeRepository(
      result: const Success([
        HomeItem(id: '1', title: 'Smoke Test Item'),
      ]),
    );

    await tester.pumpWidget(
      App(providers: buildAppProviders(homeRepository: repo)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Smoke Test Item'), findsOneWidget);
  });
}
