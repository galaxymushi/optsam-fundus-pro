import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'models.dart';

/// Optsam Fundus API client.
///
/// The app talks to the Optsam proxy, which holds the `X-Optsam-Key` on the
/// server. The key is never shipped inside the app.
class OptsamApi {
  /// Base URL of the proxy, not the upstream API.
  ///
  /// Set it at build time:
  /// flutter run --dart-define=OPTSAM_PROXY_URL=https://your-proxy.example.com
  ///
  /// The default points at the host machine for the Android emulator.
  static const String baseUrl = String.fromEnvironment(
    'OPTSAM_PROXY_URL',
    defaultValue: 'http://10.0.2.2:8787',
  );

  /// Returns (ok, version/model info or error text).
  static Future<({bool ok, String detail})> checkHealth() async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/api/health'))
          .timeout(const Duration(seconds: 25));
      if (res.statusCode != 200) {
        return (ok: false, detail: 'HTTP ${res.statusCode}');
      }
      final data = jsonDecode(res.body);
      if (data is Map && data['model_loaded'] == true) {
        return (ok: true, detail: 'Modeli iko tayari');
      }
      if (data is Map && data['status']?.toString().toLowerCase() == 'ok') {
        return (ok: true, detail: 'API iko tayari');
      }
      return (ok: true, detail: 'API iko tayari');
    } catch (_) {
      return (ok: false, detail: 'Mtandao au server haipatikani');
    }
  }

  static Future<Map<String, dynamic>?> getModelInfo() async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/api/model-info'))
          .timeout(const Duration(seconds: 25));
      if (res.statusCode != 200) return null;
      return jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  static Future<AnalyzeResult> analyzeImage(File file) async {
    final bytes = await file.readAsBytes();
    final filename = file.path.split(RegExp(r'[\\/]')).last;

    final res = await http
        .post(
          Uri.parse('$baseUrl/api/analyze'),
          headers: {
            'Content-Type': 'application/octet-stream',
            'X-Filename': filename,
          },
          body: bytes,
        )
        .timeout(const Duration(seconds: 120));

    Map<String, dynamic> json;
    try {
      json = jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      throw Exception('Jibu la server halikueleweka. Tafadhali jaribu tena.');
    }

    if (res.statusCode < 200 || res.statusCode >= 300) {
      final msg = json['message'] ?? json['detail'] ?? json['error'] ?? 'Hitilafu ya uchambuzi.';
      throw Exception(msg.toString());
    }

    return AnalyzeResult.fromJson(json);
  }
}
