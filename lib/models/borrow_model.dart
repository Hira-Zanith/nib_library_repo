import 'package:cloud_firestore/cloud_firestore.dart';

class BorrowModel {
  final String id;
  final String userId;
  final String userName;
  final String bookId;
  final String bookTitle;
  final String bookCoverUrl;
  final String status; // 'pending', 'borrowed', 'returned', 'rejected'
  final DateTime requestDate;
  final DateTime? borrowDate;
  final DateTime? dueDate;
  final DateTime? returnDate;

  BorrowModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.bookId,
    required this.bookTitle,
    required this.bookCoverUrl,
    required this.status,
    required this.requestDate,
    this.borrowDate,
    this.dueDate,
    this.returnDate,
  });

  factory BorrowModel.fromMap(Map<String, dynamic> map, String documentId) {
    return BorrowModel(
      id: documentId,
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      bookId: map['bookId'] ?? '',
      bookTitle: map['bookTitle'] ?? '',
      bookCoverUrl: map['bookCoverUrl'] ?? '',
      status: map['status'] ?? 'pending',
      requestDate: (map['requestDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      borrowDate: (map['borrowDate'] as Timestamp?)?.toDate(),
      dueDate: (map['dueDate'] as Timestamp?)?.toDate(),
      returnDate: (map['returnDate'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userName': userName,
      'bookId': bookId,
      'bookTitle': bookTitle,
      'bookCoverUrl': bookCoverUrl,
      'status': status,
      'requestDate': Timestamp.fromDate(requestDate),
      'borrowDate': borrowDate != null ? Timestamp.fromDate(borrowDate!) : null,
      'dueDate': dueDate != null ? Timestamp.fromDate(dueDate!) : null,
      'returnDate': returnDate != null ? Timestamp.fromDate(returnDate!) : null,
    };
  }
}