import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/book_model.dart';

class BookService {
  final CollectionReference _booksRef =
      FirebaseFirestore.instance.collection('books');

  // ទាញបញ្ជីសៀវភៅទាំងអស់បែប Real-time (សម្រាប់ Home Screen)
  Stream<List<BookModel>> getBooksStream({String? category}) {
    Query query = _booksRef.orderBy('createdAt', descending: true);
    if (category != null && category.isNotEmpty && category != 'All') {
      query = query.where('category', isEqualTo: category);
    }
    return query.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => BookModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    });
  }

  // Admin: បន្ថែមសៀវភៅថ្មី
  Future<void> addBook(BookModel book) async {
    await _booksRef.add(book.toMap());
  }

  static String convertToDirectUrl(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return '';

    // 1. បម្លែង Link GitHub ពីទំព័រវេបសាយ (/blob/) ទៅជា Raw Link ផ្ទាល់
    if (trimmed.contains('github.com/') && trimmed.contains('/blob/')) {
      return trimmed
          .replaceFirst('https://github.com/', 'https://raw.githubusercontent.com/')
          .replaceFirst('/blob/', '/');
    }

    // 2. បម្លែង Link Google Drive ធម្មតា ទៅជា Direct Download Link
    final driveRegex = RegExp(r'/d/([a-zA-Z0-9_-]+)');
    final match = driveRegex.firstMatch(trimmed);
    if (trimmed.contains('drive.google.com') && match != null) {
      final fileId = match.group(1);
      return 'https://drive.google.com/uc?export=download&id=$fileId';
    }

    return trimmed;
  }

  // Admin: កែប្រែព័ត៌មានសៀវភៅ
  Future<void> updateBook(BookModel book) async {
    await _booksRef.doc(book.id).update(book.toMap());
  }

  // Admin: លុបសៀវភៅ
  Future<void> deleteBook(String bookId) async {
    await _booksRef.doc(bookId).delete();
  }
}