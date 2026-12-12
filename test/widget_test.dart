import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:jeevadaya_app/app.dart';
import 'package:jeevadaya_app/data/providers/store_provider.dart';

Widget _offlineApp() => ProviderScope(
      overrides: [remoteApiProvider.overrideWithValue(null)],
      child: const JeevadayaApp(),
    );

Future<void> _signInAdmin(WidgetTester tester) async {
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Email address'),
    'admin@iskconhubballi.com',
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, 'PIN / Password'),
    '1111',
  );
  await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('login screen shows email and PIN inputs', (tester) async {
    await tester.pumpWidget(_offlineApp());
    expect(find.text('Jeevadaya Marathon'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Email address'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'PIN / Password'), findsOneWidget);
  });

  testWidgets('admin email and pin opens the dashboard', (tester) async {
    await tester.pumpWidget(_offlineApp());
    await _signInAdmin(tester);
    expect(find.text('Net books distributed'), findsOneWidget);
    expect(find.textContaining('Ravi Kumar'), findsOneWidget);
  });

  testWidgets('add person form validates and creates a devotee', (tester) async {
    await tester.pumpWidget(_offlineApp());
    await _signInAdmin(tester);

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

  testWidgets('admin can grant email access and issuance defaults Issued by', (tester) async {
    await tester.pumpWidget(_offlineApp());
    await _signInAdmin(tester);

    await tester.tap(find.byTooltip('User access'));
    await tester.pumpAndSettle();
    expect(find.text('admin@iskconhubballi.com'), findsOneWidget);

    await tester.tap(find.text('Add user'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full name *'),
      'HG Chaitanya Das',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email address *'),
      'chaitanya@iskconhubballi.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Initial PIN / Password *'),
      '3333',
    );
    await tester.tap(find.text('Grant access'));
    await tester.pumpAndSettle();
    expect(find.text('chaitanya@iskconhubballi.com'), findsOneWidget);

    // Sign out and sign in as the newly created Coordinator
    await tester.tap(find.byIcon(Icons.logout_rounded));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email address'),
      'chaitanya@iskconhubballi.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'PIN / Password'),
      '3333',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    // Coordinator should not see Admin-only User access
    expect(find.byTooltip('User access'), findsNothing);

    // Go to Issue Books and verify Issued by defaults to HG Chaitanya Das
    await tester.tap(find.text('Issue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Review & Issue'));
    await tester.pumpAndSettle();

    expect(find.text('Review issuance voucher'), findsOneWidget);
    expect(
      find.widgetWithText(TextField, 'HG Chaitanya Das'),
      findsOneWidget,
    );
  });
}
