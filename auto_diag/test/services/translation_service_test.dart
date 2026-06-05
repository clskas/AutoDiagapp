import 'package:flutter_test/flutter_test.dart';
import '../../lib/services/translation_service.dart';

void main() {
  group('TranslationService', () {
    test('defaults to English', () {
      final svc = TranslationService('de');
      expect(svc.strings.locale, 'en');
    });

    test('loads French locale', () {
      final svc = TranslationService('fr');
      expect(svc.strings.locale, 'fr');
    });

    test('tr returns key for unknown key', () {
      final svc = TranslationService('en');
      expect(svc.strings.tr('nonexistent.key'), 'nonexistent.key');
    });

    test('tr returns translated value for known key', () {
      final svc = TranslationService('en');
      expect(svc.strings.tr('app.title'), 'AutoDiag');
    });

    test('tr returns French value', () {
      final svc = TranslationService('fr');
      expect(svc.strings.tr('nav.home'), 'Accueil');
    });

    test('tr substitutes params', () {
      final svc = TranslationService('en');
      final result = svc.strings.tr('predictive.days', {'days': '7'});
      expect(result, 'Estimated next failure in 7 days');
    });

    test('setLocale changes locale', () {
      final svc = TranslationService('en');
      expect(svc.strings.tr('nav.home'), 'Home');
      svc.setLocale('fr');
      expect(svc.strings.tr('nav.home'), 'Accueil');
    });

    test('setLocale notifies listeners', () {
      final svc = TranslationService('en');
      int notified = 0;
      svc.addListener(() => notified++);
      svc.setLocale('fr');
      expect(notified, 1);
    });

    test('all English keys are non-empty', () {
      final svc = TranslationService('en');
      final keys = [
        'app.title', 'app.tagline', 'nav.home', 'nav.live', 'nav.dtc',
        'nav.health', 'nav.fleet', 'status.connected', 'status.disconnected',
        'status.connecting', 'home.title', 'home.health_score', 'home.temperature',
        'home.battery', 'home.dtc_active', 'home.no_dtc', 'home.recent_activity',
        'home.predictive_ia', 'live.title', 'live.subtitle', 'live.start',
        'live.stop', 'live.advanced', 'live.mechanic_mode', 'dtc.title',
        'dtc.active', 'dtc.no_codes', 'health.title', 'health.score',
        'predictive.title', 'predictive.low_risk', 'community.title',
        'garage.title', 'settings.title', 'settings.language',
      ];
      for (final k in keys) {
        expect(svc.strings.tr(k), isNot(k), reason: 'Key $k should be translated');
      }
    });

    test('all French keys are non-empty', () {
      final svc = TranslationService('fr');
      final keys = [
        'app.title', 'nav.home', 'nav.live', 'nav.dtc', 'nav.health',
        'nav.fleet', 'status.connected', 'status.disconnected', 'home.title',
        'live.title', 'dtc.title', 'health.title', 'predictive.title',
        'community.title', 'garage.title', 'settings.title', 'settings.language',
      ];
      for (final k in keys) {
        expect(svc.strings.tr(k), isNot(k), reason: 'Key $k should be translated in FR');
      }
    });

  });
}
