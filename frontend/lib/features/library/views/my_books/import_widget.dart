import 'package:flutter/material.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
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
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: FilledButton.icon(
        onPressed: () => _importBook(context),
        icon: const Icon(Icons.upload_file),
        label: const Text('Import EPUB'),
      ),
    );
  }
}
