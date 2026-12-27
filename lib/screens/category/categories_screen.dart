import 'package:flutter/material.dart';
import '../../localization/app_locale.dart';
import '../../navigation/app_navigator.dart';
import '../../services/category_service.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  static const Color _navyColor = Color(0xFF0B1E59);
  static const Color _royalBlue = Color(0xFF1E3A8A);

  IconData _iconForCategory(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('program') || lower.contains('code') || lower.contains('it')) {
      return Icons.code_rounded;
    }
    if (lower.contains('network')) return Icons.lan_outlined;
    if (lower.contains('data') || lower.contains('sql')) {
      return Icons.storage_rounded;
    }
    if (lower.contains('business') || lower.contains('account') || lower.contains('finance')) {
      return Icons.business_center_outlined;
    }
    if (lower.contains('math') || lower.contains('stat')) {
      return Icons.calculate_outlined;
    }
    if (lower.contains('english') || lower.contains('lang')) {
      return Icons.translate_rounded;
    }
    return Icons.menu_book_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final categoryService = CategoryService();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        title: Text(
          AppLocale.t('categories_title'),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: StreamBuilder<List<String>>(
        stream: categoryService.getCategoriesStream(),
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

          final categories = ['All', ...(snapshot.data ?? [])];

          if (categories.length == 1) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: _CategoryCard(
                    title: AppLocale.t('all_categories'),
                    icon: Icons.library_books_rounded,
                    isHighlighted: true,
                    onTap: () => AppNavigator.toCategoryBooks(context, 'All'),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: Text(AppLocale.t('no_categories')),
                  ),
                ),
              ],
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.2,
            ),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final cat = categories[index];
              final isAll = cat == 'All';
              return _CategoryCard(
                title: isAll ? AppLocale.t('all_categories') : cat,
                icon: isAll
                    ? Icons.library_books_rounded
                    : _iconForCategory(cat),
                isHighlighted: isAll,
                onTap: () => AppNavigator.toCategoryBooks(context, cat),
              );
            },
          );
        },
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isHighlighted;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.title,
    required this.icon,
    required this.onTap,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    const navyColor = CategoriesScreen._navyColor;
    const royalBlue = CategoriesScreen._royalBlue;

    return Material(
      color: isHighlighted ? navyColor : Colors.white,
      borderRadius: BorderRadius.circular(18),
      elevation: isHighlighted ? 3 : 1,
      shadowColor: navyColor.withValues(alpha: 0.16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: isHighlighted
                ? null
                : Border.all(color: const Color(0xFFE5E7EB)),
            gradient: isHighlighted
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [navyColor, royalBlue],
                  )
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: isHighlighted
                      ? Colors.white.withValues(alpha: 0.18)
                      : navyColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: isHighlighted ? Colors.white : navyColor,
                  size: 24,
                ),
              ),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: isHighlighted ? Colors.white : const Color(0xFF111827),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
