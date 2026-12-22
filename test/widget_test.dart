import 'package:flutter_test/flutter_test.dart';
import 'package:nib_library/localization/app_locale.dart';
import 'package:nib_library/models/book_model.dart';
import 'package:nib_library/services/book_service.dart';

void main() {
  group('BookService.convertToDirectUrl', () {
    test('returns empty string for blank input', () {
      expect(BookService.convertToDirectUrl('   '), '');
    });

    test('converts GitHub blob URL to raw URL', () {
      const githubUrl =
          'https://github.com/user/repo/blob/main/books/sample.pdf';
      expect(
        BookService.convertToDirectUrl(githubUrl),
        'https://raw.githubusercontent.com/user/repo/main/books/sample.pdf',
      );
    });

    test('converts Google Drive share URL to direct download URL', () {
      const driveUrl =
          'https://drive.google.com/file/d/1AbCdEf123_45/view?usp=sharing';
      expect(
        BookService.convertToDirectUrl(driveUrl),
        'https://drive.google.com/uc?export=download&id=1AbCdEf123_45',
      );
    });

    test('keeps direct URL unchanged', () {
      const directUrl = 'https://example.com/book.pdf';
      expect(BookService.convertToDirectUrl(directUrl), directUrl);
    });
  });

  group('BookModel', () {
    test('fromMap sets defaults and computes availability', () {
      final book = BookModel.fromMap({'title': 'Flutter Basics'}, 'doc1');
      expect(book.id, 'doc1');
      expect(book.title, 'Flutter Basics');
      expect(book.category, 'General');
      expect(book.totalCopies, 1);
      expect(book.availableCopies, 1);
      expect(book.isAvailable, isTrue);

      final unavailable = BookModel.fromMap(
        {'title': 'Borrowed Out', 'availableCopies': 0, 'totalCopies': 2},
        'doc2',
      );
      expect(unavailable.isAvailable, isFalse);
    });
  });

  group('AppLocale', () {
    test('switches between English and Khmer translations', () {
      AppLocale.setLanguage('en');
      expect(AppLocale.isKhmer, isFalse);
      expect(AppLocale.t('sign_in'), 'Sign In');

      AppLocale.setLanguage('km');
      expect(AppLocale.isKhmer, isTrue);
      expect(AppLocale.t('sign_in'), 'ចូលប្រើប្រាស់');

      AppLocale.setLanguage('en');
    });
  });
}
