import 'package:flutter/material.dart';
import '../../localization/app_locale.dart';
import '../../models/book_model.dart';
import '../../models/borrow_model.dart';
import '../../services/book_service.dart';
import '../../services/borrow_service.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  // បម្លែង Link Google Drive និង GitHub ទៅជា Direct Link ដោយស្វ័យប្រវត្តិ
  String _convertToDirectUrl(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return '';

    if (trimmed.contains('github.com/') && trimmed.contains('/blob/')) {
      return trimmed
          .replaceFirst('https://github.com/', 'https://raw.githubusercontent.com/')
          .replaceFirst('/blob/', '/');
    }

    final driveRegex = RegExp(r'/d/([a-zA-Z0-9_-]+)');
    final match = driveRegex.firstMatch(trimmed);
    if (trimmed.contains('drive.google.com') && match != null) {
      final fileId = match.group(1);
      return 'https://drive.google.com/uc?export=download&id=$fileId';
    }
    return trimmed;
  }

  void _showAddBookDialog(BuildContext context, BookService bookService) {
    final titleCtrl = TextEditingController();
    final authorCtrl = TextEditingController();
    final categoryCtrl = TextEditingController(text: 'Programming');
    final descCtrl = TextEditingController();
    final coverCtrl = TextEditingController();
    final pdfCtrl = TextEditingController();
    final copiesCtrl = TextEditingController(text: '3');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocale.t('add_new_book')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(labelText: '${AppLocale.t('title')} *'),
              ),
              TextField(
                controller: authorCtrl,
                decoration: InputDecoration(labelText: AppLocale.t('author')),
              ),
              TextField(
                controller: categoryCtrl,
                decoration: InputDecoration(labelText: AppLocale.t('category')),
              ),
              TextField(
                controller: copiesCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: AppLocale.t('total_copies')),
              ),
              TextField(
                controller: coverCtrl,
                decoration: InputDecoration(
                  labelText: AppLocale.t('cover_url'),
                  hintText: 'https://...',
                ),
              ),
              TextField(
                controller: pdfCtrl,
                decoration: InputDecoration(
                  labelText: '${AppLocale.t('pdf_url')} *',
                  hintText: 'Google Drive ឬ Direct PDF Link',
                ),
              ),
              TextField(
                controller: descCtrl,
                maxLines: 2,
                decoration: InputDecoration(labelText: AppLocale.t('description')),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppLocale.t('cancel')),
          ),
          FilledButton(
            onPressed: () async {
              final title = titleCtrl.text.trim();
              final rawPdfUrl = pdfCtrl.text.trim();

              if (title.isEmpty || rawPdfUrl.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('សូមបញ្ចូលចំណងជើងសៀវភៅ និង PDF Link ជាមុនសិន!'),
                  ),
                );
                return;
              }

              final copies = int.tryParse(copiesCtrl.text) ?? 1;
              final newBook = BookModel(
                id: '',
                title: title,
                author: authorCtrl.text.trim(),
                category: categoryCtrl.text.trim().isEmpty
                    ? 'General'
                    : categoryCtrl.text.trim(),
                description: descCtrl.text.trim(),
                coverUrl: _convertToDirectUrl(coverCtrl.text),
                pdfUrl: _convertToDirectUrl(rawPdfUrl),
                totalCopies: copies > 0 ? copies : 1,
                availableCopies: copies > 0 ? copies : 1,
                createdAt: DateTime.now(),
              );

              try {
                await bookService.addBook(newBook);
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('បានបន្ថែមសៀវភៅថ្មីដោយជោគជ័យ!')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              }
            },
            child: Text(AppLocale.t('save')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bookService = BookService();
    final borrowService = BorrowService();

    return Scaffold(
      appBar: AppBar(title: Text(AppLocale.t('admin_panel'))),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddBookDialog(context, bookService),
        icon: const Icon(Icons.add),
        label: Text(AppLocale.t('add_book')),
      ),
      body: StreamBuilder<List<BorrowModel>>(
        stream: borrowService.getAllBorrowsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final requests = snapshot.data ?? [];
          if (requests.isEmpty) {
            return Center(child: Text(AppLocale.t('no_requests')));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final item = requests[index];

              return Card(
                child: ListTile(
                  title: Text(item.bookTitle),
                  subtitle: Text('${item.userName} • ${item.status}'),
                  trailing: item.status == 'pending'
                      ? FilledButton(
                          onPressed: () async {
                            try {
                              await borrowService.approveBorrow(
                                  item.id, item.bookId);
                            } catch (e) {
                              if (!context.mounted) return;
                              final msg = e
                                  .toString()
                                  .replaceFirst('Exception: ', '');
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(msg)),
                              );
                            }
                          },
                          child: Text(AppLocale.t('approve')),
                        )
                      : item.status == 'borrowed'
                          ? OutlinedButton(
                              onPressed: () =>
                                  borrowService.returnBook(item.id, item.bookId),
                              child: Text(AppLocale.t('mark_returned')),
                            )
                          : const Icon(Icons.check_circle, color: Colors.green),
                ),
              );
            },
          );
        },
      ),
    );
  }
}