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

  // Admin: កែប្រែព័ត៌មានសៀវភៅ
  Future<void> updateBook(BookModel book) async {
    await _booksRef.doc(book.id).update(book.toMap());
  }

  // Admin: លុបសៀវភៅ
  Future<void> deleteBook(String bookId) async {
    await _booksRef.doc(bookId).delete();
  }
}