import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:frontend/features/catalog/models/book.dart';
import 'package:frontend/features/catalog/services/book_service.dart';
import 'package:frontend/shared/utils/error_messages.dart';

const int _pageSize = 25;
const int _firstBookId = 1;
const int _minSearchLength = 2;
const Duration _searchDebounce = Duration(milliseconds: 400);

class ExploreViewModel extends ChangeNotifier {
  final BookService _bookService;

  ExploreViewModel(this._bookService);

  final List<Book> _books = [];
  List<Book> _searchResults = [];
  Timer? _searchTimer;
  String _searchQuery = '';
  bool _loading = false;
  bool _searching = false;
  bool _hasMore = true;
  int _page = 0;
  String? _error;
  bool _showBooks = true;

  List<Book> get books => _isSearchActive ? _searchResults : _books;
  String get searchQuery => _searchQuery;
  bool get loading => _loading;
  bool get searching => _searching;
  String? get error => _error;
  bool get showBooks => _showBooks;

  bool get _isSearchActive => _searchQuery.length >= _minSearchLength;

  void setShowBooks(bool value) {
    if (_showBooks != value) {
      _showBooks = value;
      notifyListeners();
    }
  }

  void search(String query) {
    _searchQuery = query.trim();
    _searchTimer?.cancel();

    if (!_isSearchActive) {
      _searchResults = [];
      _searching = false;
      notifyListeners();
      return;
    }

    _searching = true;
    notifyListeners();

    _searchTimer = Timer(_searchDebounce, _loadSearchResults);
  }

  Future<void> loadNext() async {
    if (_loading || !_hasMore || _isSearchActive) {
      return;
    }

    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final firstBookId = _page * _pageSize + _firstBookId;
      final lastBookId = firstBookId + _pageSize - 1;
      final fetchedBooks = await _bookService.fetchRange(
        start: firstBookId,
        end: lastBookId,
      );

      _hasMore = fetchedBooks.isNotEmpty;
      _books.addAll(fetchedBooks);
      _page++;
    } catch (loadError) {
      _error = ErrorMessages.text(loadError);
      _hasMore = false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> ensureLoaded() async {
    if (_books.isEmpty) {
      await loadNext();
    }
  }

  Future<void> refresh() async {
    _books.clear();
    _hasMore = true;
    _error = null;
    _page = 0;
    notifyListeners();

    await loadNext();
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadSearchResults() async {
    final searchedQuery = _searchQuery;

    try {
      final results = await _bookService.searchBooks(searchedQuery);

      if (searchedQuery == _searchQuery) {
        _searchResults = results;
        _error = null;
      }
    } catch (searchError) {
      _error = ErrorMessages.text(searchError);
    } finally {
      _searching = false;
      notifyListeners();
    }
  }
}
