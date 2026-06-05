import 'dart:convert';
import 'package:flutter/services.dart';

class DtcLookupEntry {
  final String code;
  final String brand;
  final String title;
  final String description;
  final List<String> causes;
  final String recommendation;
  final String severity;
  final double confidence;

  const DtcLookupEntry({
    required this.code,
    required this.brand,
    required this.title,
    required this.description,
    required this.causes,
    required this.recommendation,
    required this.severity,
    required this.confidence,
  });
}

class DtcLookupService {
  static final DtcLookupService instance = DtcLookupService._();
  DtcLookupService._();

  final Map<String, DtcLookupEntry> _byCode = {};
  bool _loaded = false;

  Future<void> load() async {
    if (_loaded) return;
    try {
      final raw = await rootBundle.loadString('assets/data/dtc_seed.json');
      final list = jsonDecode(raw) as List;
      for (final item in list) {
        final m = item as Map<String, dynamic>;
        final code = (m['code'] as String).toUpperCase();
        final entry = DtcLookupEntry(
          code: code,
          brand: m['brand'] as String? ?? '',
          title: m['title'] as String,
          description: m['description'] as String,
          causes: (m['causes'] as List).cast<String>(),
          recommendation: m['recommendation'] as String? ?? 'Consultez un mécanicien',
          severity: m['severity'] as String? ?? 'o',
          confidence: (m['confidence'] as num?)?.toDouble() ?? 0.75,
        );
        _byCode[code] ??= entry;
        _byCode['$code:${entry.brand}'] = entry;
      }
      _loaded = true;
    } catch (_) {
      _loaded = true;
    }
  }

  int get count => _byCode.length;

  DtcLookupEntry? lookup(String code, {String? brand}) {
    final c = code.toUpperCase();
    if (brand != null) {
      final hit = _byCode['$c:$brand'];
      if (hit != null) return hit;
    }
    return _byCode[c];
  }
}
