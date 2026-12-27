import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:frontend/features/authentication/services/auth_service.dart';
import 'package:frontend/main.dart';

const double _logoSize = 28;
const double _avatarRadius = 28;
const double _headerSpacing = 12;
const EdgeInsets _headerPadding = EdgeInsets.fromLTRB(20, 56, 20, 20);

class DrawerWidget extends StatelessWidget {
  final ValueChanged<String> onItemTap;

  const DrawerWidget({super.key, required this.onItemTap});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const _DrawerHeader(),
          _DrawerItem(
            icon: Icons.account_circle_outlined,
            label: 'Profile',
            onItemTap: onItemTap,
          ),
          _DrawerItem(
            icon: Icons.analytics_outlined,
            label: 'Analytics',
            onItemTap: onItemTap,
          ),
          _DrawerItem(
            icon: Icons.settings_outlined,
            label: 'Settings',
            onItemTap: onItemTap,
          ),
          const Divider(),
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

class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final user = getIt<AuthService>().user;

    return Container(
      padding: _headerPadding,
      color: colorScheme.primaryContainer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: _avatarRadius,
            backgroundColor: colorScheme.primary,
            child: FaIcon(
              FontAwesomeIcons.paw,
              size: _logoSize,
              color: colorScheme.onPrimary,
            ),
          ),
          const SizedBox(height: _headerSpacing),
          Text(
            user.name,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            user.email,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colorScheme.onPrimaryContainer,
            ),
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
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      onTap: () {
        onItemTap(label);
        if (closesDrawer) {
          Navigator.pop(context);
        }
      },
    );
  }
}
