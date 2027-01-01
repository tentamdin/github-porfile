import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:git_profile/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_github.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> start(WidgetTester tester, FakeGithub github) async {
    await tester.pumpWidget(MyApp(createProvider: github.provider));
    await tester.pumpAndSettle();
  }

  Future<void> search(WidgetTester tester, String name) async {
    await tester.enterText(find.byType(TextField), name);
    await tester.testTextInput.receiveAction(TextInputAction.go);
    await tester.pumpAndSettle();
  }

  testWidgets('keyboard submit opens the profile with the right counts', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await start(tester, FakeGithub(repos: [repoJson('engine', stars: 1)]));
    await search(tester, 'ada');

    expect(find.text('Ada Lovelace'), findsOneWidget);
    expect(find.text('London. Joined Apr 2018.'), findsOneWidget);
    expect(find.bySemanticsLabel('14\nFollowers'), findsOneWidget);
    expect(find.bySemanticsLabel('22\nFollowing'), findsOneWidget);
    expect(find.text('Dart, updated Mar 2023'), findsOneWidget);
    expect(
      find.text('24 of 60 GitHub requests left this hour'),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('sort buttons reorder the rows', (tester) async {
    final semantics = tester.ensureSemantics();
    await start(
      tester,
      FakeGithub(repos: [repoJson('zeta', stars: 9), repoJson('alpha')]),
    );
    await search(tester, 'ada');
    double top(String name) => tester.getTopLeft(find.text(name)).dy;

    expect(top('zeta'), lessThan(top('alpha')));
    await tester.ensureVisible(find.text('Name'));
    await tester.tap(find.text('Name'));
    await tester.pumpAndSettle();
    expect(top('alpha'), lessThan(top('zeta')));
    expect(
      tester.getSemantics(find.text('Name')),
      isSemantics(label: 'Name', isButton: true, isSelected: true),
    );
    semantics.dispose();
  });

  testWidgets('a failed lookup stays put, explains why, and clears on edit', (
    tester,
  ) async {
    await start(tester, FakeGithub(status: 404));
    await search(tester, 'nobody');
    expect(find.text('No GitHub user named “nobody”.'), findsOneWidget);
    expect(find.text('View profile'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'nobod');
    await tester.pump();
    expect(find.textContaining('No GitHub user'), findsNothing);
  });

  testWidgets('recent names fill the field and the clear button empties it', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'recent_usernames': ['grace'],
    });
    await start(tester, FakeGithub());
    await tester.tap(find.text('grace'));
    await tester.pump();
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, 'grace');

    await tester.tap(find.byTooltip('Clear username'));
    await tester.pump();
    expect(field.controller!.text, isEmpty);
  });

  testWidgets('copes with missing details and no repositories', (tester) async {
    await start(
      tester,
      FakeGithub(
        user: userJson(name: null, bio: null, location: null, repos: 0),
      ),
    );
    await search(tester, 'ada');
    expect(find.text('ada'), findsOneWidget);
    expect(find.text('Joined Apr 2018.'), findsOneWidget);
    expect(find.text('No public repositories yet.'), findsOneWidget);
    expect(find.textContaining('null'), findsNothing);
    expect(find.text('Stars'), findsNothing);
  });

  testWidgets('copes with a repository that has no details', (tester) async {
    await start(
      tester,
      FakeGithub(
        repos: [
          repoJson('bare', language: null, description: null, pushed: null),
        ],
      ),
    );
    await search(tester, 'ada');
    expect(find.text('bare'), findsOneWidget);
    expect(find.textContaining('updated'), findsNothing);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('nothing overflows on a 320 wide screen at ${scale}x text', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      SharedPreferences.setMockInitialValues({
        'recent_usernames': ['a-very-long-username-with-39-characters'],
      });

      final github = FakeGithub(
        status: 404,
        user: userJson(
          name: 'Wolfeschlegelsteinhausenbergerdorff The Younger',
          location:
              'Llanfairpwllgwyngyllgogerychwyrndrobwllllantysiliogogogoch',
        ),
        repos: [
          repoJson(
            'a_very_long_repository_name_without_any_breaks' * 2,
            stars: 123456,
          ),
          repoJson('short'),
        ],
      );
      await start(tester, github);
      await search(tester, 'nobody');
      expect(tester.takeException(), isNull);

      github.status = 200;
      await search(tester, 'ada');
      expect(find.textContaining('Wolfe'), findsOneWidget);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('tap targets and labels meet the accessibility guidelines', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await start(
      tester,
      FakeGithub(repos: [repoJson('engine'), repoJson('notes')]),
    );
    await tester.enterText(find.byType(TextField), 'ada');
    await tester.pump();
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await search(tester, 'ada');
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });
}
