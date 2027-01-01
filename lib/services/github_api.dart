import '../models/rate_model.dart';
import '../models/repo_model.dart';
import '../models/user_model.dart';
import 'dio_client.dart';
import 'endpoints.dart';

class GithubApi {
  GithubApi([DioClient? client]) : _client = client ?? DioClient();

  final DioClient _client;

  static const int pageSize = 100;

  /// Each page costs one of the 60 requests GitHub allows per hour, so very
  /// large accounts stop here, at their most recently pushed repositories.
  static const int maxPages = 10;

  Future<UserModel> getUserInfo(String username) async {
    final response = await _client.get(Endpoints.user(username));
    return UserModel.fromJson(response as Map<String, dynamic>);
  }

  /// Every public repository, forks included, newest push first.
  Future<List<RepoModel>> getRepos(String username) async {
    final repos = <RepoModel>[];
    for (var page = 1; page <= maxPages; page++) {
      final response =
          await _client.get(
                Endpoints.repos(username),
                queryParameters: {
                  'per_page': pageSize,
                  'page': page,
                  'sort': 'pushed',
                },
              )
              as List<dynamic>;
      repos.addAll(
        response.map(
          (item) => RepoModel.fromJson(item as Map<String, dynamic>),
        ),
      );
      if (response.length < pageSize) break;
    }
    return repos;
  }

  /// Checking the limit does not use up a request.
  Future<RateModel> getRateLimit() async {
    final response = await _client.get(Endpoints.rateLimit);
    return RateModel.fromJson(response['rate'] as Map<String, dynamic>);
  }
}
