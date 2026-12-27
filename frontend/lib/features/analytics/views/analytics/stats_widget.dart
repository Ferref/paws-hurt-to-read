import 'package:flutter/material.dart';

class StatsWidget extends StatelessWidget {
  const StatsWidget({
    super.key,
    required this.ownedBooks,
    required this.downloadedBooks,
    required this.readBooks,
  });

  final int ownedBooks;
  final int downloadedBooks;
  final int readBooks;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
        'Owned books: $ownedBooks \nDownloaded books: $downloadedBooks \nRead books: $readBooks',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: Theme.of(context).appBarTheme.foregroundColor,
        ),
      ),
    );
  }
}
