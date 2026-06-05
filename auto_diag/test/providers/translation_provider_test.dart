import 'package:flutter_test/flutter_test.dart';
import '../../lib/providers/translation_provider.dart';

void main() {
  group('TranslationProvider', () {
    test('default locale is en when no persisted locale', () {
      final tp = TranslationProvider();
      expect(tp.currentLocale, 'en');
    });

    test('uses persisted locale when provided', () {
      final tp = TranslationProvider('fr');
      expect(tp.currentLocale, 'fr');
    });

    test('tr returns English by default', () {
      final tp = TranslationProvider();
      expect(tp.tr('nav.home'), 'Home');
    });

    test('setLocale changes language', () {
      final tp = TranslationProvider();
      expect(tp.tr('nav.home'), 'Home');
      tp.setLocale('fr');
      expect(tp.tr('nav.home'), 'Accueil');
    });

    test('setLocale notifies listeners', () {
      final tp = TranslationProvider();
      int notified = 0;
      tp.addListener(() => notified++);
      tp.setLocale('fr');
      expect(notified, 1);
    });

    test('setLocale to same locale does notify', () {
      final tp = TranslationProvider('fr');
      int notified = 0;
      tp.addListener(() => notified++);
      tp.setLocale('fr');
      expect(notified, 1);
    });
  });
}
