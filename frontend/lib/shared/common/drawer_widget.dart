import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

const double _headerPadding = 40;
const double _logoSize = 50;
const double _logoShadowBlur = 15;

class DrawerWidget extends StatelessWidget {
  final ValueChanged<String> onItemTap;

  const DrawerWidget({super.key, required this.onItemTap});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Theme.of(context).canvasColor,
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          DrawerHeader(
            padding: const EdgeInsets.all(_headerPadding),
            decoration: const BoxDecoration(color: Colors.deepPurpleAccent),
            child: FaIcon(
              FontAwesomeIcons.paw,
              size: _logoSize,
              shadows: <Shadow>[
                Shadow(
                  color: Theme.of(context).cardColor,
                  blurRadius: _logoShadowBlur,
                ),
              ],
            ),
          ),
          _DrawerItem(
            icon: Icons.account_circle,
            label: 'Profile',
            onItemTap: onItemTap,
          ),
          _DrawerItem(
            icon: Icons.analytics,
            label: 'Analytics',
            onItemTap: onItemTap,
          ),
          _DrawerItem(
            icon: Icons.settings,
            label: 'Settings',
            onItemTap: onItemTap,
          ),
          _DrawerItem(
            icon: Icons.logout,
            label: 'Logout',
            onItemTap: onItemTap,
            closesDrawer: false,
          ),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onItemTap,
    this.closesDrawer = true,
  });

  final IconData icon;
  final String label;
  final ValueChanged<String> onItemTap;
  final bool closesDrawer;

  @override
  Widget build(BuildContext context) {
    final appBarTheme = Theme.of(context).appBarTheme;

    return ListTile(
      leading: Icon(icon, color: appBarTheme.backgroundColor),
      title: Text(label, style: TextStyle(color: appBarTheme.backgroundColor)),
      onTap: () {
        onItemTap(label);
        if (closesDrawer) {
          Navigator.pop(context);
        }
      },
    );
  }
}
