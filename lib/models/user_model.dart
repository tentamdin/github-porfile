class UserModel {
  const UserModel({
    required this.userName,
    required this.userLink,
    this.name,
    this.avatarUrl,
    this.bio,
    this.location,
    this.joinedDate,
    this.repos = 0,
    this.followers = 0,
    this.following = 0,
  });

  final String userName;
  final String userLink;
  final String? name;
  final String? avatarUrl;
  final String? bio;
  final String? location;
  final DateTime? joinedDate;
  final int repos;
  final int followers;
  final int following;

  /// The person's name, or their username when they have not set one.
  String get displayName => name ?? userName;

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    userName: json['login'] as String,
    userLink: json['html_url'] as String,
    name: _textOrNull(json['name']),
    avatarUrl: _textOrNull(json['avatar_url']),
    bio: _textOrNull(json['bio']),
    location: _textOrNull(json['location']),
    joinedDate: DateTime.tryParse(json['created_at'] as String? ?? ''),
    repos: json['public_repos'] as int? ?? 0,
    followers: json['followers'] as int? ?? 0,
    following: json['following'] as int? ?? 0,
  );
}

String? _textOrNull(Object? value) {
  final text = (value as String?)?.trim() ?? '';
  return text.isEmpty ? null : text;
}
