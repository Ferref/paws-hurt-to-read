import 'package:flutter/material.dart';
import 'package:frontend/features/authentication/services/auth_service.dart';
import 'package:frontend/shared/common/dialog_layout.dart';
import 'package:frontend/shared/common/messages.dart';
import 'package:frontend/shared/utils/error_messages.dart';
import 'package:frontend/shared/utils/user_book_handler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:frontend/main.dart';

const double _loadingIndicatorSize = 18;

class ChoiceWidget extends StatefulWidget {
  final String title;
  final String message;
  final int bookId;

  const ChoiceWidget({
    super.key,
    required this.title,
    required this.message,
    required this.bookId,
  });

  @override
  State<ChoiceWidget> createState() => _ChoiceWidgetState();
}

class _ChoiceWidgetState extends State<ChoiceWidget> {
  final AuthService _authService = getIt<AuthService>();
  final UserBookHandler _userBookHandler = getIt<UserBookHandler>();
  bool _loading = false;

  void _closeWithMessage(String message, {bool bookChanged = false}) {
    if (!mounted) {
      return;
    }

    Navigator.pop(context, bookChanged);
    showMessage(context, message);
  }

  Future<void> _openBook() async {
    setState(() => _loading = true);

    try {
      final bookOnDevice = await _userBookHandler.isBookOnDevice(widget.bookId);

      if (!bookOnDevice) {
        await _authService.downloadEpub(bookId: widget.bookId);
      }

      await _authService.updateReadingProgress(
        bookId: widget.bookId,
        downloaded: true,
        readCount: 1,
      );

      if (!mounted) {
        return;
      }

      _userBookHandler.openBook(context, widget.bookId);
    } catch (error) {
      _closeWithMessage(ErrorMessages.text(error));
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _removeFromDevice() async {
    try {
      await _userBookHandler.deleteBookFromDevice(widget.bookId);
      _closeWithMessage('Book deleted from device...');
    } catch (_) {
      _closeWithMessage('Failed to delete book from device...');
    }
  }

  Future<void> _removeFromAccount() async {
    try {
      await _authService.deleteBook(widget.bookId);
      _closeWithMessage('Book removed from you account...', bookChanged: true);
    } catch (_) {
      _closeWithMessage('Could not delete book, please try again later...');
    }
  }

  @override
  Widget build(BuildContext context) {
    final textStyle = GoogleFonts.poppins();

    return Padding(
      padding: dialogMargin,
      child: AlertDialog(
        title: Center(child: Text(widget.title, style: textStyle)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.message,
              textAlign: TextAlign.center,
              style: textStyle.copyWith(fontSize: 18),
            ),
            const SizedBox(height: 16),
          ],
        ),
        actionsPadding: const EdgeInsets.all(10),
        actions: [
          SizedBox(
            width: double.infinity,
            child: Column(
              children: [
                TextButton.icon(
                  onPressed: _loading ? null : _openBook,
                  icon: _loading
                      ? const SizedBox(
                          width: _loadingIndicatorSize,
                          height: _loadingIndicatorSize,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(FontAwesomeIcons.bookOpen),
                  label: Text(
                    _loading ? 'Downloading book' : 'Open book',
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
                const SizedBox(height: 4),
                TextButton.icon(
                  onPressed: _removeFromDevice,
                  icon: const Icon(FontAwesomeIcons.trash),
                  label: const Text('Remove from device'),
                ),
                const SizedBox(height: 2),
                TextButton.icon(
                  onPressed: _removeFromAccount,
                  icon: const Icon(FontAwesomeIcons.userSlash),
                  label: const Text('Remove from account'),
                ),
                const SizedBox(height: 16),
                TextButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(FontAwesomeIcons.xmark),
                  label: const Text('Cancel'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
