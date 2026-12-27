import 'package:flutter/material.dart';

import 'package:frontend/features/settings/views/settings/theme/accent_color_selector.dart';
import 'package:frontend/features/settings/views/settings/theme/theme_mode_selector.dart';

const EdgeInsets _pagePadding = EdgeInsets.all(24);
const double _sectionSpacing = 32;
const double _headingSpacing = 16;

class ThemeView extends StatelessWidget {
  const ThemeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Appearance')),
      body: ListView(
        padding: _pagePadding,
        children: const [
          _SectionHeading('Theme mode'),
          SizedBox(height: _headingSpacing),
          ThemeModeSelector(),
          SizedBox(height: _sectionSpacing),
          _SectionHeading('Accent color'),
          SizedBox(height: _headingSpacing),
          AccentColorSelector(),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: Theme.of(context).textTheme.titleMedium);
  }
}
