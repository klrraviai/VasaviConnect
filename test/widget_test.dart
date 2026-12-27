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

    expect(find.text('Please enter a valid email'), findsOneWidget);
    expect(
      find.text('Use 8+ characters with uppercase, lowercase and a number'),
      findsOneWidget,
    );
  });

  testWidgets('Member directory accepts a new demonstration member', (
    tester,
  ) async {
    await tester.pumpWidget(const VasaviConnectApp());
    await tester.tap(find.text('Enter demo app'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Members').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add demo member'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full name'),
      'Test Member',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Mobile number'),
      '9876543210',
    );
    await tester.tap(find.text('Add member').last);
    await tester.pumpAndSettle();

    expect(find.text('Test Member'), findsOneWidget);
    expect(find.textContaining('Pending'), findsWidgets);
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

  test('Email, mobile and password validation helpers', () {
    expect(isValidEmail('member@example.com'), isTrue);
    expect(isValidEmail('invalid-email'), isFalse);
    expect(isValidIndianMobile('9876543210'), isTrue);
    expect(isValidIndianMobile('12345'), isFalse);
    expect(isValidIndianMobile('98765432101'), isFalse);
    expect(isStrongPassword('Secure123'), isTrue);
    expect(isStrongPassword('weak'), isFalse);
    expect(RegExp(r'^\d{6}$').hasMatch('123456'), isTrue);
    expect(RegExp(r'^\d{6}$').hasMatch('12345'), isFalse);
  });
}
