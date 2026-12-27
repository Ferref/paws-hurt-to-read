import 'package:flutter/material.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:frontend/main.dart';
import 'package:frontend/features/authentication/services/auth_service.dart';
import 'package:frontend/shared/common/messages.dart';
import 'package:frontend/shared/config/device_paths.dart';

class ImportWidget extends StatelessWidget {
  const ImportWidget({super.key});

  Future<void> _importBook(BuildContext context) async {
    final pickedEpub = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['epub'],
    );
    final epubPath = pickedEpub?.files.single.path;
    if (epubPath == null) {
      return;
    }

    final authService = getIt<AuthService>();

    try {
      final importedBook = await authService.importEpub(epubPath);

      await Directory(DevicePaths.epubsDirectory).create(recursive: true);
      await File(epubPath).copy(DevicePaths.epubFile(importedBook.id));
      await authService.updateReadingProgress(
        bookId: importedBook.id,
        downloaded: true,
      );

      if (context.mounted) {
        showMessage(context, 'Book imported');
      }
    } catch (error) {
      if (context.mounted) {
        showMessage(context, error.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ElevatedButton(
          onPressed: () => _importBook(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).appBarTheme.foregroundColor,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text(
            'Import Books',
            style: GoogleFonts.poppins(
              textStyle: TextStyle(
                color: Theme.of(context).appBarTheme.foregroundColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
