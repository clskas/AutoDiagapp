import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import '../services/translation_service.dart';

class TranslationProvider extends ChangeNotifier {
  late TranslationService _service;

  TranslationProvider([String? persistedLocale]) {
    final locale = persistedLocale ?? _detectLocale();
    _service = TranslationService(locale);
  }

  AppStrings get strings => _service.strings;

  String tr(String key, [Map<String, String>? params]) => _service.strings.tr(key, params);

  String get currentLocale => _service.strings.locale;

  static String _detectLocale() {
    try {
      final locale = Platform.localeName;
      return locale.startsWith('fr') ? 'fr' : 'en';
    } catch (_) {
      return 'en';
    }
  }

  void setLocale(String locale) {
    _service.setLocale(locale);
    notifyListeners();
  }
}
