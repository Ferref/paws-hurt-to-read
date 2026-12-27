import 'package:frontend/features/authentication/models/user.dart';
import 'package:frontend/features/authentication/services/registration_service.dart';

class RegistrationViewModel {
  final RegistrationService _registrationService;

  RegistrationViewModel(this._registrationService);

  Future<User> store(
    String name,
    String email,
    String password,
    String passwordConfirmation,
  ) {
    return _registrationService.store(
      name: name,
      email: email,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );
  }
}
