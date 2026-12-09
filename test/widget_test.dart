import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:jeevadaya_app/app.dart';
import 'package:jeevadaya_app/data/providers/store_provider.dart';

Widget _offlineApp() => ProviderScope(
      overrides: [remoteApiProvider.overrideWithValue(null)],
      child: const JeevadayaApp(),
    );

void main() {
  testWidgets('login offers the admin and coordinator roles', (tester) async {
    await tester.pumpWidget(_offlineApp());
    expect(find.text('Jeevadaya Marathon'), findsOneWidget);
    expect(find.text('Admin'), findsOneWidget);
    expect(find.text('Coordinator'), findsOneWidget);
  });

  testWidgets('admin pin opens the dashboard', (tester) async {
    await tester.pumpWidget(_offlineApp());
    await tester.enterText(find.byType(TextField), '1111');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Net books distributed'), findsOneWidget);
    expect(find.textContaining('Ravi Kumar'), findsOneWidget);
  });

  testWidgets('add person form validates and creates a devotee', (tester) async {
    await tester.pumpWidget(_offlineApp());
    await tester.enterText(find.byType(TextField), '1111');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Person'));
    await tester.pumpAndSettle();
    expect(find.text('Add person'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(find.text('Full name is required.'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full name *'),
      'Nitai Das',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, '10-digit phone *'),
      '9876501234',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.text('Add person'), findsNothing);
    await tester.tap(find.text('People'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Nitai');
    await tester.pumpAndSettle();
    expect(find.text('Nitai Das'), findsOneWidget);
  });
}
