import 'package:frontend/features/catalog/models/book.dart';
import 'package:frontend/features/library/models/reading_status.dart';

class UserBook {
  final Book book;
  final String cfi;
  final bool downloaded;
  final int readCount;

  UserBook({
    required this.book,
    required this.cfi,
    required this.downloaded,
    required this.readCount,
  });

  ReadingStatus get readingStatus {
    if (readCount > 0) {
      return ReadingStatus.read;
    }
    if (downloaded) {
      return ReadingStatus.downloaded;
    }
    return ReadingStatus.notRead;
  }

  factory UserBook.fromJson(Map<String, dynamic> json) {
    return UserBook(
      cfi: (json['cfi'] ?? '').toString(),
      book: Book.fromJson(json['book'] as Map<String, dynamic>),
      downloaded: json['downloaded'] == true,
      readCount: (json['read_count'] as num?)?.toInt() ?? 0,
    );
  }
}
