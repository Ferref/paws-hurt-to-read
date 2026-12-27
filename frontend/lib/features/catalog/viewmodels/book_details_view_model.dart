import 'package:flutter/foundation.dart';

import 'package:frontend/features/catalog/models/book_details.dart';
import 'package:frontend/features/catalog/services/book_service.dart';
import 'package:frontend/features/authentication/services/auth_service.dart';
import 'package:frontend/shared/utils/error_messages.dart';

class BookDetailsViewModel extends ChangeNotifier {
  final BookService _bookService;
  final AuthService _authService;

  BookDetails? _bookDetails;
  bool _isLoading = false;
  String? _errorMessage;

  BookDetailsViewModel(this._bookService, this._authService);

  BookDetails? get bookDetails => _bookDetails;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchBookDetails(int bookId) async {
    _startLoading();

    try {
      _bookDetails = await _bookService.fetchBookDetails(bookId);
    } catch (fetchError) {
      _errorMessage = ErrorMessages.text(fetchError);
    } finally {
      _finishLoading();
    }
  }

  Future<bool> storeBook(int bookId) async {
    _startLoading();

    try {
      await _authService.storeBook(bookId: bookId);
      return true;
    } catch (storeError) {
      _errorMessage = ErrorMessages.text(storeError);
      return false;
    } finally {
      _finishLoading();
    }
  }

  void _startLoading() {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
  }

  void _finishLoading() {
    _isLoading = false;
    notifyListeners();
  }
}
