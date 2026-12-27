import 'package:flutter/material.dart';

import 'package:frontend/main.dart';

import 'package:frontend/features/authentication/services/auth_service.dart';
import 'package:frontend/features/catalog/models/book.dart';

class MyBooksViewModel extends ChangeNotifier {
  final AuthService _authService = getIt<AuthService>();

  List<Book> books = [];
  bool isLoading = false;
  Object? error;

  Future<void> loadBooks() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      books = await _authService.getBooks();
    } catch (loadError) {
      error = loadError;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
