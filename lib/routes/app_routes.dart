import 'package:flutter/material.dart';

import '../screens/home_screen.dart';
import '../screens/repo_webview.dart';
import '../screens/user_details_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const String home = '/';
  static const String userDetails = '/userDetails';
  static const String repoWebview = '/repoWebview';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final Widget screen = switch (settings.name) {
      userDetails => const UserDetails(),
      repoWebview when settings.arguments is String => RepoWebview(
        url: settings.arguments! as String,
      ),
      _ => const HomeScreen(),
    };
    return MaterialPageRoute<void>(builder: (_) => screen, settings: settings);
  }
}
