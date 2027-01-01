import 'package:shared_preferences/shared_preferences.dart';

/// Usernames that were looked up successfully, newest first, kept on device.
class RecentSearches {
  static const String _key = 'recent_usernames';
  static const int maxEntries = 5;

  Future<List<String>> load() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key) ?? const [];
  }

  Future<List<String>> add(String username) async {
    final current = await load();
    final updated = [
      username,
      ...current.where((n) => n.toLowerCase() != username.toLowerCase()),
    ].take(maxEntries).toList();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, updated);
    return updated;
  }
}
