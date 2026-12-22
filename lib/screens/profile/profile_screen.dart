import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../localization/app_locale.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _authService = AuthService();
  Future<UserModel>? _userDataFuture;

  static const Color _navyColor = Color(0xFF0B1E59);
  static const Color _royalBlue = Color(0xFF1E3A8A);

  @override
  void initState() {
    super.initState();
    final user = _authService.currentUser;
    if (user != null) {
      // រក្សាទុក Future ក្នុង initState() ដើម្បីកុំឱ្យអាន Firestore ដដែលៗ
      _userDataFuture = _authService.getUserData(user.uid);
    }
  }

  String _initials(String name, String email) {
    final source = name.trim().isNotEmpty ? name.trim() : email.trim();
    if (source.isEmpty) return 'NIB';
    final parts = source.split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return source.substring(0, source.length >= 2 ? 2 : 1).toUpperCase();
  }

  Future<void> _copyUid(String uid, bool isKhmer) async {
    await Clipboard.setData(ClipboardData(text: uid));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        content: Text(
          isKhmer ? 'បានចម្លង User ID' : 'User ID copied to clipboard',
        ),
      ),
    );
  }

  Future<void> _confirmSignOut(bool isKhmer) async {
    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocale.t('sign_out')),
        content: Text(
          isKhmer
              ? 'តើអ្នកប្រាកដថាចង់ចាកចេញពីគណនីមែនទេ?'
              : 'Are you sure you want to sign out of NIB Digital Library?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(isKhmer ? 'បោះបង់' : 'Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: _navyColor),
            child: Text(AppLocale.t('sign_out')),
          ),
        ],
      ),
    );

    if (shouldSignOut == true) {
      await _authService.signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;
    final isKhmer = AppLocale.notifier.value.languageCode == 'km';

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        title: Text(
          AppLocale.t('profile'),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: FutureBuilder<UserModel>(
        future: _userDataFuture,
        builder: (context, snapshot) {
          final profile = snapshot.data;
          final fullName = profile?.fullName.isNotEmpty == true
              ? profile!.fullName
              : 'NIB Student';
          final email = profile?.email ?? user?.email ?? 'No email';
          final role = (profile?.role ?? 'student').toUpperCase();
          final uid = user?.uid ?? '-';

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            child: Column(
              children: [
                if (snapshot.hasError)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEE2E2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      isKhmer
                          ? 'មិនអាចទាញព័ត៌មានគណនីបានទេ៖ ${snapshot.error}'
                          : 'Could not load profile: ${snapshot.error}',
                      style: const TextStyle(
                        color: Color(0xFFB91C1C),
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                // Branded Hero Profile Card
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [_navyColor, _royalBlue],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: _navyColor.withValues(alpha: 0.22),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
                  child: Column(
                    children: [
                      Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Container(
                            width: 84,
                            height: 84,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.16),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.5),
                                width: 2,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              _initials(fullName, email),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(5),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: Image.asset(
                              'assets/images/nib_logo.png',
                              width: 20,
                              height: 20,
                              fit: BoxFit.contain,
                              errorBuilder: (_, _, _) => const Icon(
                                Icons.account_balance,
                                size: 16,
                                color: _navyColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        fullName,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.84),
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.28),
                          ),
                        ),
                        child: Text(
                          '${AppLocale.t('role')}: $role',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Account & Library Information Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isKhmer
                            ? 'ព័ត៌មានគណនី និងបណ្ណាល័យ'
                            : 'Account & Library Info',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: _navyColor,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _ProfileInfoRow(
                        icon: Icons.account_balance,
                        label: isKhmer ? 'ស្ថាប័ន' : 'Institute',
                        value: isKhmer
                            ? 'វិទ្យាស្ថានជាតិពាណិជ្ជសាស្ត្រ (NIB)'
                            : 'National Institute of Business (NIB)',
                      ),
                      const Divider(height: 20),
                      _ProfileInfoRow(
                        icon: Icons.verified_user_outlined,
                        label: isKhmer ? 'តួនាទី និងស្ថានភាព' : 'Role & Status',
                        value: isKhmer ? '$role • សកម្ម' : '$role • Active',
                      ),
                      const Divider(height: 20),
                      _ProfileInfoRow(
                        icon: Icons.mail_outline,
                        label: isKhmer ? 'អ៊ីមែល' : 'Email Address',
                        value: email,
                      ),
                      const Divider(height: 20),
                      _ProfileInfoRow(
                        icon: Icons.fingerprint,
                        label: isKhmer ? 'លេខសម្គាល់អ្នកប្រើ' : 'User ID',
                        value: uid,
                        trailing: user == null
                            ? null
                            : IconButton(
                                tooltip: isKhmer ? 'ចម្លង' : 'Copy',
                                visualDensity: VisualDensity.compact,
                                icon: const Icon(
                                  Icons.copy_rounded,
                                  size: 18,
                                  color: _navyColor,
                                ),
                                onPressed: () => _copyUid(uid, isKhmer),
                              ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Sign Out Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton.tonalIcon(
                    onPressed: () => _confirmSignOut(isKhmer),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFFEE2E2),
                      foregroundColor: const Color(0xFFB91C1C),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.logout_rounded),
                    label: Text(
                      AppLocale.t('sign_out'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Widget? trailing;

  const _ProfileInfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: const Color(0xFF0B1E59).withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: const Color(0xFF0B1E59)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF111827),
                ),
              ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}