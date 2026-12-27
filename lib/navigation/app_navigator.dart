import 'package:flutter/material.dart';
import '../models/book_model.dart';
import '../screens/auth/register_screen.dart';
import '../screens/borrow/borrow_history_screen.dart';
import '../screens/category/category_books_screen.dart';
import '../screens/home/book_detail_screen.dart';
import '../screens/home/pdf_reader_screen.dart';

/// Centralized navigation helpers for the entire app.
class AppNavigator {
  AppNavigator._();

  static Future<void> toRegister(BuildContext context) {
    return Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RegisterScreen()),
    );
  }

  static Future<void> toBorrowHistory(BuildContext context) {
    return Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const BorrowHistoryScreen()),
    );
  }

  static Future<void> toBookDetail(BuildContext context, BookModel book) {
    return Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => BookDetailScreen(book: book)),
    );
  }

  static Future<void> toPdfReader(
    BuildContext context, {
    required String title,
    required String pdfUrl,
  }) {
    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PdfReaderScreen(title: title, pdfUrl: pdfUrl),
      ),
    );
  }

  static Future<void> toCategoryBooks(BuildContext context, String category) {
    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryBooksScreen(category: category),
      ),
    );
  }

  static void pop<T>(BuildContext context, [T? result]) {
    Navigator.pop<T>(context, result);
  }
}
