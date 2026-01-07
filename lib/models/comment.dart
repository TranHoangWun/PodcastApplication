class Comment {
  final int id;
  final String body;
  final int postId;      // trong app bạn map với podcastId hoặc episodeId
  final int likes;
  final CommentUser user;

  Comment({
    required this.id,
    required this.body,
    required this.postId,
    required this.likes,
    required this.user,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'] ?? 0,
      body: json['body'] ?? '',
      postId: json['postId'] ?? 0,
      likes: json['likes'] ?? 0,
      user: CommentUser.fromJson(json['user'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'body': body,
      'postId': postId,
      'likes': likes,
      'user': user.toJson(),
    };
  }
}

class CommentUser {
  final int id;
  final String username;
  final String fullName;
  final String? image; // optional

  CommentUser({
    required this.id,
    required this.username,
    required this.fullName,
    this.image,
  });

  factory CommentUser.fromJson(Map<String, dynamic> json) {
    return CommentUser(
      id: json['id'] ?? 0,
      username: json['username'] ?? '',
      fullName: json['fullName'] ?? '',
      image: json['image'] as String?, // nếu API có field này
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'fullName': fullName,
      'image': image,
    };
  }
}

