import 'package:flutter/material.dart';

import 'package:frontend/features/authentication/viewmodels/registration_view_model.dart';
import 'package:frontend/features/authentication/views/auth_form_widgets.dart';
import 'package:frontend/main.dart';
import 'package:frontend/shared/common/messages.dart';
import 'package:frontend/shared/utils/error_messages.dart';

class RegistrationView extends StatefulWidget {
  const RegistrationView({super.key});

  @override
  RegistrationViewState createState() => RegistrationViewState();
}

class RegistrationViewState extends State<RegistrationView> {
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordConfirmationController = TextEditingController();
  final vm = getIt<RegistrationViewModel>();

  String? emailError;
  String? usernameError;
  String? passwordError;
  String? passwordConfirmationError;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _passwordConfirmationController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    setState(() {
      emailError = null;
      usernameError = null;
      passwordError = null;
      passwordConfirmationError = null;
    });

    try {
      final user = await vm.store(
        _usernameController.text,
        _emailController.text,
        _passwordController.text,
        _passwordConfirmationController.text,
      );

      if (!mounted) {
        return;
      }

      openHomeView(
        context,
        welcomeMessage: 'Registration successful! Welcome, ${user.name}',
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      final decoded = ErrorMessages.decode(error);
      if (decoded == null) {
        showMessage(context, 'Registration failed... Please try again later');
        return;
      }

      setState(() {
        emailError = ErrorMessages.firstFieldError(decoded, 'email');
        usernameError = ErrorMessages.firstFieldError(decoded, 'name');
        passwordError = ErrorMessages.firstFieldError(decoded, 'password');
        passwordConfirmationError = ErrorMessages.firstFieldError(
          decoded,
          'password_confirmation',
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      subtitle: 'Create an account to continue',
      children: [
        AuthTextField(
          label: 'Username',
          controller: _usernameController,
          errorText: usernameError,
        ),
        AuthTextField(
          label: 'Email',
          controller: _emailController,
          errorText: emailError,
        ),
        AuthTextField(
          label: 'Password',
          controller: _passwordController,
          errorText: passwordError,
          obscureText: true,
        ),
        AuthTextField(
          label: 'Confirm Password',
          controller: _passwordConfirmationController,
          errorText: passwordConfirmationError,
          obscureText: true,
        ),
        AuthSubmitButton(label: 'Registration', onPressed: _register),
        AuthLink(
          text: 'Already have an account? Sign In',
          onTap: () => Navigator.pop(context),
        ),
      ],
    );
  }
}
