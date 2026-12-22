import 'package:flutter/material.dart';
import '../../localization/app_locale.dart';
import '../../models/book_model.dart';
import '../../services/auth_service.dart';
import '../../services/borrow_service.dart';
import 'pdf_reader_screen.dart';

class BookDetailScreen extends StatefulWidget {
  final BookModel book;

  const BookDetailScreen({super.key, required this.book});

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  final _authService = AuthService();
  final _borrowService = BorrowService();
  bool _isSubmitting = false;

  // Function បម្លែង Link GitHub (/blob/) និង Google Drive ទៅជា Direct Link
  String _directImageUrl(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return '';

    if (trimmed.contains('github.com/') && trimmed.contains('/blob/')) {
      return trimmed
          .replaceFirst(
              'https://github.com/', 'https://raw.githubusercontent.com/')
          .replaceFirst('/blob/', '/');
    }

    final driveRegex = RegExp(r'/d/([a-zA-Z0-9_-]+)');
    final match = driveRegex.firstMatch(trimmed);
    if (trimmed.contains('drive.google.com') && match != null) {
      return 'https://drive.google.com/uc?export=download&id=${match.group(1)}';
    }

    return trimmed;
  }

  Future<void> _requestBorrow() async {
    final user = _authService.currentUser;
    if (user == null) return;

    setState(() => _isSubmitting = true);
    try {
      String userName = user.email ?? 'Student';
      try {
        final profile = await _authService.getUserData(user.uid);
        if (profile.fullName.isNotEmpty) {
          userName = profile.fullName;
        }
      } catch (_) {}

      await _borrowService.requestBorrow(
        userId: user.uid,
        userName: userName,
        bookId: widget.book.id,
        bookTitle: widget.book.title,
        bookCoverUrl: _directImageUrl(widget.book.coverUrl),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocale.t('borrow_submitted'))),
      );
    } catch (e) {
      if (!mounted) return;
      final message = e.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Widget _buildCoverPlaceholder() {
    return Container(
      height: 240,
      width: 170,
      color: const Color(0xFFE2E8F0),
      child: const Icon(
        Icons.menu_book_rounded,
        size: 64,
        color: Color(0xFF0B1E59),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool available = widget.book.isAvailable;
    final String coverUrl = _directImageUrl(widget.book.coverUrl);

    return Scaffold(
      appBar: AppBar(title: Text(AppLocale.t('book_details'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: coverUrl.isNotEmpty
                    ? Image.network(
                        coverUrl,
                        height: 240,
                        width: 170,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            height: 240,
                            width: 170,
                            color: const Color(0xFFE2E8F0),
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
                          );
                        },
                        errorBuilder: (_, _, _) => _buildCoverPlaceholder(),
                      )
                    : _buildCoverPlaceholder(),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Chip(label: Text(widget.book.category)),
                const SizedBox(width: 8),
                Chip(
                  backgroundColor:
                      available ? Colors.green.shade100 : Colors.red.shade100,
                  label: Text(
                    available
                        ? '${AppLocale.t('available')} (${widget.book.availableCopies}/${widget.book.totalCopies})'
                        : AppLocale.t('out_of_stock'),
                    style: TextStyle(
                      color: available
                          ? Colors.green.shade900
                          : Colors.red.shade900,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              widget.book.title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              '${AppLocale.t('by_author')} ${widget.book.author}',
              style: TextStyle(fontSize: 15, color: Colors.grey.shade700),
            ),
            const Divider(height: 32),
            Text(
              AppLocale.t('description'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              widget.book.description.isEmpty
                  ? AppLocale.t('no_description')
                  : widget.book.description,
              style: const TextStyle(fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                if (widget.book.pdfUrl.isNotEmpty)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PdfReaderScreen(
                              title: widget.book.title,
                              pdfUrl: widget.book.pdfUrl,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.picture_as_pdf),
                      label: Text(AppLocale.t('read_ebook')),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                if (widget.book.pdfUrl.isNotEmpty) const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed:
                        (!available || _isSubmitting) ? null : _requestBorrow,
                    icon: const Icon(Icons.bookmark_add_outlined),
                    label: Text(
                      _isSubmitting
                          ? AppLocale.t('requesting')
                          : AppLocale.t('borrow_book'),
                    ),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}