import 'package:flutter/foundation.dart';

class ApiConfig {
  const ApiConfig._();

  static String get baseUrl {
    const fromDefine = String.fromEnvironment('API_BASE_URL');
    if (fromDefine.isNotEmpty) {
      return fromDefine;
    }
    if (kIsWeb) {
      return 'http://localhost:8080';
    }
    return defaultTargetPlatform == TargetPlatform.android
        ? 'http://10.0.2.2:8080'
        : 'http://127.0.0.1:8080';
  }

  /// Преобразует относительный путь (/uploads/...) в полный URL API.
  static String resolveImageUrl(String? url) {
    final raw = (url ?? '').trim();
    if (raw.isEmpty) {
      return '';
    }
    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      return raw;
    }
    final normalized = raw.startsWith('/') ? raw : '/$raw';
    return '${baseUrl.replaceAll(RegExp(r'/$'), '')}$normalized';
  }
}
