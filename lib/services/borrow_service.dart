import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/borrow_model.dart';

class BorrowService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // និស្សិត: ស្នើសុំខ្ចីសៀវភៅ
  Future<void> requestBorrow({
    required String userId,
    required String userName,
    required String bookId,
    required String bookTitle,
    required String bookCoverUrl,
  }) async {
    // 1. ពិនិត្យមើលសៀវភៅ និងស្តុកជាមុនសិន
    DocumentSnapshot bookSnap = await _db.collection('books').doc(bookId).get();
    if (!bookSnap.exists) {
      throw Exception('រកមិនឃើញសៀវភៅនេះក្នុងប្រព័ន្ធទេ។');
    }

    final bookData = bookSnap.data() as Map<String, dynamic>? ?? {};
    final int availableCopies = (bookData['availableCopies'] ?? 0).toInt();
    if (availableCopies <= 0) {
      throw Exception('សៀវភៅនេះអស់ពីស្តុកហើយ មិនអាចស្នើសុំខ្ចីបានទេ។');
    }

    // 2. ពិនិត្យមើលថាតើនិស្សិតកំពុងខ្ចី ឬស្នើសុំសៀវភៅនេះរួចហើយឬនៅ
    QuerySnapshot existing = await _db
        .collection('borrow_records')
        .where('userId', isEqualTo: userId)
        .get();

    final hasActiveBorrow = existing.docs.any((doc) {
      final data = doc.data() as Map<String, dynamic>? ?? {};
      final status = data['status'];
      return data['bookId'] == bookId &&
          (status == 'pending' || status == 'borrowed');
    });

    if (hasActiveBorrow) {
      throw Exception('អ្នកបានស្នើសុំ ឬកំពុងខ្ចីសៀវភៅនេះរួចហើយ។');
    }

    // 3. បង្កើតសំណើខ្ចីថ្មី
    BorrowModel record = BorrowModel(
      id: '',
      userId: userId,
      userName: userName,
      bookId: bookId,
      bookTitle: bookTitle,
      bookCoverUrl: bookCoverUrl,
      status: 'pending',
      requestDate: DateTime.now(),
    );

    await _db.collection('borrow_records').add(record.toMap());
  }

  // Admin: អនុម័តការខ្ចី និងកាត់ស្តុកសៀវភៅ (ប្រើ Firestore Transaction)
  Future<void> approveBorrow(
    String recordId,
    String bookId, {
    int borrowDays = 7,
  }) async {
    DocumentReference bookRef = _db.collection('books').doc(bookId);
    DocumentReference recordRef = _db.collection('borrow_records').doc(recordId);

    await _db.runTransaction((transaction) async {
      DocumentSnapshot recordSnap = await transaction.get(recordRef);
      if (!recordSnap.exists) {
        throw Exception('រកមិនឃើញសំណើខ្ចីនេះក្នុងប្រព័ន្ធទេ។');
      }

      final recordData = recordSnap.data() as Map<String, dynamic>? ?? {};
      if (recordData['status'] != 'pending') {
        throw Exception('សំណើនេះត្រូវបានដំណើរការរួចហើយ។');
      }

      DocumentSnapshot bookSnap = await transaction.get(bookRef);
      if (!bookSnap.exists) {
        throw Exception('រកមិនឃើញសៀវភៅនេះក្នុងប្រព័ន្ធទេ។');
      }

      final bookData = bookSnap.data() as Map<String, dynamic>? ?? {};
      int available = (bookData['availableCopies'] ?? 0).toInt();
      if (available <= 0) {
        throw Exception('សៀវភៅនេះអស់ពីស្តុកហើយ មិនអាចអនុម័តបានទេ។');
      }

      DateTime now = DateTime.now();
      transaction.update(bookRef, {'availableCopies': available - 1});
      transaction.update(recordRef, {
        'status': 'borrowed',
        'borrowDate': Timestamp.fromDate(now),
        'dueDate': Timestamp.fromDate(now.add(Duration(days: borrowDays))),
      });
    });
  }

  // Admin: បដិសេធសំណើខ្ចីសៀវភៅ
  Future<void> rejectBorrow(String recordId) async {
    DocumentReference recordRef = _db.collection('borrow_records').doc(recordId);

    await _db.runTransaction((transaction) async {
      DocumentSnapshot recordSnap = await transaction.get(recordRef);
      if (!recordSnap.exists) {
        throw Exception('រកមិនឃើញសំណើខ្ចីនេះក្នុងប្រព័ន្ធទេ។');
      }

      final recordData = recordSnap.data() as Map<String, dynamic>? ?? {};
      if (recordData['status'] != 'pending') {
        throw Exception('សំណើនេះត្រូវបានដំណើរការរួចហើយ។');
      }

      transaction.update(recordRef, {'status': 'rejected'});
    });
  }

  // Admin: បញ្ជាក់ការសងសៀវភៅ និងបូកស្តុកចូលវិញ
  Future<void> returnBook(String recordId, String bookId) async {
    DocumentReference bookRef = _db.collection('books').doc(bookId);
    DocumentReference recordRef = _db.collection('borrow_records').doc(recordId);

    await _db.runTransaction((transaction) async {
      DocumentSnapshot recordSnap = await transaction.get(recordRef);
      if (!recordSnap.exists) {
        throw Exception('រកមិនឃើញកំណត់ត្រាខ្ចីនេះក្នុងប្រព័ន្ធទេ។');
      }

      final recordData = recordSnap.data() as Map<String, dynamic>? ?? {};
      if (recordData['status'] != 'borrowed') {
        throw Exception('កំណត់ត្រានេះមិនមែនស្ថានភាពកំពុងខ្ចីទេ។');
      }

      DocumentSnapshot bookSnap = await transaction.get(bookRef);
      if (bookSnap.exists) {
        final bookData = bookSnap.data() as Map<String, dynamic>? ?? {};
        int available = (bookData['availableCopies'] ?? 0).toInt();
        int total = (bookData['totalCopies'] ?? available + 1).toInt();
        int nextAvailable = (available + 1).clamp(0, total);
        transaction.update(bookRef, {'availableCopies': nextAvailable});
      }

      transaction.update(recordRef, {
        'status': 'returned',
        'returnDate': Timestamp.fromDate(DateTime.now()),
      });
    });
  }

  // និស្សិត: មើលប្រវត្តិខ្ចីសៀវភៅផ្ទាល់ខ្លួន
  Stream<List<BorrowModel>> getUserBorrowsStream(String userId) {
    return _db
        .collection('borrow_records')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snap) {
      final records = snap.docs
          .map((doc) => BorrowModel.fromMap(doc.data(), doc.id))
          .toList();
      records.sort((a, b) => b.requestDate.compareTo(a.requestDate));
      return records;
    });
  }

  // Admin: មើលសំណើខ្ចី និងប្រវត្តិខ្ចីទាំងអស់
  Stream<List<BorrowModel>> getAllBorrowsStream() {
    return _db
        .collection('borrow_records')
        .orderBy('requestDate', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => BorrowModel.fromMap(doc.data(), doc.id))
            .toList());
  }
}