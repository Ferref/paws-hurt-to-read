import 'package:flutter/material.dart';

class StatsWidget extends StatelessWidget {
  const StatsWidget({
    super.key,
    required this.context,
    required this.theme,
    required this.ownedBooks,
    required this.downloadedBooks,
    required this.readBooks,
  });

  final BuildContext context;
  final ThemeData theme;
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
        style: theme.textTheme.titleMedium?.copyWith(
          color: Theme.of(context).appBarTheme.foregroundColor,
        ),
      ),
    );
  }
}
