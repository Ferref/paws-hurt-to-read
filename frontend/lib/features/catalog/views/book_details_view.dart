import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:frontend/shared/common/alert_dialog.dart';
import 'package:flutter/material.dart';

import 'package:frontend/main.dart';

import 'package:frontend/features/catalog/models/book_details.dart';
import 'package:frontend/features/catalog/viewmodels/book_details_view_model.dart';

const String _epubFormat = 'application/epub+zip';
const int _summaryLeadingCharacters = 1;
const double _coverHeight = 300;
const double _coverRadius = 16;
const double _feedbackIconSize = 50;
const EdgeInsets _pagePadding = EdgeInsets.all(20);

class BookDetailsView extends StatefulWidget {
  final int bookId;

  const BookDetailsView({super.key, required this.bookId});

  @override
  State<BookDetailsView> createState() => _BookDetailsViewState();
}

class _BookDetailsViewState extends State<BookDetailsView> {
  final BookDetailsViewModel _vm = getIt<BookDetailsViewModel>();

  @override
  void initState() {
    super.initState();
    _vm.fetchBookDetails(widget.bookId);
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  Future<void> _addToMyBooks() async {
    final success = await _vm.storeBook(widget.bookId);

    if (!mounted) {
      return;
    }

    showDialog(
      context: context,
      builder: (_) => AlertWidget(
        title: success ? 'Success' : 'Oh no',
        message: success
            ? 'Enjoy your book'
            : (_vm.errorMessage ?? 'Something went wrong...'),
        icon: Icon(
          success ? FontAwesomeIcons.cat : FontAwesomeIcons.bug,
          size: _feedbackIconSize,
        ),
        success: success,
      ),
    );
  }

  Widget _buildCover(String? coverImage) {
    if (coverImage == null || coverImage.isEmpty) {
      return const SizedBox.shrink();
    }

    return Center(
      child: Card(
        elevation: 4,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(_coverRadius),
          child: Image.network(
            coverImage,
            height: _coverHeight,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }

  Widget _buildStatChips(BookDetails details) {
    final downloadCount = details.downloadCount;
    final readingEaseScore = details.readingEaseScore;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (downloadCount != null)
          Chip(
            avatar: const Icon(Icons.download_outlined),
            label: Text('$downloadCount downloads'),
          ),
        if (readingEaseScore != null)
          Chip(
            avatar: const Icon(Icons.speed_outlined),
            label: Text('Readability $readingEaseScore'),
          ),
      ],
    );
  }

  Widget _buildSummary(BookDetails details) {
    final summary = details.summary;
    final textTheme = Theme.of(context).textTheme;

    if (summary == null || summary.isEmpty) {
      return Text('No summary available.', style: textTheme.bodyMedium);
    }

    return Text(
      summary.substring(_summaryLeadingCharacters),
      style: textTheme.bodyMedium?.copyWith(height: 1.5),
    );
  }

  Widget _buildDetails(BookDetails details) {
    final textTheme = Theme.of(context).textTheme;
    final authors = details.authors
        .map((author) => author['name'].toString())
        .join(', ');

    return SingleChildScrollView(
      padding: _pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCover(details.coverImage),
          const SizedBox(height: 24),
          Text(
            details.title,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          if (details.authors.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              authors,
              style: textTheme.titleSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 16),
          _buildStatChips(details),
          const SizedBox(height: 20),
          _buildSummary(details),
          const SizedBox(height: 28),
          if (details.formats[_epubFormat] != null)
            FilledButton.icon(
              onPressed: _addToMyBooks,
              icon: const Icon(Icons.library_add_outlined),
              label: const Text('Add to my books'),
            ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_vm.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final details = _vm.bookDetails;
    if (details == null) {
      return const Center(child: Text('No details available'));
    }

    return _buildDetails(details);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _vm,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Book Details')),
          body: _buildBody(),
        );
      },
    );
  }
}
