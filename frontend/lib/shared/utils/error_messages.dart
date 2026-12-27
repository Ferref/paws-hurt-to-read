import 'dart:convert';

class ErrorMessages {
  ErrorMessages._();

  static const String exceptionPrefix = 'Exception: ';

  static String text(Object error) {
    return error.toString().replaceFirst(exceptionPrefix, '');
  }

  static Map<String, dynamic>? decode(Object error) {
    try {
      return jsonDecode(text(error)) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  static String? firstFieldError(Map<String, dynamic> decoded, String field) {
    final errors = decoded['errors'];
    if (errors is! Map) {
      return null;
    }

    final fieldErrors = errors[field];
    if (fieldErrors is! List || fieldErrors.isEmpty) {
      return null;
    }

    return fieldErrors.first.toString();
  }
}
