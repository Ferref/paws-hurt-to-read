import 'package:frontend/features/authentication/models/user.dart';
import 'package:frontend/features/authentication/services/auth_service.dart';

class AuthViewModel {
  final AuthService _authService;

  AuthViewModel(this._authService);

  Future<User> store(String name, String password) {
    return _authService.store(name: name, password: password);
  }

  Future<void> destroy() {
    return _authService.destroy();
  }
}
