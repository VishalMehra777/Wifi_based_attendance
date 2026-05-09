class GitHubConfig {
  final String token;
  final String owner;
  final String repo;
  final String branch;
  final String filePath;

  const GitHubConfig({
    required this.token,
    required this.owner,
    required this.repo,
    this.branch = 'main',
    this.filePath = 'tasks.json',
  });

  String get repoUrl => 'https://github.com/$owner/$repo';
  String get fileUrl =>
      'https://github.com/$owner/$repo/blob/$branch/$filePath';

  Map<String, dynamic> toJson() => {
        'token': token,
        'owner': owner,
        'repo': repo,
        'branch': branch,
        'filePath': filePath,
      };

  factory GitHubConfig.fromJson(Map<String, dynamic> j) => GitHubConfig(
        token: j['token'] as String,
        owner: j['owner'] as String,
        repo: j['repo'] as String,
        branch: j['branch'] as String? ?? 'main',
        filePath: j['filePath'] as String? ?? 'tasks.json',
      );

  GitHubConfig copyWith({
    String? token,
    String? owner,
    String? repo,
    String? branch,
    String? filePath,
  }) =>
      GitHubConfig(
        token: token ?? this.token,
        owner: owner ?? this.owner,
        repo: repo ?? this.repo,
        branch: branch ?? this.branch,
        filePath: filePath ?? this.filePath,
      );
}
