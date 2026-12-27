import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:frontend/shared/utils/formatter.dart';
import 'package:frontend/features/library/views/my_books/choice_widget.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:frontend/main.dart';
import 'package:frontend/shared/common/book_grid.dart';
import 'package:frontend/shared/common/search_bar_widget.dart';
import 'package:frontend/features/catalog/models/book.dart';
import 'package:frontend/features/library/viewmodels/my_books_view_model.dart';
import 'package:frontend/features/library/views/my_books/import_widget.dart';
import 'package:frontend/shared/utils/error_messages.dart';

const int _managedBookTitleLimit = 60;

class MyBooksView extends StatefulWidget {
  const MyBooksView({super.key});

  @override
  State<MyBooksView> createState() => _MyBooksViewState();
}

class _MyBooksViewState extends State<MyBooksView>
    with AutomaticKeepAliveClientMixin {
  final MyBooksViewModel vm = getIt<MyBooksViewModel>();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => vm.loadBooks());
  }

  @override
  bool get wantKeepAlive => true;

  Future<void> _manageBook(Book book) async {
    final bookChanged =
        await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (context) => ChoiceWidget(
              title: 'Manage your book',
              message: Formatter.truncateText(
                book.title,
                _managedBookTitleLimit,
              ),
              bookId: book.id,
            ),
          ),
        ) ??
        false;

    if (bookChanged) {
      vm.loadBooks();
    }
  }

  Widget _buildError() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        const Icon(FontAwesomeIcons.searchengin, size: 100),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            ErrorMessages.text(vm.error!),
            style: GoogleFonts.poppins(fontSize: 24),
          ),
        ),
        ElevatedButton(onPressed: vm.loadBooks, child: const Text('Retry')),
      ],
    );
  }

  Widget _buildBooks() {
    final visibleBooks = vm.books
        .where(
          (book) =>
              book.title.toLowerCase().contains(_searchQuery.toLowerCase()),
        )
        .toList();

    if (visibleBooks.isEmpty) {
      return Center(
        child: Text(
          _searchQuery.isEmpty ? 'No books found' : 'No matching books',
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: vm.loadBooks,
      child: BookGrid(
        books: visibleBooks,
        onBookTap: _manageBook,
        cardColor: Theme.of(context).navigationBarTheme.backgroundColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Scaffold(
      backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            SearchBarWidget(
              onChanged: (searchQuery) {
                setState(() => _searchQuery = searchQuery);
              },
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: vm,
                builder: (context, _) {
                  if (vm.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (vm.error != null) {
                    return _buildError();
                  }

                  return _buildBooks();
                },
              ),
            ),
            const SizedBox(height: 16),
            const ImportWidget(),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
