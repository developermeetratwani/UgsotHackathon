import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/study_models.dart';
import 'sample_data.dart';

/// Local browser/device persistence layer using SharedPreferences (localStorage on Web).
class StorageService {
  static const String _dataKey = 'studysprint_workspace_v1';
  static const String _initKey = 'studysprint_initialized_v1';
  static const String _workspaceIdKey = 'studysprint_ws_id_v1';
  static const String _apiUrlKey = 'studysprint_api_url_v1';

  Future<String> getOrCreateWorkspaceId() async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getString(_workspaceIdKey);
    if (existing != null && existing.length >= 8) {
      return existing;
    }
    final rng = Random.secure();
    final suffix = List<int>.generate(12, (_) => rng.nextInt(16))
        .map((n) => n.toRadixString(16))
        .join();
    final generated = 'ss_$suffix';
    await prefs.setString(_workspaceIdKey, generated);
    return generated;
  }

  Future<void> saveWorkspaceId(String workspaceId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_workspaceIdKey, workspaceId.trim());
  }

  Future<String> getApiBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_apiUrlKey) ?? '';
  }

  Future<void> setApiBaseUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_apiUrlKey, url.trim());
  }

  Future<WorkspaceData> loadWorkspace({String? todayIso}) async {
    final prefs = await SharedPreferences.getInstance();
    final initialized = prefs.getBool(_initKey) ?? false;
    final raw = prefs.getString(_dataKey);

    if (!initialized || raw == null) {
      final sample = SampleData.createRiyaSample(todayIso: todayIso);
      await saveWorkspace(sample);
      return sample;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return WorkspaceData.fromJson(decoded);
      }
    } catch (_) {}

    final fallback = SampleData.createRiyaSample(todayIso: todayIso);
    await saveWorkspace(fallback);
    return fallback;
  }

  Future<void> saveWorkspace(WorkspaceData data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_initKey, true);
    await prefs.setString(_dataKey, jsonEncode(data.toJson()));
  }
}
