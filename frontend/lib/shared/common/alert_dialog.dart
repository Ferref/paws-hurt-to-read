import 'package:flutter/material.dart';
import 'package:frontend/features/home/views/main_home_view.dart';
import 'package:frontend/shared/common/dialog_layout.dart';
import 'package:google_fonts/google_fonts.dart';

class AlertWidget extends StatelessWidget {
  final String title;
  final String message;
  final Icon icon;
  final bool success;

  const AlertWidget({
    super.key,
    required this.title,
    required this.message,
    required this.icon,
    required this.success,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: dialogMargin,
      child: AlertDialog(
        title: Center(child: Text(title, style: GoogleFonts.poppins())),
        content: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(message, style: GoogleFonts.poppins(fontSize: 18)),
              icon,
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();

              if (success) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const MainHomeView()),
                );
              }
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
