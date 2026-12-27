class Book {
  final int id;
  final String title;
  final String? coverImage;
  final List<dynamic> subjects;
  final List<dynamic> bookshelves;

  const Book({
    required this.id,
    required this.title,
    this.coverImage,
    this.subjects = const [],
    this.bookshelves = const [],
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    final int id = int.parse(json['id'].toString());
    final String title = json['title']!.toString().trim();
    final String? coverImage = json['cover_image']?.toString();

    return Book(
      id: id,
      title: title,
      coverImage: coverImage,
      subjects: json['subjects'] is List
          ? json['subjects'] as List<dynamic>
          : const [],
      bookshelves: json['bookshelves'] is List
          ? json['bookshelves'] as List<dynamic>
          : const [],
    );
  }
}
