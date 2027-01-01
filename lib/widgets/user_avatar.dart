import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../theme/app_theme.dart';

/// The profile picture, or the person's initial when there is none to show.
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.user, required this.size});

  final UserModel user;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final url = user.avatarUrl;
    final initial = Container(
      color: c.line,
      alignment: Alignment.center,
      child: ExcludeSemantics(
        child: Text(
          user.displayName.characters.first.toUpperCase(),
          textScaler: TextScaler.noScaling,
          style: textStyle(28, 34, c.ink, weight: FontWeight.w500),
        ),
      ),
    );
    return ClipOval(
      child: SizedBox.square(
        dimension: size,
        child: url == null
            ? initial
            : Image.network(
                url,
                fit: BoxFit.cover,
                semanticLabel: 'Profile picture of ${user.displayName}',
                errorBuilder: (_, _, _) => initial,
                frameBuilder: (_, child, frame, _) =>
                    frame == null ? ColoredBox(color: c.line) : child,
              ),
      ),
    );
  }
}
