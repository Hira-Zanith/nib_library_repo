import 'package:flutter/material.dart';
import '../../localization/app_locale.dart';
import '../../models/book_model.dart';
import '../../navigation/app_navigator.dart';
import '../../navigation/home_drawer.dart';
import '../../services/book_service.dart';
import '../../services/category_service.dart';
import '../../widgets/book_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _bookService = BookService();
  final _categoryService = CategoryService();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String _selectedCategory = 'All';

  static const Color _navyColor = Color(0xFF0B1E59);

  Widget _buildLanguageChip(bool isKhmer) {
    return ActionChip(
      avatar: const Icon(Icons.translate, size: 16),
      label: Text(
        isKhmer ? 'EN' : 'ខ្មែរ',
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
      visualDensity: VisualDensity.compact,
      onPressed: () {
        AppLocale.toggleLanguage();
        setState(() {});
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isKhmer = AppLocale.isKhmer;

    return StreamBuilder<List<String>>(
      stream: _categoryService.getCategoriesStream(),
      builder: (context, catSnapshot) {
        final dynamicCategories = catSnapshot.data ?? [];
        final allCategories = ['All', ...dynamicCategories];

        // ការពារករណី Admin លុប category ដែលកំពុងជ្រើសរើស
        final safeSelectedCategory = allCategories.contains(_selectedCategory)
            ? _selectedCategory
            : 'All';

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: Colors.white,
          endDrawer: HomeDrawer(
            dynamicCategories: dynamicCategories,
            onSelectCategory: (cat) => setState(() => _selectedCategory = cat),
            onLanguageChanged: () => setState(() {}),
          ),
          body: SafeArea(
            child: Column(
              children: [
                // Top Header: NIB Logo + Bilingual Title + Top-Right Language Chip
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 12, 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Image.asset(
                        'assets/images/nib_logo.png',
                        width: 66,
                        height: 66,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.account_balance,
                          size: 56,
                          color: _navyColor,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(top: 2),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                'បណ្ណាល័យអេឡិចត្រូនិចនៃ\nវិទ្យាស្ថានជាតិពាណិជ្ជសាស្ត្រ',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _navyColor,
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.bold,
                                  height: 1.35,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Nib Digital Library',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _navyColor,
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      _buildLanguageChip(isKhmer),
                    ],
                  ),
                ),

                // "ថតឯកសាររបស់ខ្ញុំ" + Hamburger Menu Row
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 12, 6),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () => AppNavigator.toBorrowHistory(context),
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 4,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.favorite_border,
                                color: _navyColor,
                                size: 20,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                isKhmer ? 'ថតឯកសាររបស់ខ្ញុំ' : 'My Folder',
                                style: const TextStyle(
                                  color: Colors.black87,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(
                          Icons.menu,
                          color: Colors.black,
                          size: 28,
                        ),
                        onPressed: () =>
                            _scaffoldKey.currentState?.openEndDrawer(),
                      ),
                    ],
                  ),
                ),

                const Divider(height: 1, thickness: 1),
                const SizedBox(height: 10),

                // Dynamic Category Filter Chips
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: allCategories.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final cat = allCategories[index];
                      final isSelected = safeSelectedCategory == cat;
                      return ChoiceChip(
                        label: Text(
                          cat == 'All' ? AppLocale.t('cat_all') : cat,
                        ),
                        selected: isSelected,
                        onSelected: (_) =>
                            setState(() => _selectedCategory = cat),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),

                // Books Grid
                Expanded(
                  child: StreamBuilder<List<BookModel>>(
                    stream: _bookService.getBooksStream(
                      category: safeSelectedCategory,
                    ),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (snapshot.hasError) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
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
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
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
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}