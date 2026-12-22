import 'package:flutter/material.dart';

class AppLocale {
  AppLocale._();

  static final ValueNotifier<Locale> notifier = ValueNotifier<Locale>(
    const Locale('en'),
  );

  static bool get isKhmer => notifier.value.languageCode == 'km';

  static void toggleLanguage() {
    notifier.value = isKhmer ? const Locale('en') : const Locale('km');
  }

  static void setLanguage(String code) {
    if (code == 'km' || code == 'en') {
      notifier.value = Locale(code);
    }
  }

  static String t(String key) {
    final map = isKhmer ? _km : _en;
    return map[key] ?? _en[key] ?? key;
  }

  static const Map<String, String> _en = {
    'app_title': 'NIB Digital Library',
    'login_subtitle': 'Sign in to read e-books and borrow library books',
    'email_label': 'Student / Admin Email',
    'password_label': 'Password',
    'valid_email': 'Enter a valid email',
    'min_password': 'Minimum 6 characters',
    'sign_in': 'Sign In',
    'register_prompt': "Don't have an account? Register",
    'create_account': 'Create Student Account',
    'full_name': 'Full Name',
    'required_field': 'Required',
    'register': 'Register',
    'nav_library': 'Library',
    'nav_admin': 'Admin',
    'nav_borrows': 'My Borrows',
    'nav_profile': 'Profile',
    'search_hint': 'Search by title or author...',
    'cat_all': 'All',
    'cat_programming': 'Programming',
    'cat_networking': 'Networking',
    'cat_database': 'Database',
    'cat_business': 'Business',
    'cat_general': 'General',
    'no_books': 'No books found in library.',
    'no_matching_books': 'No matching books found.',
    'available': 'Available',
    'out_of_stock': 'Out of Stock',
    'book_details': 'Book Details',
    'by_author': 'By',
    'description': 'Description',
    'no_description': 'No description provided for this book.',
    'read_ebook': 'Read E-Book',
    'borrow_book': 'Borrow Book',
    'requesting': 'Requesting...',
    'borrow_submitted': 'Borrow request submitted! Waiting for librarian approval.',
    'my_borrow_history': 'My Borrow History',
    'no_borrow_history': 'No borrow history yet.',
    'request_date': 'Requested',
    'due_date': 'Due Date',
    'status_pending': 'PENDING',
    'status_borrowed': 'BORROWED',
    'status_returned': 'RETURNED',
    'status_rejected': 'REJECTED',
    'admin_panel': 'Librarian Admin Panel',
    'add_book': 'Add Book',
    'add_new_book': 'Add New Book',
    'title': 'Title',
    'author': 'Author',
    'category': 'Category',
    'total_copies': 'Total Copies',
    'cover_url': 'Cover Image URL',
    'pdf_url': 'PDF E-Book URL',
    'cancel': 'Cancel',
    'save': 'Save',
    'no_requests': 'No borrow requests.',
    'approve': 'Approve',
    'mark_returned': 'Mark Returned',
    'profile': 'Profile',
    'role': 'Role',
    'language': 'Language',
    'sign_out': 'Sign Out',
  };

