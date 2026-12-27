import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_file_downloader/flutter_file_downloader.dart';

import 'package:frontend/shared/config/api_routes.dart';
import 'package:frontend/features/library/models/user_book.dart';
import 'package:frontend/features/authentication/models/user.dart';
import 'package:frontend/features/catalog/models/book.dart';
import 'package:frontend/features/authentication/services/api_http_method.dart';
import 'package:frontend/features/authentication/services/authenticated_api_client.dart';

class AuthService {
  final String host = ApiRoutes.basePath;
  final String loginEndpoint = ApiRoutes.login;
  final String logoutEndpoint = ApiRoutes.logout;
  final String userBooksEndpoint = ApiRoutes.userBooks;
  final String registrationEmailEndpoint = ApiRoutes.registrationEmail;
  final String epubsEndpoint = ApiRoutes.epubs;

  final FlutterSecureStorage storage = const FlutterSecureStorage();
  final AuthenticatedApiClient _apiClient = AuthenticatedApiClient(
    host: ApiRoutes.basePath,
    storage: const FlutterSecureStorage(),
  );

  late User user;

  Future<http.Response> _authGet(String endpoint) async {
    return _apiClient.send(ApiHttpMethod.get, endpoint);
  }

  Future<http.Response> _authDelete(String endpoint) async {
    return _apiClient.send(ApiHttpMethod.delete, endpoint);
  }

  Future<http.Response> _authPost(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    return _apiClient.send(ApiHttpMethod.post, endpoint, body: body);
  }

  Future<http.Response> _authPatch(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    return _apiClient.send(ApiHttpMethod.patch, endpoint, body: body);
  }

  Future<void> destroy() async {
    final refreshToken = await storage.read(key: 'refresh_token');

    if (refreshToken != null) {
      await http.post(
        Uri.parse('$host/$logoutEndpoint'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${user.accessToken}',
          'X-Refresh-Token': refreshToken,
        },
      );
    }

    await storage.delete(key: 'refresh_token');
  }

