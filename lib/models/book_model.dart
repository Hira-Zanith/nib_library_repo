import 'package:cloud_firestore/cloud_firestore.dart';

class BookModel {
  final String id;
  final String title;
  final String author;
  final String category;
  final String description;
  final String coverUrl;
  final String pdfUrl;
  final int totalCopies;
  final int availableCopies;
  final DateTime createdAt;

  BookModel({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.description,
    required this.coverUrl,
    required this.pdfUrl,
    required this.totalCopies,
    required this.availableCopies,
    required this.createdAt,
  });

  bool get isAvailable => availableCopies > 0;

  factory BookModel.fromMap(Map<String, dynamic> map, String documentId) {
    return BookModel(
      id: documentId,
      title: map['title'] ?? '',
      author: map['author'] ?? '',
      category: map['category'] ?? 'General',
      description: map['description'] ?? '',
      coverUrl: map['coverUrl'] ?? '',
      pdfUrl: map['pdfUrl'] ?? '',
      totalCopies: (map['totalCopies'] ?? 1).toInt(),
      availableCopies: (map['availableCopies'] ?? 1).toInt(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'author': author,
      'category': category,
      'description': description,
      'coverUrl': coverUrl,
      'pdfUrl': pdfUrl,
      'totalCopies': totalCopies,
      'availableCopies': availableCopies,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}