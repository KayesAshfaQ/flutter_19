import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:calorie_tracker/core/errors/result.dart';
import 'package:calorie_tracker/features/home/models/home_item.dart';
import 'package:calorie_tracker/features/home/screens/home_screen.dart';

import '../providers/home_provider_test.dart';

void main() {
  testWidgets('HomeScreen renders loaded items', (tester) async {
    final repo = FakeHomeRepository(
      result: const Success([
        HomeItem(id: '1', title: 'First Item', subtitle: 'Ready to build'),
      ]),
    );

    await tester.pumpWidget(
      MaterialApp(home: HomeScreen(repository: repo)),
    );
    await tester.pumpAndSettle();

    expect(find.text('First Item'), findsOneWidget);
    expect(find.text('Ready to build'), findsOneWidget);
  });
}
