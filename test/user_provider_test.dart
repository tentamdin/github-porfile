import 'package:flutter_test/flutter_test.dart';
import 'package:git_profile/controllers/user_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_github.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  List<String> names(UserProvider p) => p.repos.map((r) => r.name).toList();

  test('loads every page before sorting by stars', () async {
    final github = FakeGithub(
      repos: [
        for (var i = 0; i < 205; i++)
          repoJson('repo-$i', stars: i == 204 ? 99 : 1),
      ],
    );
    final provider = github.provider();

    expect(await provider.loadProfile('ada'), isTrue);

    expect(provider.repos, hasLength(205));
    expect(provider.repos.first.name, 'repo-204');
    final pages = github.requests.where((u) => u.path == '/users/ada/repos');
    expect(pages.map((u) => u.queryParameters['page']), ['1', '2', '3']);
    expect(pages.every((u) => u.queryParameters['per_page'] == '100'), isTrue);
    expect(provider.isTruncated, isFalse);
  });

  test('stops at ten pages and says the list is cut short', () async {
    final github = FakeGithub(
      repos: [for (var i = 0; i < 1100; i++) repoJson('repo-$i')],
    );
    final provider = github.provider();
    await provider.loadProfile('ada');
    expect(provider.repos, hasLength(1000));
    expect(provider.isTruncated, isTrue);
  });

  test('sorts by stars, last push and name, and hides forks', () async {
    final provider = FakeGithub(
      repos: [
        repoJson('beta', stars: 5, pushed: '2021-01-01T00:00:00Z'),
        repoJson('Alpha', stars: 1, pushed: '2026-01-01T00:00:00Z'),
        repoJson('gamma', stars: 1, pushed: null),
        repoJson('forked', stars: 500, fork: true),
      ],
    ).provider();
    await provider.loadProfile('ada');

    expect(names(provider), ['beta', 'Alpha', 'gamma']);
    provider.setSort(RepoSort.recent);
    expect(names(provider), ['Alpha', 'beta', 'gamma']);
    provider.setSort(RepoSort.name);
    expect(names(provider), ['Alpha', 'beta', 'gamma']);
    provider.setSort(RepoSort.stars);
    expect(names(provider), ['beta', 'Alpha', 'gamma']);
  });

  test('keeps followers and following apart', () async {
    final provider = FakeGithub().provider();
    await provider.loadProfile('ada');
    expect(provider.user!.followers, 14);
    expect(provider.user!.following, 22);
  });

  test('explains each kind of failure', () async {
    Future<String?> errorFrom(FakeGithub github, [String name = 'ada']) async {
      final provider = github.provider();
      expect(await provider.loadProfile(name), isFalse);
      expect(provider.isLoading, isFalse);
      return provider.error;
    }

    expect(
      await errorFrom(FakeGithub(status: 404)),
      'No GitHub user named “ada”.',
    );
    expect(
      await errorFrom(
        FakeGithub(
          status: 403,
          headers: {
            'x-ratelimit-remaining': ['0'],
            'x-ratelimit-reset': ['1700000000'],
          },
        ),
      ),
      contains('hourly request limit is used up'),
    );
    expect(await errorFrom(FakeGithub(offline: true)), contains("Can't reach"));
    expect(await errorFrom(FakeGithub(status: 500)), contains('500'));
    expect(await errorFrom(FakeGithub(), '  '), 'Enter a GitHub username.');
    expect(await errorFrom(FakeGithub(), 'a/b'), contains('letters, numbers'));
  });

  test('remembers successful lookups on device, newest first', () async {
    final github = FakeGithub();
    final provider = github.provider();
    await provider.loadProfile('@ada');
    github.user = userJson(login: 'grace');
    await provider.loadProfile('grace');
    github.user = userJson(login: 'ada');
    await provider.loadProfile('ADA');
    github.status = 404;
    await provider.loadProfile('nobody');
    expect(provider.recent, ['ada', 'grace']);

    final relaunched = github.provider();
    await relaunched.init();
    expect(relaunched.recent, ['ada', 'grace']);
  });
}
