import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/comment.dart';
import 'local_comment_storage.dart';

class CommentService {
  static const _baseUrl = 'https://dummyjson.com';

  // Lấy comment: server (DummyJSON) + local (Hive)
  static Future<List<Comment>> getCommentsForPodcast(int podcastId) async {
    List<Comment> serverComments = [];

    try {
      final url = Uri.parse('$_baseUrl/comments/post/$podcastId');
      final res = await http.get(url);

      if (res.statusCode == 200) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        final List<dynamic> list = json['comments'] ?? [];
        serverComments = list.map((e) => Comment.fromJson(e)).toList();
      }
    } catch (_) {
      // có thể offline; bỏ qua lỗi network
    }

    final localComments =
        await LocalCommentStorage.getLocalComments(podcastId);

    // local trước, server sau
    return [...localComments, ...serverComments];
  }

  static Future<Comment?> addComment({
    required int podcastId,
    required int userId,
    required String body,
    required String username,
    required String fullName,
  }) async {
    Comment? newComment;

    // gọi API fake (optional)
    try {
      final url = Uri.parse('$_baseUrl/comments/add');
      final res = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'body': body,
          'postId': podcastId,
          'userId': userId,
        }),
      );

      if (res.statusCode == 200 || res.statusCode == 201) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        newComment = Comment.fromJson(json);
      }
    } catch (_) {}

    // Nếu lỗi mạng / server, tự tạo comment local
    newComment ??= Comment(
      id: DateTime.now().millisecondsSinceEpoch,
      body: body,
      postId: podcastId,
      likes: 0,
      user: CommentUser(
        id: userId,
        username: username,
        fullName: fullName,
      ),
    );

    await LocalCommentStorage.addLocalComment(podcastId, newComment);

    return newComment;
  }
}
