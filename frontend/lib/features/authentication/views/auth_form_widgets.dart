import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:frontend/features/home/views/main_home_view.dart';
import 'package:frontend/shared/common/messages.dart';

const double _screenPadding = 30;
const double _logoSize = 48;
const double _titleFontSize = 26;
const double _subtitleFontSize = 18;
const double _buttonHeight = 50;
const double _buttonRadius = 10;
const double _buttonFontSize = 16;
const double _linkFontSize = 14;
const double _fieldSpacing = 16;
const double _sectionSpacing = 26;

class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.subtitle,
    required this.children,
  });

  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final foreground = Theme.of(context).appBarTheme.foregroundColor;

    return Scaffold(
      backgroundColor: Theme.of(context).primaryColorDark,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(_screenPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FaIcon(FontAwesomeIcons.paw, color: foreground, size: _logoSize),
              const SizedBox(height: 20),
              Text(
                'PawsHurtToRead',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.bold,
                  fontSize: _titleFontSize,
                  color: foreground,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: _subtitleFontSize,
                  color: Theme.of(context).primaryColorLight,
                ),
              ),
              const SizedBox(height: _sectionSpacing),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

class AuthTextField extends StatelessWidget {
  const AuthTextField({
    super.key,
    required this.label,
    required this.controller,
    this.errorText,
    this.obscureText = false,
  });

  final String label;
  final TextEditingController controller;
  final String? errorText;
  final bool obscureText;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: _fieldSpacing),
      child: TextField(
        style: TextStyle(color: Theme.of(context).appBarTheme.foregroundColor),
        controller: controller,
        obscureText: obscureText,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          errorText: errorText,
        ),
      ),
    );
  }
}

class AuthSubmitButton extends StatelessWidget {
  const AuthSubmitButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: _sectionSpacing),
      child: SizedBox(
        width: double.infinity,
        height: _buttonHeight,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.purple,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(_buttonRadius),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: Theme.of(context).canvasColor,
              fontSize: _buttonFontSize,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

class AuthLink extends StatelessWidget {
  const AuthLink({
    super.key,
    required this.text,
    required this.onTap,
    this.color,
  });

  final String text;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: _linkFontSize,
            color: color ?? Theme.of(context).appBarTheme.foregroundColor,
          ),
        ),
      ),
    );
  }
}

void openHomeView(BuildContext context, {required String welcomeMessage}) {
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (context) => const MainHomeView()),
  );

  showMessage(context, welcomeMessage);
}
