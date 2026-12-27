import 'package:flutter/material.dart';

import 'package:frontend/features/authentication/services/auth_service.dart';
import 'package:frontend/shared/common/messages.dart';

class PasswordResetDialog {
  const PasswordResetDialog();

  Future<void> show({
    required BuildContext context,
    required AuthService authService,
  }) {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    final confirmationController = TextEditingController();

    return showDialog<void>(
      context: context,
      builder: (dialogContext) {
        Future<void> resetPassword() async {
          try {
            await authService.resetPassword(
              name: nameController.text,
              email: emailController.text,
              password: passwordController.text,
              passwordConfirmation: confirmationController.text,
            );
            if (!dialogContext.mounted) {
              return;
            }
            Navigator.pop(dialogContext);

            if (!context.mounted) {
              return;
            }
            showMessage(context, 'Password reset successfully');
          } catch (error) {
            if (!dialogContext.mounted) {
              return;
            }
            showMessage(dialogContext, error.toString());
          }
        }

        return AlertDialog(
          title: const Text('Reset Password'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Username'),
              ),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'New Password'),
              ),
              TextField(
                controller: confirmationController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Confirm New Password',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: resetPassword,
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );
  }
}
