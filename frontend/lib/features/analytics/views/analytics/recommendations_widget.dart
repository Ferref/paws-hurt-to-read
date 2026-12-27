import 'package:flutter/material.dart';
import 'package:frontend/features/catalog/models/book.dart';
import 'package:frontend/features/catalog/views/book_details_view.dart';

const double _coverWidth = 48;
const double _coverRadius = 8;

class RecommendationsWidget extends StatelessWidget {
  const RecommendationsWidget({super.key, required this.recommendations});

  final List<Book> recommendations;

  @override
  Widget build(BuildContext context) {
    if (recommendations.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          'Recommendations will appear after you read more books',
          textAlign: TextAlign.center,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          for (final book in recommendations)
            Card(
              child: ListTile(
                leading: _RecommendationCover(coverImage: book.coverImage),
                title: Text(
                  book.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BookDetailsView(bookId: book.id),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _RecommendationCover extends StatelessWidget {
  const _RecommendationCover({required this.coverImage});

  final String? coverImage;

  @override
  Widget build(BuildContext context) {
    final cover = coverImage;

    if (cover == null || cover.isEmpty) {
      return const Icon(Icons.menu_book);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(_coverRadius),
      child: Image.network(cover, width: _coverWidth, fit: BoxFit.cover),
    );
  }
}
