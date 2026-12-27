import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:frontend/features/authentication/services/auth_service.dart';
import 'package:frontend/features/profile/views/profile_dialogs.dart';
import 'package:frontend/main.dart';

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
    return Container(
      color: Theme.of(context).canvasColor,
      child: Column(
        children: [
          Expanded(
            child: Container(
              color: Colors.deepPurpleAccent,
              child: Center(
                child: FaIcon(
                  FontAwesomeIcons.shieldCat,
                  color: Theme.of(context).canvasColor,
                  size: 100,
                  shadows: [
                    Shadow(
                      color: Theme.of(context).highlightColor,
                      blurRadius: 15,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              color: Theme.of(context).canvasColor,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _authService.user.name,
                    style: GoogleFonts.poppins(
                      fontSize: 26,
                      color: Theme.of(context).appBarTheme.foregroundColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _authService.user.email,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      color: Theme.of(context).appBarTheme.foregroundColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () =>
                      _showDialog(context, ProfileDialogType.email),
                  child: Text(
                    'Change Email',
                    style: GoogleFonts.poppins(fontSize: 20),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () =>
                      _showDialog(context, ProfileDialogType.password),
                  child: Text(
                    'Change Password',
                    style: GoogleFonts.poppins(fontSize: 20),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
