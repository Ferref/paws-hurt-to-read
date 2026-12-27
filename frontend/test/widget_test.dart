import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:frontend/main.dart';
import 'package:frontend/features/authentication/views/login_view.dart';

void main() {
  testWidgets('shows the login screen', (WidgetTester tester) async {
    await dotenv.load(fileName: '.env');
    setup();

    await tester.pumpWidget(const MaterialApp(home: LoginView()));
    await tester.pumpAndSettle();

    expect(find.text('PawsHurtToRead'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}
