import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:frontend/features/authentication/services/auth_service.dart';
import 'package:frontend/features/profile/views/profile_dialogs.dart';
import 'package:frontend/main.dart';

const double _avatarRadius = 56;
const double _avatarIconSize = 44;
const double _contentSpacing = 12;
const EdgeInsets _pagePadding = EdgeInsets.all(24);

class ProfileView extends StatelessWidget {
  ProfileView({super.key});

  final AuthService _authService = getIt<AuthService>();
  final ProfileDialogs _profileDialogs = const ProfileDialogs();

  void _showDialog(BuildContext context, ProfileDialogType dialogType) {
    _profileDialogs.show(
      context: context,
      dialogType: dialogType,
      authService: _authService,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final user = _authService.user;

    return ListView(
      padding: _pagePadding,
      children: [
        Center(
          child: CircleAvatar(
            radius: _avatarRadius,
            backgroundColor: colorScheme.primaryContainer,
            child: FaIcon(
              FontAwesomeIcons.shieldCat,
              size: _avatarIconSize,
              color: colorScheme.onPrimaryContainer,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          user.name,
          textAlign: TextAlign.center,
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          user.email,
          textAlign: TextAlign.center,
          style: textTheme.bodyLarge?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 32),
        FilledButton.tonalIcon(
          onPressed: () => _showDialog(context, ProfileDialogType.email),
          icon: const Icon(Icons.email_outlined),
          label: const Text('Change Email'),
        ),
        const SizedBox(height: _contentSpacing),
        FilledButton.tonalIcon(
          onPressed: () => _showDialog(context, ProfileDialogType.password),
          icon: const Icon(Icons.lock_outline),
          label: const Text('Change Password'),
        ),
      ],
    );
  }
}
