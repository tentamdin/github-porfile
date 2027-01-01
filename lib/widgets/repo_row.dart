import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/repo_model.dart';
import '../theme/app_theme.dart';
import 'line_icon.dart';

/// 1,234 as is, then 12.3K and up, so counts stay short.
String formatCount(int count) => count < 10000
    ? NumberFormat.decimalPattern().format(count)
    : NumberFormat.compact().format(count);

class RepoRow extends StatelessWidget {
  const RepoRow({super.key, required this.repo, required this.onTap});

  final RepoModel repo;
  final VoidCallback onTap;

  String? get _meta {
    final pushed = repo.pushedAt;
    final updated = pushed == null
        ? null
        : 'updated ${DateFormat.yMMM().format(pushed)}';
    final text = [?repo.language, ?updated].join(', ');
    if (text.isEmpty) return null;
    return repo.language == null ? text.replaceFirst('u', 'U') : text;
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final meta = _meta;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.line)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      repo.name,
                      style: textStyle(16, 22, c.ink, weight: FontWeight.w500),
                    ),
                    if (repo.description != null)
                      Text(
                        repo.description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textStyle(14, 20, c.muted),
                      ),
                    if (meta != null)
                      Text(meta, style: textStyle(13, 18, c.faint)),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Semantics(
                label:
                    '${repo.starCount} '
                    '${repo.starCount == 1 ? 'star' : 'stars'}',
                excludeSemantics: true,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      formatCount(repo.starCount),
                      style: textStyle(15, 22, c.ink).copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(width: 5),
                    LineIcon(LineIcons.star, size: 14, color: c.ink),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
