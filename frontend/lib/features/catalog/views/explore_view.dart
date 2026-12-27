import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:frontend/shared/common/book_grid.dart';
import 'package:frontend/shared/common/search_bar_widget.dart';
import 'package:frontend/features/catalog/models/book.dart';
import 'package:frontend/features/catalog/views/book_details_view.dart';
import 'package:frontend/features/catalog/viewmodels/explore_view_model.dart';

const double _loadNextThreshold = 300;

class ExploreView extends StatefulWidget {
  final ExploreViewModel vm;

  const ExploreView({super.key, required this.vm});

  @override
  State<ExploreView> createState() => _ExploreViewState();
}

class _ExploreViewState extends State<ExploreView>
    with AutomaticKeepAliveClientMixin {
  late final ScrollController _scroll;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    widget.vm.ensureLoaded();
    _scroll = ScrollController()..addListener(_loadNextNearBottom);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  bool get wantKeepAlive => true;

  void _loadNextNearBottom() {
    final position = _scroll.position;
    if (position.pixels >= position.maxScrollExtent - _loadNextThreshold) {
      widget.vm.loadNext();
    }
  }

  void _openDetails(Book book) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => BookDetailsView(bookId: book.id)),
    );
  }

  Widget _buildBooks(List<Book> books) {
    return Scaffold(
      backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
      body: Column(
        children: [
          SearchBarWidget(
            onChanged: (searchQuery) {
              setState(() => _searchQuery = searchQuery);
            },
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: widget.vm.refresh,
              child: BookGrid(
                controller: _scroll,
                books: books,
                onBookTap: _openDetails,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return AnimatedBuilder(
      animation: widget.vm,
      builder: (context, _) {
        if (widget.vm.loading && widget.vm.books.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (widget.vm.error != null) {
          return Center(child: Text('Error: ${widget.vm.error}'));
        }

        if (!widget.vm.showBooks) {
          return Center(
            child: Text('Explore', style: GoogleFonts.poppins(fontSize: 20)),
          );
        }

        final visibleBooks = widget.vm.books.where((book) {
          return book.title.toLowerCase().contains(_searchQuery.toLowerCase());
        }).toList();

        if (visibleBooks.isEmpty) {
          return Center(
            child: Text(
              _searchQuery.isEmpty ? 'No books available' : 'No matching books',
            ),
          );
        }

        return _buildBooks(visibleBooks);
      },
    );
  }
}
