import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const _keyFavoritesPrefix = 'favorites_';
  static const _keyRecentPrefix = 'recent_';

  // Lấy key theo userId (để mỗi user có danh sách riêng)
  static String _favoritesKeyForUser(int userId) =>
      '$_keyFavoritesPrefix$userId';

  static String _recentKeyForUser(int userId) =>
      '$_keyRecentPrefix$userId';

  // -----------------------
  // YÊU THÍCH PODCAST
  // -----------------------
  static Future<List<int>> getFavoritePodcastIds(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    final listStr = prefs.getString(_favoritesKeyForUser(userId));
    if (listStr == null) return [];
    final List<dynamic> jsonList = jsonDecode(listStr);
    return jsonList.cast<int>();
  }

  static Future<void> toggleFavoritePodcast(int userId, int podcastId) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavoritePodcastIds(userId);

    if (favorites.contains(podcastId)) {
      favorites.remove(podcastId);
    } else {
      favorites.add(podcastId);
    }

    await prefs.setString(
      _favoritesKeyForUser(userId),
      jsonEncode(favorites),
    );
  }

  // -----------------------
  // ĐÃ NGHE GẦN ĐÂY
  // -----------------------
  static Future<List<int>> getRecentPodcastIds(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    final listStr = prefs.getString(_recentKeyForUser(userId));
    if (listStr == null) return [];
    final List<dynamic> jsonList = jsonDecode(listStr);
    return jsonList.cast<int>();
  }

  static Future<void> addRecentPodcast(int userId, int podcastId) async {
    final prefs = await SharedPreferences.getInstance();
    final recents = await getRecentPodcastIds(userId);

    // Đưa podcastId lên đầu, tránh trùng
    recents.remove(podcastId);
    recents.insert(0, podcastId);

    // Giới hạn 20 phần tử cho nhẹ
    if (recents.length > 20) {
      recents.removeRange(20, recents.length);
    }

    await prefs.setString(
      _recentKeyForUser(userId),
      jsonEncode(recents),
    );
  }
}
