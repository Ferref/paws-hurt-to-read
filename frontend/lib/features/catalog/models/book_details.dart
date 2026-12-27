class BookDetails {
  final String title;
  final List<dynamic> authors;
  final Map<String, dynamic> formats;
  final int? downloadCount;
  final double? readingEaseScore;
  final String? summary;
  final String? coverImage;

  const BookDetails({
    required this.title,
    required this.authors,
    required this.formats,
    this.downloadCount,
    this.readingEaseScore,
    this.summary,
    this.coverImage,
  });

  factory BookDetails.fromJson(Map<String, dynamic> json) {
    return BookDetails(
      title: json['title'].toString().trim(),
      authors: json['authors'] ?? [],
      formats: json['formats'] ?? {},
      downloadCount: json['download_count']?.toInt(),
      readingEaseScore: double.tryParse(json['reading_ease_score'].toString()),
      summary: json['summary']?.toString(),
      coverImage: json['cover_image']?.toString(),
    );
  }
}
