import 'package:flutter/material.dart';
import '../../localization/app_locale.dart';
import '../../models/book_model.dart';
import '../../navigation/app_navigator.dart';
import '../../services/book_service.dart';
import '../../widgets/book_card.dart';

class CategoryBooksScreen extends StatelessWidget {
  final String category;

  const CategoryBooksScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final bookService = BookService();
    final title = category == 'All' ? AppLocale.t('all_categories') : category;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: StreamBuilder<List<BookModel>>(
        stream: bookService.getBooksStream(category: category),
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

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.58,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: books.length,
            itemBuilder: (context, index) {
              final book = books[index];
              return BookCard(
                book: book,
                onTap: () => AppNavigator.toBookDetail(context, book),
              );
            },
          );
        },
      ),
    );
  }
}
