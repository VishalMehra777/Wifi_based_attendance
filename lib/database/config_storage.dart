import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/github_config.dart';

class ConfigStorage {
  static const _key = 'gh_config_v1';

  Future<GitHubConfig?> load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_key);
    if (raw == null) return null;
    try {
      return GitHubConfig.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> save(GitHubConfig c) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_key, jsonEncode(c.toJson()));
  }

  Future<void> clear() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_key);
  }
}
