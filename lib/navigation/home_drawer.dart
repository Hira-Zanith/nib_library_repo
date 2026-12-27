import 'package:flutter/material.dart';
import '../localization/app_locale.dart';
import 'app_navigator.dart';

class HomeDrawer extends StatefulWidget {
  final List<String> dynamicCategories;
  final ValueChanged<String> onSelectCategory;
  final VoidCallback onLanguageChanged;

  const HomeDrawer({
    super.key,
    required this.dynamicCategories,
    required this.onSelectCategory,
    required this.onLanguageChanged,
  });

  @override
  State<HomeDrawer> createState() => _HomeDrawerState();
}

class _HomeDrawerState extends State<HomeDrawer> {
  static const Color _navyColor = Color(0xFF0B1E59);
  bool _isAboutExpanded = false;

  void _selectCategory(String category) {
    widget.onSelectCategory(category);
    AppNavigator.pop(context);
  }

  Widget _buildMenuRow({
    required String title,
    required VoidCallback onTap,
    Widget? trailing,
    double horizontalPadding = 20,
    double verticalPadding = 15,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: verticalPadding,
        ),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: Colors.grey.shade200, width: 1),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.black87,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isKhmer = AppLocale.isKhmer;

    return Drawer(
      width: 300,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(color: Colors.grey.shade200, width: 1),
                ),
              ),
              child: Row(
                children: [
                  Image.asset(
                    'assets/images/nib_logo.png',
                    width: 44,
                    height: 44,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.account_balance,
                      size: 38,
                      color: _navyColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'បណ្ណាល័យអេឡិចត្រូនិចនៃ\nវិទ្យាស្ថានជាតិពាណិជ្ជសាស្ត្រ',
                          style: TextStyle(
                            color: _navyColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            height: 1.3,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Nib Digital Library',
                          style: TextStyle(
                            color: _navyColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _buildMenuRow(
                    title: 'អំពីគេហទំព័រ',
                    trailing: Icon(
                      _isAboutExpanded
                          ? Icons.arrow_drop_up
                          : Icons.arrow_drop_down,
                      color: Colors.black87,
                      size: 22,
                    ),
                    onTap: () {
                      setState(() => _isAboutExpanded = !_isAboutExpanded);
                    },
                  ),
                  if (_isAboutExpanded) ...[
                    _buildMenuRow(
                      title: 'ការខ្ចីសៀវភៅ',
                      horizontalPadding: 32,
                      verticalPadding: 13,
                      onTap: () {
                        AppNavigator.pop(context);
                        AppNavigator.toBorrowHistory(context);
                      },
                    ),
                    _buildMenuRow(
                      title: 'ថតឯកសាររបស់ខ្ញុំ',
                      horizontalPadding: 32,
                      verticalPadding: 13,
                      onTap: () {
                        AppNavigator.pop(context);
                        AppNavigator.toBorrowHistory(context);
                      },
                    ),
                    _buildMenuRow(
                      title:
                          isKhmer ? 'ប្តូរទៅភាសាអង់គ្លេស' : 'ប្តូរទៅភាសាខ្មែរ',
                      horizontalPadding: 32,
                      verticalPadding: 13,
                      onTap: () {
                        AppLocale.toggleLanguage();
                        widget.onLanguageChanged();
                        AppNavigator.pop(context);
                      },
                    ),
                  ],
                  _buildMenuRow(
                    title: 'ការខ្ចីសៀវភៅ',
                    onTap: () {
                      AppNavigator.pop(context);
                      AppNavigator.toBorrowHistory(context);
                    },
                  ),
                  _buildMenuRow(
                    title: 'សៀវភៅអេឡិចត្រូនិច (ទាំងអស់)',
                    onTap: () => _selectCategory('All'),
                  ),
                  ...widget.dynamicCategories.map(
                    (cat) => _buildMenuRow(
                      title: cat,
                      onTap: () => _selectCategory(cat),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
