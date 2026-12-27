import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:frontend/features/catalog/models/book.dart';

const int _columnCount = 2;
const double _gridSpacing = 12;
const double _cardAspectRatio = 0.65;
const double _cardRadius = 10;
const double _titleHeight = 42;
const double _titleFontSize = 16;
const double _placeholderIconSize = 40;

class BookGrid extends StatelessWidget {
  const BookGrid({
    super.key,
    required this.books,
    required this.onBookTap,
    this.controller,
    this.cardColor,
  });

  final List<Book> books;
  final ValueChanged<Book> onBookTap;
  final ScrollController? controller;
  final Color? cardColor;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      controller: controller,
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
          color: cardColor,
          elevation: 2,
          clipBehavior: Clip.hardEdge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_cardRadius),
          ),
          child: InkWell(
            onTap: () => onBookTap(book),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _BookCover(coverImage: book.coverImage)),
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: SizedBox(
                    height: _titleHeight,
                    child: Center(
                      child: Text(
                        book.title,
                        style: GoogleFonts.lato(
                          fontSize: _titleFontSize,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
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

    if (cover == null || cover.isEmpty) {
      return Center(
        child: Icon(
          Icons.book,
          size: _placeholderIconSize,
          color: Theme.of(context).iconTheme.color,
        ),
      );
    }

    return Image.network(
      cover,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) =>
          const Center(child: Icon(Icons.broken_image)),
      loadingBuilder: (context, child, progress) {
        if (progress == null) {
          return child;
        }
        return const Center(child: CircularProgressIndicator());
      },
    );
  }
}
