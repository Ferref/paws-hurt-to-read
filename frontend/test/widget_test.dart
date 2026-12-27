import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:frontend/main.dart';
import 'package:frontend/features/authentication/views/login_view.dart';
import 'package:frontend/features/settings/views/settings/theme/theme_view.dart';
import 'package:frontend/shared/theme/accent_color.dart';
import 'package:frontend/shared/theme/app_theme.dart';
import 'package:frontend/shared/theme/theme_preferences.dart';

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await dotenv.load(fileName: '.env');
    setup();
  });

  testWidgets('shows the login screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginView()));
    await tester.pumpAndSettle();

    expect(find.text('PawsHurtToRead'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('saves the accent color picked in the appearance settings', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();

    await tester.pumpWidget(
      AdaptiveTheme(
        light: AppTheme.build(AccentColor.purple, Brightness.light),
        dark: AppTheme.build(AccentColor.purple, Brightness.dark),
        initial: AdaptiveThemeMode.light,
        builder: (theme, darkTheme) => MaterialApp(
          theme: theme,
          darkTheme: darkTheme,
          home: const ThemeView(),
        ),
      ),
    );

    await tester.tap(find.byTooltip(AccentColor.teal.label));
    await tester.pumpAndSettle();

    expect(getIt<ThemePreferences>().accentColor, AccentColor.teal);
  });
}
