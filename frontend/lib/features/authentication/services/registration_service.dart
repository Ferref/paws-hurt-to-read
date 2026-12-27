import 'dart:convert';
import 'dart:developer' as developer;

import 'package:frontend/main.dart';
import 'package:http/http.dart' as http;

import 'package:frontend/features/authentication/models/user.dart';
import 'package:frontend/shared/config/api_routes.dart';
import 'package:frontend/shared/config/http_status_codes.dart';
import 'package:frontend/shared/config/storage_keys.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:frontend/features/authentication/services/auth_service.dart';

class RegistrationService {
  final String host = ApiRoutes.basePath;
  final String registrationEndpoint = ApiRoutes.registration;
  final FlutterSecureStorage _storage = getIt<FlutterSecureStorage>();

  Future<User> store({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final uri = Uri.parse('$host/$registrationEndpoint');

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      }),
    );

    developer.log(response.body.toString());

    if (response.statusCode == HttpStatusCode.unprocessableEntity) {
      throw Exception(response.body);
    }

    if (response.statusCode != HttpStatusCode.created) {
      throw Exception('Registration failed');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;

    await _storage.write(
      key: StorageKeys.refreshToken,
      value: decoded['refresh_token'],
    );

    final user = User.fromJson(decoded);
    getIt<AuthService>().setAuthenticatedUser(user);
    return user;
  }
}
