import 'package:flutter/material.dart';
import 'package:frontend/features/catalog/models/book.dart';
import 'package:frontend/features/catalog/views/book_details_view.dart';

class RecommendationsWidget extends StatelessWidget {
  const RecommendationsWidget({
    super.key,
    required this.context,
    required this.recommendations,
  });

  final BuildContext context;
  final List<Book> recommendations;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: recommendations.isEmpty
          ? const Text(
              'Recommendations will appear after you read more books',
              textAlign: TextAlign.center,
            )
          : Column(
              children: recommendations.map((book) {
                return ListTile(
                  leading: book.coverImage?.isNotEmpty == true
                      ? Image.network(
                          book.coverImage!,
                          width: 50,
                          fit: BoxFit.cover,
                        )
                      : const Icon(Icons.book),
                  title: Text(book.title),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BookDetailsView(bookId: book.id),
                      ),
                    );
                  },
                );
              }).toList(),
            ),
    );
  }
}
