import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:git_profile/controllers/user_provider.dart';
import 'package:git_profile/services/dio_client.dart';
import 'package:git_profile/services/github_api.dart';

/// Answers GitHub API requests from memory, so tests never use the network.
class FakeGithub implements HttpClientAdapter {
  FakeGithub({
    Map<String, dynamic>? user,
    List<Map<String, dynamic>>? repos,
    this.status = 200,
    this.headers = const {},
    this.offline = false,
  }) : user = user ?? userJson(),
       repos = repos ?? const [];

  Map<String, dynamic> user;
  List<Map<String, dynamic>> repos;
  int status;
  Map<String, List<String>> headers;
  bool offline;
  final List<Uri> requests = [];

  GithubApi get api => GithubApi(
    DioClient(
      Dio(BaseOptions(baseUrl: 'https://api.github.test'))
        ..httpClientAdapter = this,
    ),
  );

  UserProvider provider() => UserProvider(api: api);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options.uri);
    if (offline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    final path = options.uri.path;
    if (path == '/rate_limit') {
      return _json({
        'rate': {'limit': 60, 'remaining': 24, 'reset': 0},
      }, 200);
    }
    if (status != 200) return _json({'message': 'error'}, status);
    if (path.endsWith('/repos')) {
      final query = options.uri.queryParameters;
      final size = int.parse(query['per_page'] ?? '30');
      final page = int.parse(query['page'] ?? '1');
      return _json(repos.skip((page - 1) * size).take(size).toList(), 200);
    }
    return _json(user, 200);
  }

  ResponseBody _json(Object body, int code) => ResponseBody.fromString(
    jsonEncode(body),
    code,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
      ...headers,
    },
  );

  @override
  void close({bool force = false}) {}
}

Map<String, dynamic> userJson({
  String login = 'ada',
  String? name = 'Ada Lovelace',
  String? bio = 'First programmer',
  String? location = 'London',
  int repos = 3,
}) => {
  'login': login,
  'html_url': 'https://github.com/$login',
  'name': name,
  'avatar_url': null,
  'bio': bio,
  'location': location,
  'created_at': '2018-04-15T23:30:49Z',
  'public_repos': repos,
  'followers': 14,
  'following': 22,
};

Map<String, dynamic> repoJson(
  String name, {
  int stars = 0,
  String? pushed = '2023-03-03T15:48:54Z',
  String? language = 'Dart',
  String? description = 'A repository',
  bool fork = false,
}) => {
  'name': name,
  'html_url': 'https://github.com/ada/$name',
  'description': description,
  'language': language,
  'stargazers_count': stars,
  'fork': fork,
  'pushed_at': pushed,
};