  Future<User> store({required String name, required String password}) async {
    final uri = Uri.parse('$host/$loginEndpoint');

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'password': password}),
    );

    if (response.statusCode == 401) {
      throw Exception(response.body);
    }

    if (response.statusCode != 201) {
      throw Exception('Login failed');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;

    await storage.write(key: 'refresh_token', value: decoded['refresh_token']);

    user = User.fromJson(decoded);
    _apiClient.user = user;
    return user;
  }

  Future<bool> storeBook({required int bookId}) async {
    final endpoint = ApiRoutes.userBooks
        .replaceAll("{user}", user.id)
        .replaceAll("{book}", bookId.toString());

    final response = await _authPost(endpoint, {});

    if (response.statusCode == 409) {
      throw Exception(
        'Failed to add book for user, book already in collection...',
      );
    }

    if (response.statusCode != 201) {
      throw Exception('Failed to add book for user');
    }

    return true;
  }

  Future<List<UserBook>> getBooks() async {
    final endpoint = userBooksEndpoint
        .replaceAll('{user}', user.id.toString())
        .replaceAll('/{book}', '');

    final response = await _authGet(endpoint);

    if (response.statusCode == 404) {
      throw Exception('You have no books yet, check the explore page! :)');
    }
    if (response.statusCode != 200) {
      throw Exception('Failed to get books for user, please try again later');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final list = (decoded['data']?['user_books'] as List?) ?? const [];

    return list
        .map((e) => UserBook.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> deleteBook(int bookId) async {
    final endpoint = userBooksEndpoint
        .replaceAll('{user}', user.id.toString())
        .replaceAll('{book}', bookId.toString());

    final response = await _authDelete(endpoint);

    if (response.statusCode != 200) {
      throw Exception('Failed to delete book for user, please try again later');
    }
  }

  Future<String> changeEmail({
    required String oldEmail,
    required String newEmail,
  }) async {
    final endpoint = registrationEmailEndpoint.replaceAll(
      '{user}',
      user.id.toString(),
    );

    final response = await _authPatch(endpoint, {
      'old_email': oldEmail,
      'new_email': newEmail,
    });

    if (response.statusCode == 400 ||
        response.statusCode == 409 ||
        response.statusCode == 422) {
      throw Exception(response.body);
    }

    if (response.statusCode != 200) {
      throw Exception(
        jsonEncode({
          'errors': {
            'message': ['Failed to update email'],
          },
        }),
      );
    }

    user.email = newEmail;
    return newEmail;
  }

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    final endpoint = ApiRoutes.registrationPassword.replaceAll(
      '{user}',
      user.id,
    );

    final response = await _authPatch(endpoint, {
      'old_password': oldPassword,
      'new_password': newPassword,
      'new_password_confirmation': newPasswordConfirmation,
    });

    if (response.statusCode != 200) {
      throw Exception(response.body);
    }

    await storage.delete(key: 'refresh_token');
  }

  Future<void> resetPassword({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await http.post(
      Uri.parse('$host/${ApiRoutes.passwordReset}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(response.body);
    }
  }

  Future<UserBook> importEpub(String filePath) async {
    final endpoint = ApiRoutes.uploadedBooks.replaceAll('{user}', user.id);
    final uri = Uri.parse('$host/$endpoint');
    final request = http.MultipartRequest('POST', uri)
      ..headers['Authorization'] = 'Bearer ${user.accessToken}'
      ..files.add(await http.MultipartFile.fromPath('epub', filePath));

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode != 201) {
      throw Exception(response.body);
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final bookId = decoded['book_id'];
    final uploadedBook = await _loadUploadedBook(bookId);
    return uploadedBook;
  }

  Future<UserBook> _loadUploadedBook(dynamic bookId) async {
    final book = await fetchUploadedBook(bookId);
    return UserBook(book: book, cfi: '', downloaded: true, readCount: 0);
  }

  Future<Book> fetchUploadedBook(dynamic bookId) async {
    final endpoint = ApiRoutes.bookDetails.replaceAll(
      '{id}',
      bookId.toString(),
    );
    final response = await _authGet(endpoint);
    if (response.statusCode != 200) {
      throw Exception('Failed to load uploaded book');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return Book.fromJson(decoded);
  }

  Future<Map<String, dynamic>> getReadingAnalysis() async {
    final endpoint = ApiRoutes.readingAnalysis.replaceAll('{user}', user.id);
    final response = await _authGet(endpoint);

    if (response.statusCode != 200) {
      throw Exception('Failed to load reading analysis');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<void> updateReadingProgress({
    required int bookId,
    String? cfi,
    bool? downloaded,
    int? readCount,
  }) async {
    final endpoint = ApiRoutes.readingProgress
        .replaceAll('{user}', user.id)
        .replaceAll('{book}', bookId.toString());
    final body = <String, dynamic>{};
    if (cfi != null) body['cfi'] = cfi;
    if (downloaded != null) body['downloaded'] = downloaded;
    if (readCount != null) body['read_count'] = readCount;

    await _authPatch(endpoint, body);
  }

  Future<void> downloadEpub({required int bookId}) async {
    final completer = Completer<void>();

    final endpoint = '$host/$epubsEndpoint'.replaceAll(
      '{book}',
      bookId.toString(),
    );

    final headerResponse = await http.head(
      Uri.parse(endpoint),
      headers: {'Authorization': 'Bearer ${user.accessToken}'},
    );

    if (headerResponse.statusCode == 404) {
      throw Exception('No Epub file for this book. Please try again later.');
    }

    if (headerResponse.statusCode != 200) {
      throw Exception('Failed to download book. Please try again later.');
    }

    FileDownloader.downloadFile(
      url: endpoint,
      headers: {'Authorization': 'Bearer ${user.accessToken}'},
      name: "$bookId.epub",
      subPath: "epubs/",
      downloadService: DownloadService.httpConnection,
      onDownloadCompleted: (String path) async {
        try {
          final newName = '/storage/emulated/0/Download/epubs/$bookId.epub';

          await File(path).rename(newName);
          await updateReadingProgress(bookId: bookId, downloaded: true);
          completer.complete();
        } catch (e) {
          completer.completeError(e);
        }
      },
      onDownloadError: (String error) {
        completer.completeError(
          Exception('Download failed. Please try again later.'),
        );
      },
    );

    return completer.future;
  }
}
