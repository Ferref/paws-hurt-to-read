import 'package:flutter/material.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:frontend/shared/theme/app_theme.dart';
import 'package:frontend/shared/theme/theme_preferences.dart';
import 'package:frontend/shared/utils/user_book_handler.dart';
import 'package:get_it/get_it.dart';
import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_inappwebview_android/flutter_inappwebview_android.dart';

import 'package:frontend/features/catalog/services/book_service.dart';
import 'package:frontend/features/authentication/services/registration_service.dart';
import 'package:frontend/features/authentication/services/auth_service.dart';

import 'package:frontend/features/catalog/viewmodels/book_details_view_model.dart';
import 'package:frontend/features/catalog/viewmodels/explore_view_model.dart';
import 'package:frontend/features/authentication/viewmodels/auth_view_model.dart';
import 'package:frontend/features/authentication/viewmodels/registration_view_model.dart';
import 'package:frontend/features/library/viewmodels/my_books_view_model.dart';

import 'package:frontend/features/authentication/views/login_view.dart';

final GetIt getIt = GetIt.instance;

void setup() {
  getIt.registerSingleton<FlutterSecureStorage>(FlutterSecureStorage());
  getIt.registerSingleton<UserBookHandler>(UserBookHandler());
  getIt.registerSingleton<ThemePreferences>(ThemePreferences());

  getIt.registerSingleton<AuthService>(AuthService());
  getIt.registerSingleton<RegistrationService>(RegistrationService());
  getIt.registerSingleton<BookService>(BookService());
  getIt.registerSingleton<AuthViewModel>(AuthViewModel(getIt<AuthService>()));
  getIt.registerSingleton<RegistrationViewModel>(
    RegistrationViewModel(getIt<RegistrationService>()),
  );
  getIt.registerSingleton<MyBooksViewModel>(MyBooksViewModel());

  getIt.registerFactory<BookDetailsViewModel>(
    () => BookDetailsViewModel(getIt<BookService>(), getIt<AuthService>()),
  );

  getIt.registerFactory<ExploreViewModel>(
    () => ExploreViewModel(getIt<BookService>()),
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();
  setup();
  await getIt<ThemePreferences>().load();
  InAppWebViewPlatform.instance = AndroidInAppWebViewPlatform();
  final savedThemeMode = await AdaptiveTheme.getThemeMode();
  runApp(MyApp(savedThemeMode: savedThemeMode));
}

class MyApp extends StatelessWidget {
  final AdaptiveThemeMode? savedThemeMode;

  const MyApp({super.key, this.savedThemeMode});

  @override
  Widget build(BuildContext context) {
    final accentColor = getIt<ThemePreferences>().accentColor;

    return AdaptiveTheme(
      light: AppTheme.build(accentColor, Brightness.light),
      dark: AppTheme.build(accentColor, Brightness.dark),
      initial: savedThemeMode ?? AdaptiveThemeMode.system,
      builder: (theme, darkTheme) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'PawsHurtToRead',
        theme: theme,
        darkTheme: darkTheme,
        home: const LoginView(),
      ),
      debugShowFloatingThemeButton: false,
    );
  }
}
