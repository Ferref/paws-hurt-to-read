import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:frontend/shared/common/alert_dialog.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';

import 'package:frontend/main.dart';

import 'package:frontend/features/catalog/models/book_details.dart';
import 'package:frontend/features/catalog/viewmodels/book_details_view_model.dart';

const String _epubFormat = 'application/epub+zip';
const int _summaryLeadingCharacters = 1;
const double _coverHeight = 300;
const double _feedbackIconSize = 50;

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

  Color? get _foreground => Theme.of(context).appBarTheme.foregroundColor;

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

  Widget _buildInfoLine(String text) {
    return Text(
      text,
      style: GoogleFonts.lato(fontSize: 14, color: _foreground),
    );
  }

  Widget _buildAddToMyBooksChip() {
    return InkWell(
      onTap: _addToMyBooks,
      child: Chip(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        avatar: Icon(
          Icons.book,
          color: Theme.of(context).appBarTheme.backgroundColor,
        ),
        label: Text(
          'Add to my books',
          style: TextStyle(
            color: Theme.of(context).navigationBarTheme.backgroundColor,
          ),
        ),
      ),
    );
  }

  Widget _buildSummary(BookDetails details) {
    final summary = details.summary;

    if (summary == null || summary.isEmpty) {
      return Text(
        'No summary available.',
        style: TextStyle(color: _foreground),
      );
    }

    return Text(
      summary.substring(_summaryLeadingCharacters),
      style: GoogleFonts.lato(fontSize: 16, color: _foreground),
    );
  }

  Widget _buildDetails(BookDetails details) {
    final coverImage = details.coverImage;
    final authors = details.authors
        .map((author) => author['name'].toString())
        .join(', ');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (coverImage != null && coverImage.isNotEmpty)
            Center(
              child: Image.network(
                coverImage,
                height: _coverHeight,
                fit: BoxFit.contain,
              ),
            ),
          const SizedBox(height: 20),
          Text(
            details.title,
            style: GoogleFonts.lato(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: _foreground,
            ),
          ),
          const SizedBox(height: 20),
          if (details.authors.isNotEmpty) _buildInfoLine('By: $authors'),
          if (details.downloadCount != null)
            _buildInfoLine('Downloads: ${details.downloadCount}'),
          if (details.readingEaseScore != null)
            _buildInfoLine('Readability: ${details.readingEaseScore}'),
          const SizedBox(height: 12),
          _buildSummary(details),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceEvenly,
              children: [
                if (details.formats[_epubFormat] != null)
                  _buildAddToMyBooksChip(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_vm.isLoading) {
      return Center(child: CircularProgressIndicator(color: _foreground));
    }

    final details = _vm.bookDetails;
    if (details == null) {
      return Center(
        child: Text(
          'No details available',
          style: TextStyle(color: _foreground),
        ),
      );
    }

    return _buildDetails(details);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _vm,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            iconTheme: IconThemeData(color: _foreground),
            title: Text(
              'Book Details',
              style: GoogleFonts.lato(
                color: _foreground,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
          ),
          backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
          body: _buildBody(),
        );
      },
    );
  }
}
