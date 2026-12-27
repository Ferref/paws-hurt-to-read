import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:frontend/features/authentication/models/user.dart';
import 'package:frontend/features/authentication/services/api_http_method.dart';
import 'package:frontend/shared/config/api_routes.dart';
import 'package:frontend/shared/config/http_status_codes.dart';
import 'package:frontend/shared/config/storage_keys.dart';
import 'package:http/http.dart' as http;

class AuthenticatedApiClient {
  AuthenticatedApiClient({required this.host, required this.storage});

  final String host;
  final FlutterSecureStorage storage;
  User? user;

  Future<http.Response> send(
    ApiHttpMethod method,
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    final currentUser = user;
    if (currentUser == null) {
      throw Exception('Not authenticated');
    }

    final uri = Uri.parse('$host/$endpoint');
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${currentUser.accessToken}',
    };
    var response = await _sendRequest(method, uri, headers, body);

    if (response.statusCode != HttpStatusCode.unauthorized) {
      return response;
    }

    await refreshAccessToken();

    final refreshedUser = user;
    if (refreshedUser == null) {
      throw Exception('Not authenticated');
    }

    headers['Authorization'] = 'Bearer ${refreshedUser.accessToken}';
    response = await _sendRequest(method, uri, headers, body);

    if (response.statusCode == HttpStatusCode.unauthorized) {
      throw Exception('Session expired');
    }

    return response;
  }

  Future<void> refreshAccessToken() async {
    final refreshToken = await storage.read(key: StorageKeys.refreshToken);
    if (refreshToken == null) {
      throw Exception('Not authenticated');
    }

    final response = await http.post(
      Uri.parse('$host/${ApiRoutes.refresh}'),
      headers: {
        'Content-Type': 'application/json',
        'X-Refresh-Token': refreshToken,
      },
    );

    if (response.statusCode != HttpStatusCode.ok) {
      await storage.delete(key: StorageKeys.refreshToken);
      throw Exception('Session expired');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    user?.accessToken = decoded['access_token'].toString();
    await storage.write(
      key: StorageKeys.refreshToken,
      value: decoded['refresh_token'].toString(),
    );
  }

  Future<http.Response> _sendRequest(
    ApiHttpMethod method,
    Uri uri,
    Map<String, String> headers,
    Map<String, dynamic>? body,
  ) {
    final encodedBody = body == null ? null : jsonEncode(body);
    switch (method) {
      case ApiHttpMethod.get:
        return http.get(uri, headers: headers);
      case ApiHttpMethod.post:
        return http.post(uri, headers: headers, body: encodedBody);
      case ApiHttpMethod.patch:
        return http.patch(uri, headers: headers, body: encodedBody);
      case ApiHttpMethod.delete:
        return http.delete(uri, headers: headers, body: encodedBody);
    }
  }
}
