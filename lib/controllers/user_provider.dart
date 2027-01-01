import 'package:flutter/foundation.dart';

import '../models/rate_model.dart';
import '../models/repo_model.dart';
import '../models/user_model.dart';
import '../services/exceptions.dart';
import '../services/github_api.dart';
import '../services/recent_searches.dart';

enum RepoSort {
  stars('Stars'),
  recent('Recent'),
  name('Name');

  const RepoSort(this.label);
  final String label;
}

class UserProvider extends ChangeNotifier {
  UserProvider({GithubApi? api, RecentSearches? recentSearches})
    : _api = api ?? GithubApi(),
      _recentSearches = recentSearches ?? RecentSearches();

  final GithubApi _api;
  final RecentSearches _recentSearches;
  bool _disposed = false;

  bool isLoading = false;

  /// Why the last lookup failed, or null.
  String? error;

  UserModel? user;
  RateModel? rate;
  List<String> recent = const [];

  /// True when the account has more repositories than the app loads.
  bool isTruncated = false;

  List<RepoModel> _repos = const [];
  List<RepoModel> get repos => _repos;

  RepoSort _sort = RepoSort.stars;
  RepoSort get sort => _sort;

  Future<void> init() => Future.wait([_loadRecent(), refreshRate()]);

  /// Loads the profile and all repositories. Returns whether it worked; on
  /// failure [error] says why and the previous profile is left alone.
  Future<bool> loadProfile(String input) async {
    if (isLoading) return false;
    final username = input.trim().replaceFirst(RegExp('^@'), '');
    final problem = _validate(username);
    if (problem != null) {
      error = problem;
      notifyListeners();
      return false;
    }

    isLoading = true;
    error = null;
    notifyListeners();

    var loaded = false;
    try {
      final newUser = await _api.getUserInfo(username);
      final allRepos = await _api.getRepos(username);
      user = newUser;
      isTruncated = allRepos.length >= GithubApi.pageSize * GithubApi.maxPages;
      _sort = RepoSort.stars;
      _repos = _sorted(allRepos.where((repo) => !repo.isForked));
      loaded = true;
    } on ApiException catch (e) {
      error = e.isNotFound ? 'No GitHub user named “$username”.' : e.message;
    } catch (_) {
      error = 'Something went wrong. Try again.';
    }
    await refreshRate();
    if (loaded) await _remember(user!.userName);
    isLoading = false;
    _notify();
    return loaded;
  }

  void setSort(RepoSort value) {
    if (value == _sort) return;
    _sort = value;
    _repos = _sorted(_repos);
    notifyListeners();
  }

  void clearError() {
    if (error == null) return;
    error = null;
    notifyListeners();
  }

  /// The count is only a hint, so a failure here is not worth reporting.
  Future<void> refreshRate() async {
    try {
      rate = await _api.getRateLimit();
      _notify();
    } catch (_) {}
  }

  Future<void> _loadRecent() async {
    try {
      recent = await _recentSearches.load();
      _notify();
    } catch (_) {}
  }

  Future<void> _remember(String username) async {
    try {
      recent = await _recentSearches.add(username);
    } catch (_) {}
  }

  String? _validate(String username) {
    if (username.isEmpty) return 'Enter a GitHub username.';
    if (!RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(username)) {
      return 'Usernames only have letters, numbers and hyphens.';
    }
    return null;
  }

  List<RepoModel> _sorted(Iterable<RepoModel> repos) {
    int byName(RepoModel a, RepoModel b) =>
        a.name.toLowerCase().compareTo(b.name.toLowerCase());
    int byPush(RepoModel a, RepoModel b) {
      final never = DateTime.fromMillisecondsSinceEpoch(0);
      final order = (b.pushedAt ?? never).compareTo(a.pushedAt ?? never);
      return order != 0 ? order : byName(a, b);
    }

    return repos.toList()..sort(
      (a, b) => switch (_sort) {
        RepoSort.stars =>
          a.starCount != b.starCount
              ? b.starCount.compareTo(a.starCount)
              : byPush(a, b),
        RepoSort.recent => byPush(a, b),
        RepoSort.name => byName(a, b),
      },
    );
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
