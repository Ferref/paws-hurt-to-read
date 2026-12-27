import 'package:flutter/material.dart';

import 'package:frontend/main.dart';

import 'package:frontend/features/authentication/views/registration_view.dart';
import 'package:frontend/features/authentication/viewmodels/auth_view_model.dart';
import 'package:frontend/features/authentication/services/auth_service.dart';
import 'package:frontend/features/authentication/views/auth_form_widgets.dart';
import 'package:frontend/features/authentication/views/password_reset_dialog.dart';
import 'package:frontend/shared/common/messages.dart';
import 'package:frontend/shared/utils/error_messages.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  LoginViewState createState() => LoginViewState();
}

class LoginViewState extends State<LoginView> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  String? errorMessage;

  final authVm = getIt<AuthViewModel>();
  final PasswordResetDialog _passwordResetDialog = const PasswordResetDialog();
  final AuthService _authService = getIt<AuthService>();

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() => errorMessage = null);

    try {
      final user = await authVm.store(
        _usernameController.text,
        _passwordController.text,
      );

      if (!mounted) {
        return;
      }

      openHomeView(
        context,
        welcomeMessage: 'Login successful! Welcome, ${user.name}',
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      final decoded = ErrorMessages.decode(error);
      if (decoded == null) {
        showMessage(context, 'Login failed... Please try again later');
        return;
      }

      setState(() {
        errorMessage =
            ErrorMessages.firstFieldError(decoded, 'message') ??
            'Invalid username or password';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      subtitle: 'Sign In to continue',
      children: [
        AuthTextField(label: 'Username', controller: _usernameController),
        AuthTextField(
          label: 'Password',
          controller: _passwordController,
          errorText: errorMessage,
          obscureText: true,
        ),
        AuthSubmitButton(label: 'Login', onPressed: _login),
        AuthLink(
          text: 'Forgot Password?',
          color: Theme.of(context).primaryColorLight,
          onTap: () => _passwordResetDialog.show(
            context: context,
            authService: _authService,
          ),
        ),
        AuthLink(
          text: "Don't have an account? Sign Up",
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const RegistrationView()),
          ),
        ),
      ],
    );
  }
}
