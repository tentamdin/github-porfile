class RepoModel {
  const RepoModel({
    required this.name,
    required this.repoLink,
    this.description,
    this.language,
    this.starCount = 0,
    this.isForked = false,
    this.pushedAt,
  });

  final String name;
  final String repoLink;
  final String? description;
  final String? language;
  final int starCount;
  final bool isForked;

  /// When code was last pushed. Null for a repository that never had a push.
  final DateTime? pushedAt;

  factory RepoModel.fromJson(Map<String, dynamic> json) => RepoModel(
    name: json['name'] as String,
    repoLink: json['html_url'] as String,
    description: _textOrNull(json['description']),
    language: _textOrNull(json['language']),
    starCount: json['stargazers_count'] as int? ?? 0,
    isForked: json['fork'] as bool? ?? false,
    pushedAt: DateTime.tryParse(json['pushed_at'] as String? ?? ''),
  );
}

String? _textOrNull(Object? value) {
  final text = (value as String?)?.trim() ?? '';
  return text.isEmpty ? null : text;
}
