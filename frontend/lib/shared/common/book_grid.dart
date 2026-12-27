import 'package:flutter/material.dart';

import 'package:frontend/features/catalog/models/book.dart';

const int _columnCount = 2;
const double _gridSpacing = 14;
const double _cardAspectRatio = 0.62;
const double _titleHeight = 44;
const double _placeholderIconSize = 40;

class BookGrid extends StatelessWidget {
  const BookGrid({
    super.key,
    required this.books,
    required this.onBookTap,
    this.controller,
  });

  final List<Book> books;
  final ValueChanged<Book> onBookTap;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(_gridSpacing),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: _columnCount,
        crossAxisSpacing: _gridSpacing,
        mainAxisSpacing: _gridSpacing,
        childAspectRatio: _cardAspectRatio,
      ),
      itemCount: books.length,
      itemBuilder: (context, index) {
        final book = books[index];

        return Card(
          child: InkWell(
            onTap: () => onBookTap(book),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _BookCover(coverImage: book.coverImage)),
                SizedBox(
                  height: _titleHeight,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Center(
                      child: Text(
                        book.title,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BookCover extends StatelessWidget {
  const _BookCover({required this.coverImage});

  final String? coverImage;

  @override
  Widget build(BuildContext context) {
    final cover = coverImage;
    final colorScheme = Theme.of(context).colorScheme;

    if (cover == null || cover.isEmpty) {
      return ColoredBox(
        color: colorScheme.secondaryContainer,
        child: Center(
          child: Icon(
            Icons.menu_book,
            size: _placeholderIconSize,
            color: colorScheme.onSecondaryContainer,
          ),
        ),
      );
    }

    return Image.network(
      cover,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) =>
          const Center(child: Icon(Icons.broken_image_outlined)),
      loadingBuilder: (context, child, progress) {
        if (progress == null) {
          return child;
        }
        return const Center(child: CircularProgressIndicator());
      },
    );
  }
}
