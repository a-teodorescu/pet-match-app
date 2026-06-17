import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pet_match/app/pet_match_app.dart';

void main() {
  testWidgets('PetMatch starts on login screen', (WidgetTester tester) async {
    await tester.pumpWidget(const PetMatchApp(supabaseReady: false));
    await tester.pumpAndSettle();

    expect(find.text('PetMatch'), findsOneWidget);
    expect(find.text('Continuă demo'), findsOneWidget);
  });

  testWidgets('User can open demo discover screen', (WidgetTester tester) async {
    await tester.pumpWidget(const PetMatchApp(supabaseReady: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continuă demo'));
    await tester.pumpAndSettle();

    expect(find.text('Discover'), findsWidgets);
    expect(find.byIcon(Icons.pets), findsWidgets);
  });
}
