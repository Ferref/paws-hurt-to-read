import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_file_downloader/flutter_file_downloader.dart';

import 'package:frontend/main.dart';
import 'package:frontend/shared/config/api_routes.dart';
import 'package:frontend/shared/config/device_paths.dart';
import 'package:frontend/shared/config/http_status_codes.dart';
import 'package:frontend/shared/config/storage_keys.dart';
import 'package:frontend/features/library/models/reading_progress_body_builder.dart';
import 'package:frontend/features/authentication/models/user.dart';
import 'package:frontend/features/catalog/models/book.dart';
import 'package:frontend/features/authentication/services/api_http_method.dart';
import 'package:frontend/features/authentication/services/authenticated_api_client.dart';

class AuthService {
  final String host = ApiRoutes.basePath;

  final FlutterSecureStorage storage = getIt<FlutterSecureStorage>();
  late final AuthenticatedApiClient _apiClient = AuthenticatedApiClient(
    host: host,
    storage: storage,
  );

  User user = User(id: '', name: '', email: '', accessToken: '');

  void setAuthenticatedUser(User authenticatedUser) {
    user = authenticatedUser;
    _apiClient.user = authenticatedUser;
  }

  String _userEndpoint(String template, {int? bookId}) {
    final endpoint = template.replaceAll('{user}', user.id);

    if (bookId == null) {
      return endpoint.replaceAll('/{book}', '');
    }

    return endpoint.replaceAll('{book}', bookId.toString());
  }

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
    final refreshToken = await storage.read(key: StorageKeys.refreshToken);

    if (refreshToken != null) {
      await http.post(
        Uri.parse('$host/${ApiRoutes.logout}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${user.accessToken}',
          'X-Refresh-Token': refreshToken,
        },
      );
    }

    await storage.delete(key: StorageKeys.refreshToken);
    user = User(id: '', name: '', email: '', accessToken: '');
    _apiClient.user = null;
  }

  Future<User> store({required String name, required String password}) async {
    final response = await http.post(
      Uri.parse('$host/${ApiRoutes.login}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'password': password}),
    );

    if (response.statusCode == HttpStatusCode.unauthorized) {
      throw Exception(response.body);
    }

    if (response.statusCode != HttpStatusCode.created) {
      throw Exception('Login failed');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;

    await storage.write(
      key: StorageKeys.refreshToken,
      value: decoded['refresh_token'],
    );

    final authenticatedUser = User.fromJson(decoded);
    setAuthenticatedUser(authenticatedUser);
    return authenticatedUser;
  }

  Future<bool> storeBook({required int bookId}) async {
    final endpoint = _userEndpoint(ApiRoutes.userBooks, bookId: bookId);

    final response = await _authPost(endpoint, {});

    if (response.statusCode == HttpStatusCode.conflict) {
      throw Exception(
        'Failed to add book for user, book already in collection...',
      );
    }

    if (response.statusCode != HttpStatusCode.created) {
      throw Exception('Failed to add book for user');
    }

    return true;
  }

  Future<List<Book>> getBooks() async {
    final response = await _authGet(_userEndpoint(ApiRoutes.userBooks));

    if (response.statusCode == HttpStatusCode.notFound) {
      throw Exception('You have no books yet, check the explore page! :)');
    }
    if (response.statusCode != HttpStatusCode.ok) {
      throw Exception('Failed to get books for user, please try again later');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final userBooks = (decoded['data']?['user_books'] as List?) ?? const [];

    return userBooks
        .map(
          (userBook) => Book.fromJson(userBook['book'] as Map<String, dynamic>),
        )
        .toList();
  }

  Future<void> deleteBook(int bookId) async {
    final endpoint = _userEndpoint(ApiRoutes.userBooks, bookId: bookId);

    final response = await _authDelete(endpoint);

    if (response.statusCode != HttpStatusCode.ok) {
      throw Exception('Failed to delete book for user, please try again later');
    }
  }

  Future<String> changeEmail({
    required String oldEmail,
    required String newEmail,
  }) async {
    final response = await _authPatch(
      _userEndpoint(ApiRoutes.registrationEmail),
      {'old_email': oldEmail, 'new_email': newEmail},
    );

    final isRejectedByServer =
        response.statusCode == HttpStatusCode.badRequest ||
        response.statusCode == HttpStatusCode.conflict ||
        response.statusCode == HttpStatusCode.unprocessableEntity;

    if (isRejectedByServer) {
      throw Exception(response.body);
    }

    if (response.statusCode != HttpStatusCode.ok) {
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
    final response =
        await _authPatch(_userEndpoint(ApiRoutes.registrationPassword), {
          'old_password': oldPassword,
          'new_password': newPassword,
          'new_password_confirmation': newPasswordConfirmation,
        });

    if (response.statusCode != HttpStatusCode.ok) {
      throw Exception(response.body);
    }

    await storage.delete(key: StorageKeys.refreshToken);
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

    if (response.statusCode != HttpStatusCode.ok) {
      throw Exception(response.body);
    }
  }

  Future<Book> importEpub(String filePath) async {
    final endpoint = _userEndpoint(ApiRoutes.uploadedBooks);
    final request = http.MultipartRequest('POST', Uri.parse('$host/$endpoint'))
      ..headers['Authorization'] = 'Bearer ${user.accessToken}'
      ..files.add(await http.MultipartFile.fromPath('epub', filePath));

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode != HttpStatusCode.created) {
      throw Exception(response.body);
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return fetchUploadedBook(decoded['book_id'] as int);
  }

  Future<Book> fetchUploadedBook(int bookId) async {
    final endpoint = ApiRoutes.bookDetails.replaceAll('{id}', '$bookId');
    final response = await _authGet(endpoint);

    if (response.statusCode != HttpStatusCode.ok) {
      throw Exception('Failed to load uploaded book');
    }

    return Book.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> getReadingAnalysis() async {
    final response = await _authGet(_userEndpoint(ApiRoutes.readingAnalysis));

    if (response.statusCode != HttpStatusCode.ok) {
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
    final endpoint = _userEndpoint(ApiRoutes.readingProgress, bookId: bookId);
    final body = ReadingProgressBodyBuilder()
        .cfi(cfi)
        .downloaded(downloaded)
        .readCount(readCount)
        .build();

    await _authPatch(endpoint, body);
  }

  Future<void> downloadEpub({required int bookId}) async {
    final completer = Completer<void>();
    final authorizationHeaders = {
      'Authorization': 'Bearer ${user.accessToken}',
    };

    final endpoint = '$host/${ApiRoutes.epubs}'.replaceAll(
      '{book}',
      bookId.toString(),
    );

    final headerResponse = await http.head(
      Uri.parse(endpoint),
      headers: authorizationHeaders,
    );

    if (headerResponse.statusCode == HttpStatusCode.notFound) {
      throw Exception('No Epub file for this book. Please try again later.');
    }

    if (headerResponse.statusCode != HttpStatusCode.ok) {
      throw Exception('Failed to download book. Please try again later.');
    }

    FileDownloader.downloadFile(
      url: endpoint,
      headers: authorizationHeaders,
      name: '$bookId.epub',
      subPath: 'epubs/',
      downloadService: DownloadService.httpConnection,
      onDownloadCompleted: (String path) async {
        try {
          await File(path).rename(DevicePaths.epubFile(bookId));
          await updateReadingProgress(bookId: bookId, downloaded: true);
          completer.complete();
        } catch (downloadError) {
          completer.completeError(downloadError);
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
