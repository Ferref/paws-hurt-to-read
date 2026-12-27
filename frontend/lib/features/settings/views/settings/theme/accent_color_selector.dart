import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:flutter/material.dart';

import 'package:frontend/main.dart';
import 'package:frontend/shared/theme/accent_color.dart';
import 'package:frontend/shared/theme/app_theme.dart';
import 'package:frontend/shared/theme/theme_preferences.dart';

const double _swatchSize = 48;
const double _swatchSpacing = 16;
const double _selectedBorderWidth = 3;

class AccentColorSelector extends StatefulWidget {
  const AccentColorSelector({super.key});

  @override
  State<AccentColorSelector> createState() => _AccentColorSelectorState();
}

class _AccentColorSelectorState extends State<AccentColorSelector> {
  final ThemePreferences _themePreferences = getIt<ThemePreferences>();

  Future<void> _selectAccent(AccentColor accentColor) async {
    AdaptiveTheme.of(context).setTheme(
      light: AppTheme.build(accentColor, Brightness.light),
      dark: AppTheme.build(accentColor, Brightness.dark),
    );

    await _themePreferences.saveAccentColor(accentColor);

    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: _swatchSpacing,
      runSpacing: _swatchSpacing,
      children: [
        for (final accentColor in AccentColor.values)
          _AccentSwatch(
            accentColor: accentColor,
            isSelected: accentColor == _themePreferences.accentColor,
            onTap: () => _selectAccent(accentColor),
          ),
      ],
    );
  }
}

class _AccentSwatch extends StatelessWidget {
  const _AccentSwatch({
    required this.accentColor,
    required this.isSelected,
    required this.onTap,
  });

  final AccentColor accentColor;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Tooltip(
      message: accentColor.label,
      child: InkResponse(
        onTap: onTap,
        child: Container(
          width: _swatchSize,
          height: _swatchSize,
          decoration: BoxDecoration(
            color: accentColor.seedColor,
            shape: BoxShape.circle,
            border: isSelected
                ? Border.all(
                    color: colorScheme.onSurface,
                    width: _selectedBorderWidth,
                  )
                : null,
          ),
          child: isSelected
              ? const Icon(Icons.check, color: Colors.white)
              : null,
        ),
      ),
    );
  }
}
