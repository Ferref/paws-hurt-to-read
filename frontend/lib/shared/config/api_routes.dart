import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiRoutes {
  ApiRoutes._();

  static final String basePath = dotenv.env['API_HOST']!;

  static final String registration = "api/auth/register";
  static final String registrationEmail = "api/auth/users/{user}/email";
  static final String registrationPassword = "api/auth/users/{user}/password";
  static final String passwordReset = "api/auth/password/reset";

  static final String login = "api/auth/login";
  static final String logout = "api/auth/logout";
  static final String refresh = "api/auth/refresh";

  static final String bookDetails = "api/books/{id}";
  static final String bookCovers = "api/books/range/{range}";
  static final String bookSearch = "api/books/search";

  static final String userBooks = "api/users/{user}/books/{book}";
  static final String uploadedBooks = "api/users/{user}/uploaded-books";
  static final String readingProgress =
      "api/users/{user}/books/{book}/progress";
  static final String readingAnalysis = "api/users/{user}/reading-analysis";

  static final String epubs = "api/epubs/{book}";
}
