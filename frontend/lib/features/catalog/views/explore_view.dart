import 'package:flutter/material.dart';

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

  Widget _buildBody() {
    final vm = widget.vm;

    if (vm.searching || (vm.loading && vm.books.isEmpty)) {
      return const Center(child: CircularProgressIndicator());
    }

    if (vm.error != null) {
      return Center(child: Text('Error: ${vm.error}'));
    }

    if (vm.books.isEmpty) {
      return Center(
        child: Text(
          vm.searchQuery.isEmpty ? 'No books available' : 'No matching books',
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: vm.refresh,
      child: BookGrid(
        controller: _scroll,
        books: vm.books,
        onBookTap: _openDetails,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return AnimatedBuilder(
      animation: widget.vm,
      builder: (context, _) {
        if (!widget.vm.showBooks) {
          return const SizedBox.shrink();
        }

        return Column(
          children: [
            SearchBarWidget(onChanged: widget.vm.search),
            Expanded(child: _buildBody()),
          ],
        );
      },
    );
  }
}
