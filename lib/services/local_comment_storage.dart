// lib/services/local_comment_storage.dart
import 'package:hive_flutter/hive_flutter.dart';
import '../models/comment.dart';

class LocalCommentStorage {
  static Box<dynamic> get _box => Hive.box('localCommentsBox');

  static Future<List<Comment>> getLocalComments(int podcastId) async {
    final key = podcastId.toString();
    final List<dynamic>? raw = _box.get(key) as List<dynamic>?;
    if (raw == null) return [];
    return raw
        .whereType<Map>()
        .map((e) => Comment.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  static Future<void> addLocalComment(int podcastId, Comment comment) async {
    final key = podcastId.toString();
    final List<dynamic> raw = _box.get(key) as List<dynamic>? ?? [];
    raw.insert(0, comment.toJson()); // chèn lên đầu
    await _box.put(key, raw);
  }
}
