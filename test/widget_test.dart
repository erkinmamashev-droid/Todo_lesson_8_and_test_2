import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:find_pair07flu/main.dart';

void main() {
  testWidgets('settings shows saved level progress', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'game_level': 4});

    await tester.pumpWidget(const MyApp());
    await tester.pump(const Duration(milliseconds: 10500));
    await tester.pump();

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Настройки'), findsOneWidget);
    expect(find.text('Уровень 4'), findsOneWidget);
    expect(find.text('3 из 13 пройдено'), findsOneWidget);
  });
}
