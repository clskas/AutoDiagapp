import 'package:flutter_test/flutter_test.dart';
import 'package:auto_diag/models/dtc_code.dart';

void main() {
  group('DtcCode', () {
    final now = DateTime(2026, 6, 4, 12, 0, 0);

    test('creates from constructor', () {
      final code = DtcCode(
        code: 'P0420',
        title: 'Efficacité catalyseur',
        description: 'Seuil d\'efficacité du catalyseur en dessous du seuil',
        probableCause: 'Catalyseur défaillant ou sonde O2',
        severity: 'o',
        detectedAt: now,
      );
      expect(code.code, 'P0420');
      expect(code.title, 'Efficacité catalyseur');
      expect(code.severity, 'o');
      expect(code.isPending, false);
      expect(code.recommendation, 'Consultez un mécanicien');
    });

    test('toJson and fromJson roundtrip', () {
      final original = DtcCode(
        code: 'P0300',
        title: 'Ratés d\'allumage',
        description: 'Ratés d\'allumage aléatoires',
        probableCause: 'Bougies ou bobine défectueuse',
        severity: 'r',
        isPending: true,
        detectedAt: now,
      );
      final json = original.toJson();
      final restored = DtcCode.fromJson(json);
      expect(restored.code, original.code);
      expect(restored.title, original.title);
      expect(restored.description, original.description);
      expect(restored.probableCause, original.probableCause);
      expect(restored.severity, original.severity);
      expect(restored.isPending, original.isPending);
      expect(restored.detectedAt, original.detectedAt);
    });

    test('commonCodes returns list of codes', () {
      final codes = DtcCode.commonCodes(now);
      expect(codes, isNotEmpty);
      expect(codes.any((c) => c.code == 'P0420'), true);
      expect(codes.any((c) => c.code == 'P0135'), true);
      expect(codes.any((c) => c.code == 'P0171'), true);
    });

    test('common codes have all fields', () {
      for (final code in DtcCode.commonCodes(now)) {
        expect(code.code, isNotEmpty);
        expect(code.title, isNotEmpty);
        expect(code.description, isNotEmpty);
        expect(code.probableCause, isNotEmpty);
        expect(code.recommendation, isNotEmpty);
        expect(code.severity, anyOf('r', 'o'));
      }
    });

    test('pending code has isPending true', () {
      final codes = DtcCode.commonCodes(now);
      final pending = codes.where((c) => c.isPending).toList();
      expect(pending, isNotEmpty);
      expect(pending.first.code, 'P0171');
    });
  });
}
