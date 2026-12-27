import 'package:shared_preferences/shared_preferences.dart';

import 'package:frontend/shared/theme/accent_color.dart';

class ThemePreferences {
  static const String _accentColorKey = 'accent_color';
  static const AccentColor _defaultAccentColor = AccentColor.purple;

  AccentColor accentColor = _defaultAccentColor;

  Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    final savedAccentName = preferences.getString(_accentColorKey);

    accentColor = AccentColor.values.firstWhere(
      (accent) => accent.name == savedAccentName,
      orElse: () => _defaultAccentColor,
    );
  }

  Future<void> saveAccentColor(AccentColor selectedAccentColor) async {
    final preferences = await SharedPreferences.getInstance();

    accentColor = selectedAccentColor;
    await preferences.setString(_accentColorKey, selectedAccentColor.name);
  }
}
