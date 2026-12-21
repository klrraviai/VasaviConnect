import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vasavi_connect/main.dart';

void main() {
  testWidgets('Phase 1 welcome and dashboard render', (tester) async {
    await tester.pumpWidget(const VasaviConnectApp());

    expect(find.text('Vasavi Connect'), findsOneWidget);
    await tester.tap(find.text('Enter demo app'));
    await tester.pumpAndSettle();

    expect(find.textContaining('DEMO MODE'), findsOneWidget);
    expect(find.text('Community highlights'), findsOneWidget);
    expect(find.text('Address'), findsOneWidget);
    expect(find.textContaining('DEMO ADDRESS'), findsOneWidget);
  });

  testWidgets('Login UI validates required fields', (tester) async {
    await tester.pumpWidget(const VasaviConnectApp());
    await tester.tap(find.text('Enter demo app'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.login));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pump();

    expect(find.text('Please enter your email or phone'), findsOneWidget);
    expect(find.text('Use at least 6 characters'), findsOneWidget);
  });

  testWidgets('Dashboard adapts to mobile width', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(const VasaviConnectApp());
    await tester.tap(find.text('Enter demo app'));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    addTearDown(tester.view.resetPhysicalSize);
  });
}
