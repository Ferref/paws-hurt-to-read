class Book {
  final int id;
  final String title;
  final String? coverImage;

  const Book({required this.id, required this.title, this.coverImage});

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: int.parse(json['id'].toString()),
      title: json['title'].toString().trim(),
      coverImage: json['cover_image']?.toString(),
    );
  }
}
