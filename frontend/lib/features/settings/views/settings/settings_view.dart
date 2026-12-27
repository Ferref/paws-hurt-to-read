import 'package:flutter/material.dart';

import 'package:frontend/features/settings/views/settings/theme/theme_view.dart';

const EdgeInsets _pagePadding = EdgeInsets.all(16);

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: _pagePadding,
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: const Text('Appearance'),
            subtitle: const Text('Theme mode and accent color'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ThemeView()),
            ),
          ),
        ),
      ],
    );
  }
}
