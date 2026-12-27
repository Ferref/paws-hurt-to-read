import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:frontend/features/authentication/services/auth_service.dart';

enum ProfileDialogType { email, password }

class ProfileDialogs {
  const ProfileDialogs();

  Future<void> show({
    required BuildContext context,
    required ProfileDialogType dialogType,
    required AuthService authService,
  }) {
    switch (dialogType) {
      case ProfileDialogType.email:
        return _showChangeEmailDialog(context, authService);
      case ProfileDialogType.password:
        return _showChangePasswordDialog(context, authService);
    }
  }

  Future<void> _showChangeEmailDialog(
    BuildContext context,
    AuthService authService,
  ) {
    final oldEmailController = TextEditingController();
    final newEmailController = TextEditingController();
    String? oldEmailError;
    String? newEmailError;

    return showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> submit() async {
              setDialogState(() {
                oldEmailError = null;
                newEmailError = null;
              });

              try {
                await authService.changeEmail(
                  oldEmail: oldEmailController.text,
                  newEmail: newEmailController.text,
                );
                if (!context.mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Email updated successfully')),
                );
              } catch (error) {
                final decoded = _decodeError(error);
                setDialogState(() {
                  oldEmailError =
                      _firstError(decoded, 'old_email') ??
                      _firstError(decoded, 'email');
                  newEmailError =
                      _firstError(decoded, 'new_email') ??
                      _firstError(decoded, 'email');
                });
              }
            }

            return AlertDialog(
              title: const Text('Change Email'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: oldEmailController,
                    decoration: InputDecoration(
                      labelText: 'Old Email',
                      errorText: oldEmailError,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: newEmailController,
                    decoration: InputDecoration(
                      labelText: 'New Email',
                      errorText: newEmailError,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(onPressed: submit, child: const Text('Update')),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showChangePasswordDialog(
    BuildContext context,
    AuthService authService,
  ) {
    final oldPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmationController = TextEditingController();
    String? oldPasswordError;
    String? newPasswordError;
    String? confirmationError;

    return showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> submit() async {
              setDialogState(() {
                oldPasswordError = null;
                newPasswordError = null;
                confirmationError = null;
              });

              try {
                await authService.changePassword(
                  oldPassword: oldPasswordController.text,
                  newPassword: newPasswordController.text,
                  newPasswordConfirmation: confirmationController.text,
                );
                if (!context.mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Password changed successfully'),
                  ),
                );
              } catch (error) {
                final decoded = _decodeError(error);
                setDialogState(() {
                  oldPasswordError = _firstError(decoded, 'old_password');
                  newPasswordError = _firstError(decoded, 'new_password');
                  confirmationError = _firstError(
                    decoded,
                    'new_password_confirmation',
                  );
                });
              }
            }

            return AlertDialog(
              title: Text(
                'Change Password',
                style: GoogleFonts.poppins(fontSize: 24),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: oldPasswordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'Old Password',
                      errorText: oldPasswordError,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: newPasswordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'New Password',
                      errorText: newPasswordError,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: confirmationController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'New Password Confirmation',
                      errorText: confirmationError,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(onPressed: submit, child: const Text('Update')),
              ],
            );
          },
        );
      },
    );
  }

  Map<String, dynamic> _decodeError(Object error) {
    try {
      return jsonDecode(error.toString().replaceFirst('Exception: ', ''))
          as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  String? _firstError(Map<String, dynamic> decoded, String field) {
    final errors = decoded['errors'];
    if (errors is! Map) return null;
    final fieldErrors = errors[field];
    if (fieldErrors is! List || fieldErrors.isEmpty) return null;
    return fieldErrors.first.toString();
  }
}
