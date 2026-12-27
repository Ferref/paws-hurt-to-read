import 'package:flutter/foundation.dart';

import 'package:frontend/features/authentication/models/user.dart';
import 'package:frontend/features/authentication/services/registration_service.dart';

class RegistrationViewModel extends ChangeNotifier {
  final RegistrationService _registrationService;

  User? _user;
  bool _loading = false;

  RegistrationViewModel(this._registrationService);

  User? get user => _user;
  bool get loading => _loading;

  Future<User?> store(
    String name,
    String email,
    String password,
    String passwordConfirmation,
  ) async {
    _loading = true;
    notifyListeners();

    try {
      _user = await _registrationService.store(
        name: name,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      return _user;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
