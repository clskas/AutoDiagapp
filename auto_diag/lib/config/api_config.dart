import 'dart:io';

import 'package:flutter/foundation.dart';

/// API base URL configuration for mobile ↔ backend connectivity.
class ApiConfig {
  ApiConfig._();

  static const storageKey = 'api_base_url';
  static const firstLaunchPromptKey = 'api_url_prompt_shown';

  /// Suggested LAN address for dev (physical device on same Wi‑Fi as backend PC).
  static const suggestedHost = 'http://192.168.1.64:8000';

  static String get factoryDefault {
    if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
      return '$suggestedHost/api/v1';
    }
    return 'http://127.0.0.1:8000/api/v1';
  }

  /// Normalize user input: add scheme, strip trailing slashes, append /api/v1.
  static String normalize(String input) {
    var url = input.trim();
    if (url.isEmpty) return factoryDefault;
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'http://$url';
    }
    while (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    if (!url.endsWith('/api/v1')) {
      url = '$url/api/v1';
    }
    return url;
  }

  /// Host portion for display in settings (without /api/v1).
  static String displayHost(String baseUrl) {
    final normalized = normalize(baseUrl);
    if (normalized.endsWith('/api/v1')) {
      return normalized.substring(0, normalized.length - '/api/v1'.length);
    }
    return normalized;
  }

  /// Root URL for /health (same as display host).
  static String serverRoot(String baseUrl) => displayHost(baseUrl);

  static String healthUrl(String baseUrl) => '${serverRoot(baseUrl)}/health';

  /// Base URL for admin web panel (same host as API, path /admin/).
  static String adminWebUrl(String baseUrl) => serverRoot(baseUrl);
}
