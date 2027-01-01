import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/user_provider.dart';
import 'routes/app_routes.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.createProvider});

  /// Lets tests supply a provider backed by fakes.
  final UserProvider Function()? createProvider;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<UserProvider>(
      create: (_) => (createProvider ?? UserProvider.new)()..init(),
      child: MaterialApp(
        title: 'Git Profile',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        initialRoute: AppRoutes.home,
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    );
  }
}
