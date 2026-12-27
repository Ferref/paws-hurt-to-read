import 'dart:convert';

import 'package:frontend/main.dart';
import 'package:http/http.dart' as http;

import 'package:frontend/features/authentication/services/auth_service.dart';

import 'package:frontend/shared/config/api_routes.dart';
import 'package:frontend/shared/config/http_status_codes.dart';
import 'package:frontend/features/catalog/models/book_details.dart';
import 'package:frontend/features/catalog/models/book.dart';

class BookService {
  final String host = ApiRoutes.basePath;
  final AuthService _authService = getIt<AuthService>();

  Future<http.Response> _get(
    String endpoint, {
    Map<String, String>? queryParameters,
  }) {
    return http.get(
      Uri.parse('$host/$endpoint').replace(queryParameters: queryParameters),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${_authService.user.accessToken}',
      },
    );
  }

  Future<List<Book>> fetchRange({int start = 1, int end = 10}) async {
    final response = await _get(
      ApiRoutes.bookCovers.replaceAll('{range}', '$start-$end'),
    );

    return _parseBooks(response);
  }

  Future<List<Book>> searchBooks(String query) async {
    final response = await _get(
      ApiRoutes.bookSearch,
      queryParameters: {'query': query},
    );

    return _parseBooks(response);
  }

  Future<BookDetails> fetchBookDetails(int bookId) async {
    final response = await _get(
      ApiRoutes.bookDetails.replaceAll('{id}', '$bookId'),
    );

    if (response.statusCode != HttpStatusCode.ok) {
      throw Exception('Failed to load book details: ${response.statusCode}');
    }

    return BookDetails.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  List<Book> _parseBooks(http.Response response) {
    if (response.statusCode != HttpStatusCode.ok) {
      throw Exception('Failed to load data: ${response.statusCode}');
    }

    final body = jsonDecode(response.body);
    if (body is! List) {
      throw Exception('Unexpected response format');
    }

    return body
        .map((bookJson) => Book.fromJson(bookJson as Map<String, dynamic>))
        .toList();
  }
}
