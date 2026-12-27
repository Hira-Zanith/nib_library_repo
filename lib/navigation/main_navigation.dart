import 'package:flutter/material.dart';
import '../localization/app_locale.dart';
import '../models/user_model.dart';
import '../screens/admin/admin_dashboard_screen.dart';
import '../screens/borrow/borrow_history_screen.dart';
import '../screens/category/categories_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../services/auth_service.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  final _authService = AuthService();
  int _currentIndex = 0;
  Future<UserModel>? _userDataFuture;

  @override
  void initState() {
    super.initState();
    final currentUser = _authService.currentUser;
    if (currentUser != null) {
      // ហៅ Firestore តែម្តងគត់ពេលបើក Screen ដំបូង
      _userDataFuture = _authService.getUserData(currentUser.uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = _authService.currentUser;
    if (currentUser == null) {
      return const HomeScreen();
    }

    return FutureBuilder<UserModel>(
      future: _userDataFuture,
      builder: (context, snapshot) {
        final bool isAdmin = snapshot.data?.role == 'admin';

        final screens = [
          const HomeScreen(),
          const CategoriesScreen(),
          isAdmin ? const AdminDashboardScreen() : const BorrowHistoryScreen(),
          const ProfileScreen(),
        ];

        final safeIndex = _currentIndex.clamp(0, screens.length - 1);

        return Scaffold(
          body: screens[safeIndex],
          bottomNavigationBar: NavigationBar(
            selectedIndex: safeIndex,
            onDestinationSelected: (index) =>
                setState(() => _currentIndex = index),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.menu_book_outlined),
                selectedIcon: const Icon(Icons.menu_book),
                label: AppLocale.t('nav_library'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.category_outlined),
                selectedIcon: const Icon(Icons.category),
                label: AppLocale.t('nav_categories'),
              ),
              NavigationDestination(
                icon: Icon(
                  isAdmin ? Icons.admin_panel_settings_outlined : Icons.history,
                ),
                selectedIcon: Icon(
                  isAdmin ? Icons.admin_panel_settings : Icons.history,
                ),
                label: isAdmin
                    ? AppLocale.t('nav_admin')
                    : AppLocale.t('nav_borrows'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.person_outline),
                selectedIcon: const Icon(Icons.person),
                label: AppLocale.t('nav_profile'),
              ),
            ],
          ),
        );
      },
    );
  }
}