  static const Map<String, String> _km = {
    'app_title': 'បណ្ណាល័យឌីជីថល NIB',
    'login_subtitle': 'ចូលគណនីដើម្បីអានសៀវភៅ PDF និងខ្ចីសៀវភៅបណ្ណាល័យ',
    'email_label': 'អ៊ីមែលនិស្សិត / បណ្ណារក្ស',
    'password_label': 'ពាក្យសម្ងាត់',
    'valid_email': 'សូមបញ្ចូលអ៊ីមែលឱ្យបានត្រឹមត្រូវ',
    'min_password': 'ពាក្យសម្ងាត់ត្រូវមានយ៉ាងតិច ៦ តួអក្សរ',
    'sign_in': 'ចូលប្រើប្រាស់',
    'register_prompt': 'មិនទាន់មានគណនី? ចុះឈ្មោះ',
    'create_account': 'បង្កើតគណនីនិស្សិតថ្មី',
    'full_name': 'ឈ្មោះពេញ',
    'required_field': 'ទាមទារឱ្យបំពេញ',
    'register': 'ចុះឈ្មោះ',
    'nav_library': 'បណ្ណាល័យ',
    'nav_admin': 'គ្រប់គ្រង',
    'nav_borrows': 'ការខ្ចីរបស់ខ្ញុំ',
    'nav_profile': 'គណនី',
    'search_hint': 'ស្វែងរកតាមចំណងជើង ឬអ្នកនិពន្ធ...',
    'cat_all': 'ទាំងអស់',
    'cat_programming': 'សរសេរកម្មវិធី',
    'cat_networking': 'បណ្តាញកុំព្យូទ័រ',
    'cat_database': 'មូលដ្ឋានទិន្នន័យ',
    'cat_business': 'ពាណិជ្ជកម្ម',
    'cat_general': 'ទូទៅ',
    'no_books': 'មិនទាន់មានសៀវភៅក្នុងបណ្ណាល័យនៅឡើយទេ។',
    'no_matching_books': 'រកមិនឃើញសៀវភៅដែលត្រូវគ្នាទេ។',
    'available': 'មានសៀវភៅ',
    'out_of_stock': 'អស់ស្តុក',
    'book_details': 'ព័ត៌មានលម្អិតសៀវភៅ',
    'by_author': 'និពន្ធដោយ',
    'description': 'ការពិពណ៌នា',
    'no_description': 'មិនមានការពិពណ៌នាសម្រាប់សៀវភៅនេះទេ។',
    'read_ebook': 'អានសៀវភៅ PDF',
    'borrow_book': 'ខ្ចីសៀវភៅ',
    'requesting': 'កំពុងស្នើសុំ...',
    'borrow_submitted': 'បានផ្ញើសំណើខ្ចីសៀវភៅ! សូមរង់ចាំការអនុម័តពីបណ្ណារក្ស។',
    'my_borrow_history': 'ប្រវត្តិនៃការខ្ចីរបស់ខ្ញុំ',
    'no_borrow_history': 'មិនទាន់មានប្រវត្តិខ្ចីសៀវភៅនៅឡើយទេ។',
    'request_date': 'ថ្ងៃស្នើសុំ',
    'due_date': 'ថ្ងៃកំណត់ត្រូវសង',
    'status_pending': 'កំពុងរង់ចាំ',
    'status_borrowed': 'កំពុងខ្ចី',
    'status_returned': 'បានសងរួច',
    'status_rejected': 'បានបដិសេធ',
    'admin_panel': 'ផ្ទាំងគ្រប់គ្រងបណ្ណារក្ស',
    'add_book': 'បន្ថែមសៀវភៅ',
    'add_new_book': 'បញ្ចូលសៀវភៅថ្មី',
    'title': 'ចំណងជើងសៀវភៅ',
    'author': 'ឈ្មោះអ្នកនិពន្ធ',
    'category': 'ប្រភេទសៀវភៅ',
    'total_copies': 'ចំនួនសៀវភៅសរុប',
    'cover_url': 'តំណភ្ជាប់រូបភាពក្របសៀវភៅ (URL)',
    'pdf_url': 'តំណភ្ជាប់ឯកសារ PDF (URL)',
    'cancel': 'បោះបង់',
    'save': 'រក្សាទុក',
    'no_requests': 'មិនមានសំណើខ្ចីសៀវភៅទេ។',
    'approve': 'អនុម័ត',
    'mark_returned': 'បញ្ជាក់ការសង',
    'profile': 'ព័ត៌មានគណនី',
    'role': 'តួនាទី',
    'language': 'ភាសា',
    'sign_out': 'ចាកចេញ',
  };
}