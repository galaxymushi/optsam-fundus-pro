import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

/// Persists screening history on the device (images + metadata).
class HistoryStore {
  static const _key = 'optsam_history_v1';

  static Future<List<HistoryEntry>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? const [];
    return raw.map(HistoryEntry.decode).whereType<HistoryEntry>().toList();
  }

  static Future<void> save(List<HistoryEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, entries.map((e) => e.encode()).toList());
  }

  /// Copies a picked/captured image into the app documents folder so it
  /// survives cache cleanup, and returns the stored path.
  static Future<String> persistImage(File source) async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/fundus_images');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final target = File('${dir.path}/${DateTime.now().millisecondsSinceEpoch}_${source.uri.pathSegments.last}');
    await source.copy(target.path);
    return target.path;
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    try {
      final docs = await getApplicationDocumentsDirectory();
      final dir = Directory('${docs.path}/fundus_images');
      if (await dir.exists()) await dir.delete(recursive: true);
    } catch (_) {
      // Images may be locked; metadata is cleared regardless.
    }
  }
}
