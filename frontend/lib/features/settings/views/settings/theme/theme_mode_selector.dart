import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:flutter/material.dart';

class ThemeModeSelector extends StatelessWidget {
  const ThemeModeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final adaptiveTheme = AdaptiveTheme.of(context);

    return ValueListenableBuilder<AdaptiveThemeMode>(
      valueListenable: adaptiveTheme.modeChangeNotifier,
      builder: (context, selectedMode, child) {
        return SegmentedButton<AdaptiveThemeMode>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(
              value: AdaptiveThemeMode.system,
              icon: Icon(Icons.brightness_auto),
              label: Text('System'),
            ),
            ButtonSegment(
              value: AdaptiveThemeMode.light,
              icon: Icon(Icons.light_mode),
              label: Text('Light'),
            ),
            ButtonSegment(
              value: AdaptiveThemeMode.dark,
              icon: Icon(Icons.dark_mode),
              label: Text('Dark'),
            ),
          ],
          selected: {selectedMode},
          onSelectionChanged: (selection) {
            adaptiveTheme.setThemeMode(selection.first);
          },
        );
      },
    );
  }
}
