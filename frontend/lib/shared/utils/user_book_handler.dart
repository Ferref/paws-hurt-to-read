import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_epub_viewer/flutter_epub_viewer.dart';

import 'package:frontend/shared/config/device_paths.dart';

class UserBookHandler {
  final EpubController _epubController = EpubController();

  Future<bool> isBookOnDevice(int bookId) {
    return File(DevicePaths.epubFile(bookId)).exists();
  }

  Future<void> deleteBookFromDevice(int bookId) async {
    final file = File(DevicePaths.epubFile(bookId));

    if (!await file.exists()) {
      throw Exception('File not on device');
    }

    await file.delete();
  }

  void openBook(BuildContext context, int bookId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(
            iconTheme: IconThemeData(
              color: Theme.of(context).appBarTheme.foregroundColor,
            ),
          ),
          body: EpubViewer(
            displaySettings: EpubDisplaySettings(theme: EpubTheme.dark()),
            epubController: _epubController,
            epubSource: EpubSource.fromFile(File(DevicePaths.epubFile(bookId))),
          ),
        ),
      ),
    );
  }
}
