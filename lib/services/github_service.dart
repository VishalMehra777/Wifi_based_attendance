import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/github_config.dart';


class GhResult<T> {
  final T? data;
  final String? error;
  bool get ok => error == null;

  const GhResult.success(this.data) : error = null;
  const GhResult.fail(this.error) : data = null;
}

class GitHubService {
  static const _base = 'https://api.github.com';
  final GitHubConfig config;

  GitHubService(this.config);

  Map<String, String> get _headers => {
        'Authorization': 'token ${config.token}',
        'Accept': 'application/vnd.github.v3+json',
        'Content-Type': 'application/json',
      };

  String get _fileUrl =>
      '$_base/repos/${config.owner}/${config.repo}/contents/${config.filePath}';

  // ── Validate repo access ─────────────────────────────────────────────────

  Future<GhResult<String>> validateRepo() async {
    try {
      final res = await http
          .get(
            Uri.parse('$_base/repos/${config.owner}/${config.repo}'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 10));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final desc = data['description'] as String? ?? '';
        return GhResult.success(desc);
      }
      if (res.statusCode == 401) {
        return const GhResult.fail('Invalid token — check your PAT.');
      }
      if (res.statusCode == 404) {
        return const GhResult.fail(
            'Repository not found — check owner & repo name.');
      }
      return GhResult.fail('GitHub error ${res.statusCode}');
    } catch (e) {
      return GhResult.fail('Network error: $e');
    }
  }


  // ── Get current file SHA (required for updates) ──────────────────────────

  Future<String?> _sha(String path) async {      
    try {
      final url = '$_base/repos/${config.owner}/${config.repo}/contents/$path?ref=${config.branch}';
      final res = await http.get(
        Uri.parse(url),
        headers: _headers,
      );
      if (res.statusCode == 200) {
        return (jsonDecode(res.body) as Map<String, dynamic>)['sha'] as String?;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  // ── Generic JSON Upload ──────────────────────────────────────────────────

  Future<GhResult<void>> uploadJSON(String path, dynamic data, String message) async {
    try {
      final sha = await _sha(path);
      final content = base64.encode(utf8.encode(jsonEncode(data)));

      final body = <String, dynamic>{
        'message': message,
        'content': content,
        'branch': config.branch,
        if (sha != null) 'sha': sha,
      };

      final url = '$_base/repos/${config.owner}/${config.repo}/contents/$path';
      final res = await http
          .put(
            Uri.parse(url),
            headers: _headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));

      if (res.statusCode == 200 || res.statusCode == 201) {
        return const GhResult.success(null);
      }

      final err = jsonDecode(res.body) as Map<String, dynamic>;
      return GhResult.fail('Upload failed: ${err['message']}');
    } catch (e) {
      return GhResult.fail('Upload error: $e');
    }
  }

  // ── Generic JSON Download ────────────────────────────────────────────────

  Future<GhResult<dynamic>> downloadJSON(String path) async {
    try {
      final url = '$_base/repos/${config.owner}/${config.repo}/contents/$path?ref=${config.branch}';
      final res = await http
          .get(
            Uri.parse(url),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 15));

      if (res.statusCode == 404) return const GhResult.fail('File not found on GitHub.');

      if (res.statusCode != 200) {
        return GhResult.fail('Fetch error ${res.statusCode}');
      }

      final meta = jsonDecode(res.body) as Map<String, dynamic>;
      final raw = utf8.decode(
        base64.decode((meta['content'] as String).replaceAll('\n', '')),
      );
      return GhResult.success(jsonDecode(raw));
    } catch (e) {
      return GhResult.fail('Download error: $e');
    }
  }

  // ── Commit history ───────────────────────────────────────────────────────

  Future<GhResult<List<Map<String, dynamic>>>> fetchCommits({int n = 15}) async {
    try {
      final url = '$_base/repos/${config.owner}/${config.repo}/commits?per_page=$n&sha=${config.branch}';
      final res = await http
          .get(Uri.parse(url), headers: _headers)
          .timeout(const Duration(seconds: 15));
      if (res.statusCode == 200) {
        return GhResult.success(
            (jsonDecode(res.body) as List).cast<Map<String, dynamic>>());
      }
      return GhResult.fail('Commits error ${res.statusCode}');
    } catch (e) {
      return GhResult.fail('$e');
    }
  }
}
