class Podcast {
  final int id;
  final String title;
  final String description;
  final String imageUrl;
  final String audioUrl;
  final String author;
  final int durationSeconds; // tổng thời lượng
  final DateTime publishedAt;
  final String category;

  Podcast({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.audioUrl,
    required this.author,
    required this.durationSeconds,
    required this.publishedAt,
    required this.category,
  });

  factory Podcast.fromJson(Map<String, dynamic> json) {
    return Podcast(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      audioUrl: json['audioUrl'] ?? '',
      author: json['author'] ?? '',
      durationSeconds: json['durationSeconds'] ?? 0,
      publishedAt: DateTime.tryParse(json['publishedAt'] ?? '') ??
          DateTime.now(),
      category: json['category'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'audioUrl': audioUrl,
      'author': author,
      'durationSeconds': durationSeconds,
      'publishedAt': publishedAt.toIso8601String(),
      'category': category,
    };
  }
}
/*
{
  "id": 1,
  "title": "Summer Vibes #1",
  "description": "Tập podcast mở màn mùa hè...",
  "imageUrl": "https://example.com/images/ep1.jpg",
  "audioUrl": "https://example.com/audio/ep1.mp3",
  "author": "Summer Team",
  "durationSeconds": 1800,
  "publishedAt": "2025-01-01T10:00:00Z",
  "category": "Lifestyle"
}

*/