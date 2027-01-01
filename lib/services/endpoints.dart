class Endpoints {
  Endpoints._();

  static const String baseUrl = 'https://api.github.com';

  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration connectionTimeout = Duration(seconds: 10);

  static String user(String username) =>
      '/users/${Uri.encodeComponent(username)}';
  static String repos(String username) => '${user(username)}/repos';
  static const String rateLimit = '/rate_limit';
}
