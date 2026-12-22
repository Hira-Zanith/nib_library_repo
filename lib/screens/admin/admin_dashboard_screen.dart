import 'package:flutter/material.dart';
import '../../localization/app_locale.dart';
import '../../models/book_model.dart';
import '../../models/borrow_model.dart';
import '../../services/book_service.dart';
import '../../services/borrow_service.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  Future<void> _showBookFormDialog(
    BuildContext context,
    BookService bookService, {
    BookModel? existingBook,
  }) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _BookFormDialog(
        bookService: bookService,
        existingBook: existingBook,
      ),
    );
  }

  Future<void> _confirmDeleteBook(
    BuildContext context,
    BookService bookService,
    BookModel book,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('លុបសៀវភៅ'),
        content: Text('តើអ្នកប្រាកដថាចង់លុបសៀវភៅ "${book.title}" មែនទេ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(AppLocale.t('cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('លុប'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await bookService.deleteBook(book.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('បានលុបសៀវភៅដោយជោគជ័យ!')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookService = BookService();
    final borrowService = BorrowService();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(AppLocale.t('admin_panel')),
          bottom: const TabBar(
            tabs: [
              Tab(
                icon: Icon(Icons.assignment_outlined),
                text: 'សំណើខ្ចីសៀវភៅ',
              ),
              Tab(
                icon: Icon(Icons.menu_book_outlined),
                text: 'គ្រប់គ្រងសៀវភៅ',
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showBookFormDialog(context, bookService),
          icon: const Icon(Icons.add),
          label: Text(AppLocale.t('add_book')),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Borrow Requests
            StreamBuilder<List<BorrowModel>>(
              stream: borrowService.getAllBorrowsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Error: ${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                final requests = snapshot.data ?? [];
                if (requests.isEmpty) {
                  return Center(child: Text(AppLocale.t('no_requests')));
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                  itemCount: requests.length,
                  itemBuilder: (context, index) {
                    final item = requests[index];

                    return Card(
                      child: ListTile(
                        title: Text(item.bookTitle),
                        subtitle: Text('${item.userName} • ${item.status}'),
                        trailing: item.status == 'pending'
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: 'បដិសេធ',
                                    icon: Icon(
                                      Icons.close,
                                      color: Colors.red.shade700,
                                    ),
                                    onPressed: () async {
                                      try {
                                        await borrowService.rejectBorrow(
                                          item.id,
                                        );
                                        if (!context.mounted) return;
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'បានបដិសេធសំណើខ្ចីរួចរាល់!',
                                            ),
                                          ),
                                        );
                                      } catch (e) {
                                        if (!context.mounted) return;
                                        final msg = e
                                            .toString()
                                            .replaceFirst('Exception: ', '');
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(content: Text(msg)),
                                        );
                                      }
                                    },
                                  ),
                                  FilledButton(
                                    onPressed: () async {
                                      try {
                                        await borrowService.approveBorrow(
                                          item.id,
                                          item.bookId,
                                        );
                                        if (!context.mounted) return;
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'បានអនុម័តសំណើខ្ចីរួចរាល់!',
                                            ),
                                          ),
                                        );
                                      } catch (e) {
                                        if (!context.mounted) return;
                                        final msg = e
                                            .toString()
                                            .replaceFirst('Exception: ', '');
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(content: Text(msg)),
                                        );
                                      }
                                    },
                                    child: Text(AppLocale.t('approve')),
                                  ),
                                ],
                              )
                            : item.status == 'borrowed'
                                ? OutlinedButton(
                                    onPressed: () async {
                                      try {
                                        await borrowService.returnBook(
                                          item.id,
                                          item.bookId,
                                        );
                                        if (!context.mounted) return;
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'បានកត់ត្រាការសងសៀវភៅរួចរាល់!',
                                            ),
                                          ),
                                        );
                                      } catch (e) {
                                        if (!context.mounted) return;
                                        final msg = e
                                            .toString()
                                            .replaceFirst('Exception: ', '');
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(content: Text(msg)),
                                        );
                                      }
                                    },
                                    child: Text(AppLocale.t('mark_returned')),
                                  )
                                : item.status == 'rejected'
                                    ? Icon(
                                        Icons.cancel,
                                        color: Colors.red.shade700,
                                      )
                                    : const Icon(
                                        Icons.check_circle,
                                        color: Colors.green,
                                      ),
                      ),
                    );
                  },
                );
              },
            ),

            // Tab 2: Books Management (Edit & Delete)
            StreamBuilder<List<BookModel>>(
              stream: bookService.getBooksStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Error: ${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                final books = snapshot.data ?? [];
                if (books.isEmpty) {
                  return Center(child: Text(AppLocale.t('no_books')));
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                  itemCount: books.length,
                  itemBuilder: (context, index) {
                    final book = books[index];
                    return Card(
                      child: ListTile(
                        title: Text(
                          book.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          '${book.category} • ${book.availableCopies}/${book.totalCopies}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'កែប្រែ',
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () => _showBookFormDialog(
                                context,
                                bookService,
                                existingBook: book,
                              ),
                            ),
                            IconButton(
                              tooltip: 'លុប',
                              icon: Icon(
                                Icons.delete_outline,
                                color: Colors.red.shade700,
                              ),
                              onPressed: () => _confirmDeleteBook(
                                context,
                                bookService,
                                book,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _BookFormDialog extends StatefulWidget {
  final BookService bookService;
  final BookModel? existingBook;

  const _BookFormDialog({
    required this.bookService,
    this.existingBook,
  });

  @override
  State<_BookFormDialog> createState() => _BookFormDialogState();
}

class _BookFormDialogState extends State<_BookFormDialog> {
  static const List<String> _categories = [
    'Programming',
    'Networking',
    'Database',
    'Business',
    'General',
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _authorCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _coverCtrl;
  late final TextEditingController _pdfCtrl;
  late final TextEditingController _copiesCtrl;
  late String _selectedCategory;
  bool _isSaving = false;
  String? _errorText;

  bool get _isEditing => widget.existingBook != null;

  @override
  void initState() {
    super.initState();
    final book = widget.existingBook;
    _titleCtrl = TextEditingController(text: book?.title ?? '');
    _authorCtrl = TextEditingController(text: book?.author ?? '');
    _descCtrl = TextEditingController(text: book?.description ?? '');
    _coverCtrl = TextEditingController(text: book?.coverUrl ?? '');
    _pdfCtrl = TextEditingController(text: book?.pdfUrl ?? '');
    _copiesCtrl = TextEditingController(text: '${book?.totalCopies ?? 3}');
    _selectedCategory =
        (book != null && _categories.contains(book.category))
            ? book.category
            : _categories.first;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _authorCtrl.dispose();
    _descCtrl.dispose();
    _coverCtrl.dispose();
    _pdfCtrl.dispose();
    _copiesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
      _errorText = null;
    });

    final totalCopies = int.tryParse(_copiesCtrl.text.trim()) ?? 1;
    final safeTotal = totalCopies > 0 ? totalCopies : 1;

    final existing = widget.existingBook;
    final int nextAvailable;
    if (existing == null) {
      nextAvailable = safeTotal;
    } else {
      final borrowedCount =
          (existing.totalCopies - existing.availableCopies).clamp(0, existing.totalCopies);
      nextAvailable = (safeTotal - borrowedCount).clamp(0, safeTotal);
    }

    final book = BookModel(
      id: existing?.id ?? '',
      title: _titleCtrl.text.trim(),
      author: _authorCtrl.text.trim(),
      category: _selectedCategory,
      description: _descCtrl.text.trim(),
      coverUrl: BookService.convertToDirectUrl(_coverCtrl.text),
      pdfUrl: BookService.convertToDirectUrl(_pdfCtrl.text),
      totalCopies: safeTotal,
      availableCopies: nextAvailable,
      createdAt: existing?.createdAt ?? DateTime.now(),
    );

    try {
      if (_isEditing) {
        await widget.bookService.updateBook(book);
      } else {
        await widget.bookService.addBook(book);
      }
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'បានកែប្រែព័ត៌មានសៀវភៅដោយជោគជ័យ!'
                : 'បានបន្ថែមសៀវភៅថ្មីដោយជោគជ័យ!',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorText = 'Error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'កែប្រែសៀវភៅ' : AppLocale.t('add_new_book')),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleCtrl,
                decoration: InputDecoration(
                  labelText: '${AppLocale.t('title')} *',
                ),
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? 'សូមបញ្ចូលចំណងជើងសៀវភៅ'
                    : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _authorCtrl,
                decoration: InputDecoration(labelText: AppLocale.t('author')),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: InputDecoration(labelText: AppLocale.t('category')),
                items: _categories
                    .map(
                      (cat) => DropdownMenuItem(value: cat, child: Text(cat)),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedCategory = val);
                },
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _copiesCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: AppLocale.t('total_copies'),
                ),
                validator: (val) {
                  final n = int.tryParse((val ?? '').trim());
                  if (n == null || n < 1) {
                    return 'សូមបញ្ចូលចំនួនសៀវភៅ (≥ 1)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _coverCtrl,
                decoration: InputDecoration(
                  labelText: AppLocale.t('cover_url'),
                  hintText: 'https://...',
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _pdfCtrl,
                decoration: InputDecoration(
                  labelText: '${AppLocale.t('pdf_url')} *',
                  hintText: 'GitHub ឬ Google Drive PDF Link',
                ),
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? 'សូមបញ្ចូល PDF Link'
                    : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: AppLocale.t('description'),
                ),
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 12),
                Text(
                  _errorText!,
                  style: TextStyle(color: Colors.red.shade700, fontSize: 12.5),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.pop(context),
          child: Text(AppLocale.t('cancel')),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _submit,
          child: _isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(AppLocale.t('save')),
        ),
      ],
    );
  }
}