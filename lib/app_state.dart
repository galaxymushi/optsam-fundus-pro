import 'dart:io';

import 'package:flutter/foundation.dart';

import 'api.dart';
import 'history_store.dart';
import 'models.dart';

/// Shared application state for the Optsam Fundus app.
class AppState extends ChangeNotifier {
  bool? apiReady; // null = checking
  bool isAnalyzing = false;
  String? error;
  AnalyzeResult? latestResult;
  File? latestImage;
  String? latestFileName;
  Duration? lastAnalysisDuration;
  List<HistoryEntry> history = [];

  Future<void> init() async {
    history = await HistoryStore.load();
    notifyListeners();
    await refreshApi();
  }

  Future<void> refreshApi() async {
    apiReady = null;
    notifyListeners();
    final res = await OptsamApi.checkHealth();
    apiReady = res.ok;
    notifyListeners();
  }

  void setImage(File? file) {
    latestImage = file;
    error = null;
    notifyListeners();
  }

  Future<AnalyzeResult?> analyze(File file, String fileName) async {
    final startedAt = DateTime.now();
    isAnalyzing = true;
    error = null;
    notifyListeners();
    try {
      final result = await OptsamApi.analyzeImage(file);
      latestResult = result;
      latestFileName = fileName;
      if (!result.rejected) {
        final persisted = await HistoryStore.persistImage(file);
        final entry = HistoryEntry(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          fileName: fileName,
          imagePath: persisted,
          date: DateTime.now(),
          labelId: result.labelId,
          label: result.label,
          confidence: result.confidence,
        );
        history = [entry, ...history];
        await HistoryStore.save(history);
      }
      return result;
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
      return null;
    } finally {
      lastAnalysisDuration = DateTime.now().difference(startedAt);
      isAnalyzing = false;
      notifyListeners();
    }
  }

  Future<void> clearHistory() async {
    history = [];
    notifyListeners();
    await HistoryStore.clear();
  }
}
