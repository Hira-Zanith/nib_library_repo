import 'package:cloud_firestore/cloud_firestore.dart';

class CategoryItem {
  final String id;
  final String name;

  CategoryItem({required this.id, required this.name});

  factory CategoryItem.fromMap(Map<String, dynamic> map, String id) {
    return CategoryItem(
      id: id,
      name: (map['name'] ?? '').toString(),
    );
  }
}

class CategoryService {
  final CollectionReference _catRef =
      FirebaseFirestore.instance.collection('categories');

  // ទាញបញ្ជីឈ្មោះប្រភេទសៀវភៅ (សម្រាប់ Home Filter & Dropdown)
  Stream<List<String>> getCategoriesStream() {
    return _catRef.orderBy('name').snapshots().map((snap) {
      return snap.docs
          .map((doc) =>
              (doc.data() as Map<String, dynamic>)['name'] as String? ?? '')
          .where((name) => name.isNotEmpty)
          .toList();
    });
  }

  // ទាញបញ្ជី Category ពេញលេញទាំង id និង name (សម្រាប់ Admin គ្រប់គ្រង/លុប)
  Stream<List<CategoryItem>> getCategoryItemsStream() {
    return _catRef.orderBy('name').snapshots().map((snap) {
      return snap.docs
          .map((doc) => CategoryItem.fromMap(
              doc.data() as Map<String, dynamic>, doc.id))
          .where((item) => item.name.isNotEmpty)
          .toList();
    });
  }

  // Admin: បន្ថែមប្រភេទថ្មី (ការពារឈ្មោះស្ទួន)
  Future<void> addCategory(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw Exception('សូមបញ្ចូលឈ្មោះប្រភេទសៀវភៅ។');
    }
    final existing = await _catRef.where('name', isEqualTo: trimmed).get();
    if (existing.docs.isNotEmpty) {
      throw Exception('ប្រភេទសៀវភៅនេះមានរួចហើយ។');
    }
    await _catRef.add({
      'name': trimmed,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Admin: លុបប្រភេទសៀវភៅ
  Future<void> deleteCategory(String id) async {
    if (id.isEmpty) return;
    await _catRef.doc(id).delete();
  }
}