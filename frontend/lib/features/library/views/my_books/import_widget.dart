import 'package:flutter/material.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:frontend/main.dart';
import 'package:frontend/features/authentication/services/auth_service.dart';

class ImportWidget extends StatelessWidget {
  const ImportWidget({super.key});

  Future<void> _importBook(BuildContext context) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['epub'],
    );
    if (result == null || result.files.single.path == null) {
      return;
    }

    final authService = getIt<AuthService>();
    try {
      final userBook = await authService.importEpub(result.files.single.path!);
      final downloadDirectory = Directory('/storage/emulated/0/Download/epubs');
      await downloadDirectory.create(recursive: true);
      await File(
        result.files.single.path!,
      ).copy('${downloadDirectory.path}/${userBook.book.id}.epub');
      await authService.updateReadingProgress(
        bookId: userBook.book.id,
        downloaded: true,
      );

      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Book imported')));
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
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
