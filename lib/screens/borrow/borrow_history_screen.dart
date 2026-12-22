import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../localization/app_locale.dart';
import '../../models/borrow_model.dart';
import '../../services/auth_service.dart';
import '../../services/book_service.dart';
import '../../services/borrow_service.dart';

class BorrowHistoryScreen extends StatefulWidget {
  const BorrowHistoryScreen({super.key});

  @override
  State<BorrowHistoryScreen> createState() => _BorrowHistoryScreenState();
}

class _BorrowHistoryScreenState extends State<BorrowHistoryScreen> {
  static const Color _navyColor = Color(0xFF0B1E59);
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _localizedStatus(String status) {
    switch (status) {
      case 'borrowed':
        return AppLocale.t('status_borrowed');
      case 'returned':
        return AppLocale.t('status_returned');
      case 'rejected':
        return AppLocale.t('status_rejected');
      default:
        return AppLocale.t('status_pending');
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'borrowed':
        return Colors.blue;
      case 'returned':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = AuthService().currentUser?.uid;
    if (uid == null) {
      return Scaffold(
        body: Center(child: Text(AppLocale.t('no_borrow_history'))),
      );
    }

    final isKhmer = AppLocale.isKhmer;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(AppLocale.t('my_borrow_history')),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: Column(
        children: [
          // Navy Pill Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: _navyColor, width: 1.8),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) =>
                    setState(() => _searchQuery = value.trim().toLowerCase()),
                textAlignVertical: TextAlignVertical.center,
                decoration: InputDecoration(
                  hintText: isKhmer
                      ? 'ស្វែងរកសៀវភៅដែលបានខ្ចី...'
                      : AppLocale.t('search_hint'),
                  hintStyle: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 14,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 18),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close, size: 20),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : const Icon(
                          Icons.search,
                          color: Colors.black87,
                          size: 24,
                        ),
                ),
              ),
            ),
          ),

          Expanded(
            child: StreamBuilder<List<BorrowModel>>(
              stream: BorrowService().getUserBorrowsStream(uid),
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
                final records = snapshot.data ?? [];
                if (records.isEmpty) {
                  return Center(child: Text(AppLocale.t('no_borrow_history')));
                }

                final filtered = records.where((item) {
                  if (_searchQuery.isEmpty) return true;
                  final title = item.bookTitle.toLowerCase();
                  final status = item.status.toLowerCase();
                  final localizedStatus = _localizedStatus(item.status).toLowerCase();
                  return title.contains(_searchQuery) ||
                      status.contains(_searchQuery) ||
                      localizedStatus.contains(_searchQuery);
                }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Text(
                      isKhmer
                          ? 'រកមិនឃើញសៀវភៅដែលត្រូវគ្នា'
                          : 'No matching borrow records',
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = filtered[index];
                    final coverUrl =
                        BookService.convertToDirectUrl(item.bookCoverUrl);
                    final subtitleText = item.dueDate != null
                        ? '${AppLocale.t('due_date')}: ${DateFormat('dd MMM yyyy').format(item.dueDate!)}'
                        : '${AppLocale.t('request_date')}: ${DateFormat('dd MMM yyyy').format(item.requestDate)}';

                    return Card(
                      child: ListTile(
                        leading: coverUrl.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: Image.network(
                                  coverUrl,
                                  width: 42,
                                  height: 56,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) =>
                                      const Icon(Icons.book_outlined),
                                ),
                              )
                            : const Icon(Icons.book_outlined),
                        title: Text(
                          item.bookTitle,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(subtitleText),
                        trailing: Chip(
                          label: Text(
                            _localizedStatus(item.status),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                            ),
                          ),
                          backgroundColor: _statusColor(item.status),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}