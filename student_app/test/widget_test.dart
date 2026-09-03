import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:student_app/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const storageChannel =
      MethodChannel('plugins.it_nomads.com/flutter_secure_storage');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(storageChannel, (call) async => null);
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(storageChannel, null);
  });

  testWidgets('app shows login screen when no saved session exists',
      (WidgetTester tester) async {
    await tester.pumpWidget(const StudentApp());
    await tester.pumpAndSettle();

    expect(find.text('Finot Student'), findsOneWidget);
    expect(find.text('Sign in to your account'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
  });

  testWidgets('login form blocks empty submission',
      (WidgetTester tester) async {
    await tester.pumpWidget(const StudentApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Enter your Email'), findsOneWidget);
    expect(find.text('Enter your Password'), findsOneWidget);
  });
}
