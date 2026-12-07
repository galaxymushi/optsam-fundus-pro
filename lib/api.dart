import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'models.dart';

/// Optsam Fundus API client.
///
/// Uses the same intelligence/backend as https://optsam-fundus.vercel.app
/// (RetinaAI Pro API), including the required `X-Optsam-Key` header.
class OptsamApi {
  static const String baseUrl = 'https://retinaai-pro-api.onrender.com';
  static const String _apiKey = 'optsam-sec-2026-ea-clinical-ai-7f9a1b8c3d4e';

  static Map<String, String> get _headers => {'X-Optsam-Key': _apiKey};

  /// Returns (ok, version/model info or error text).
  static Future<({bool ok, String detail})> checkHealth() async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/api/health'), headers: _headers)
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
          .get(Uri.parse('$baseUrl/api/model-info'), headers: _headers)
          .timeout(const Duration(seconds: 25));
      if (res.statusCode != 200) return null;
      return jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  static Future<AnalyzeResult> analyzeImage(File file) async {
    final uri = Uri.parse('$baseUrl/api/analyze');
    final request = http.MultipartRequest('POST', uri);
    request.headers.addAll(_headers);
    request.files.add(await http.MultipartFile.fromPath('file', file.path));

    final streamed = await request.send().timeout(const Duration(seconds: 120));
    final body = await streamed.stream.bytesToString();

    Map<String, dynamic> json;
    try {
      json = jsonDecode(body) as Map<String, dynamic>;
    } catch (_) {
      throw Exception('Jibu la server halikueleweka. Tafadhali jaribu tena.');
    }

    if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
      final msg = json['message'] ?? json['detail'] ?? json['error'] ?? 'Hitilafu ya uchambuzi.';
      throw Exception(msg.toString());
    }

    return AnalyzeResult.fromJson(json);
  }
}
