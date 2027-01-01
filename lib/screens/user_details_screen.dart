import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../controllers/user_provider.dart';
import '../models/user_model.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../widgets/line_icon.dart';
import '../widgets/repo_row.dart';
import '../widgets/user_avatar.dart';

class UserDetails extends StatelessWidget {
  const UserDetails({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final provider = context.watch<UserProvider>();
    final user = provider.user;
    if (user == null) return Scaffold(appBar: AppBar());

    final insets = MediaQuery.paddingOf(context);
    final sides = EdgeInsets.only(
      left: 24 + insets.left,
      right: 24 + insets.right,
    );
    final rate = provider.rate;
    final repos = provider.repos;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: Theme.of(context).brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: math.max(12, insets.top)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(
                        left: 12 + insets.left,
                        right: 14 + insets.right,
                      ),
                      child: _TopBar(user: user),
                    ),
                    const SizedBox(height: 28),
                    Padding(
                      padding: sides,
                      child: _Header(user: user),
                    ),
                    const SizedBox(height: 28),
                    Padding(
                      padding: sides,
                      child: _Stats(user: user),
                    ),
                    const SizedBox(height: 36),
                    Padding(
                      // The last sort button's own padding makes up the rest.
                      padding: sides.copyWith(right: 14 + insets.right),
                      child: _RepoBar(showSort: repos.length > 1),
                    ),
                    Padding(
                      padding: sides,
                      child: Divider(height: 1, thickness: 1, color: c.ink),
                    ),
                  ],
                ),
              ),
            ),
            if (repos.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: sides.copyWith(top: 24),
                  child: Text(
                    user.repos == 0
                        ? 'No public repositories yet.'
                        : 'Only forks here, and those are hidden.',
                    style: textStyle(15, 22, c.muted),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: sides,
                sliver: SliverList.builder(
                  itemCount: repos.length,
                  itemBuilder: (context, i) => RepoRow(
                    repo: repos[i],
                    onTap: () => Navigator.pushNamed(
                      context,
                      AppRoutes.repoWebview,
                      arguments: repos[i].repoLink,
                    ),
                  ),
                ),
              ),
            SliverToBoxAdapter(
              child: Padding(
                padding: sides.copyWith(
                  top: 20,
                  bottom: math.max(28, insets.bottom + 8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    if (provider.isTruncated)
                      Text(
                        'Showing the most recently updated repositories only',
                        style: textStyle(13, 18, c.faint),
                      ),
                    if (rate != null)
                      Text(
                        '${rate.remaining} of ${rate.limit} GitHub requests '
                        'left this hour',
                        style: textStyle(13, 18, c.faint),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Row(
      children: [
        IconButton(
          tooltip: 'Back to search',
          onPressed: () => Navigator.maybePop(context),
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          padding: EdgeInsets.zero,
          style: IconButton.styleFrom(
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          icon: LineIcon(LineIcons.back, size: 22, color: c.ink),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Navigator.pushNamed(
                context,
                AppRoutes.repoWebview,
                arguments: user.userLink,
              ),
              style: TextButton.styleFrom(
                foregroundColor: c.ink,
                minimumSize: const Size(44, 44),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      'Open on GitHub',
                      style: textStyle(15, 20, c.ink, weight: FontWeight.w500),
                    ),
                  ),
                  const SizedBox(width: 6),
                  LineIcon(
                    LineIcons.openOut,
                    size: 14,
                    color: c.ink,
                    strokeWidth: 2,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final joined = user.joinedDate;
    final facts = [
      if (user.location != null) '${user.location}.',
      if (joined != null) 'Joined ${DateFormat.yMMM().format(joined)}.',
    ].join(' ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      user.displayName,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: textStyle(
                        38,
                        40,
                        c.ink,
                        weight: FontWeight.w600,
                        tracking: -0.035,
                      ),
                    ),
                  ),
                  if (user.name != null) ...[
                    const SizedBox(height: 6),
                    Text(user.userName, style: textStyle(16, 24, c.muted)),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 16),
            UserAvatar(user: user, size: 72),
          ],
        ),
        if (user.bio != null) ...[
          const SizedBox(height: 20),
          Text(user.bio!, style: textStyle(17, 26, c.ink)),
        ],
        if (facts.isNotEmpty) ...[
          SizedBox(height: user.bio == null ? 20 : 2),
          Text(facts, style: textStyle(15, 24, c.muted)),
        ],
      ],
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 32,
      runSpacing: 16,
      children: [
        _Stat(
          count: user.repos,
          label: user.repos == 1 ? 'Repository' : 'Repositories',
        ),
        _Stat(
          count: user.followers,
          label: user.followers == 1 ? 'Follower' : 'Followers',
        ),
        _Stat(count: user.following, label: 'Following'),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.count, required this.label});

  final int count;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            formatCount(count),
            style: textStyle(
              24,
              30,
              c.ink,
              weight: FontWeight.w500,
              tracking: -0.02,
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: textStyle(14, 18, c.muted)),
        ],
      ),
    );
  }
}

class _RepoBar extends StatelessWidget {
  const _RepoBar({required this.showSort});

  final bool showSort;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final provider = context.watch<UserProvider>();
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Align(
            alignment: Alignment.centerLeft,
            widthFactor: 1,
            heightFactor: 1,
            child: Semantics(
              header: true,
              child: Text(
                'Repositories',
                style: textStyle(
                  17,
                  24,
                  c.ink,
                  weight: FontWeight.w600,
                  tracking: -0.01,
                ),
              ),
            ),
          ),
        ),
        if (showSort)
          Wrap(
            spacing: 2,
            children: [
              for (final sort in RepoSort.values)
                _SortButton(
                  sort: sort,
                  selected: sort == provider.sort,
                  onTap: () => provider.setSort(sort),
                ),
            ],
          ),
      ],
    );
  }
}

class _SortButton extends StatelessWidget {
  const _SortButton({
    required this.sort,
    required this.selected,
    required this.onTap,
  });

  final RepoSort sort;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return MergeSemantics(
      child: Semantics(
        selected: selected,
        hint: 'Sorts the repositories',
        child: TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            foregroundColor: c.ink,
            minimumSize: const Size(44, 44),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            sort.label,
            style: textStyle(
              15,
              20,
              selected ? c.ink : c.faint,
              weight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}
