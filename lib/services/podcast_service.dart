import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/podcast.dart';

class PodcastService {
  static const _endpoint = 'https://api.taddy.org/graphql';
  static const _headers = {
    'Content-Type': 'application/json',
    'X-USER-ID': '3990',
    'X-API-KEY':
        '74245bd842e583971606cae2e66a5b83c922efe07e10914b83fc507547b6390875999059c1bd924de57d2e852c252f1d32',
  };

  // mapping tên show theo category
  static const Map<String, List<String>> _categoryShows = {
    'News': ['The Daily', 'Up First', 'Global News Podcast'],
    'Tech': [
      'The Vergecast',
      'Waveform: The MKBHD Podcast',
      'Accidental Tech Podcast',
    ],
    'Business': ['Planet Money', 'The Indicator from Planet Money'],
    'Education': ['TED Talks Daily', 'Stuff You Should Know'],
    'Lifestyle': ['The Minimalists Podcast', 'Happier with Gretchen Rubin'],
    'Lofi': ['Lofi Hip Hop Radio', 'Lo-Fi Lounge'],
    'Coffee': ['Cat & Cloud Coffee Podcast', 'Keys to the Shop: Coffee'],
    'Health': ['The Doctor’s Kitchen Podcast', 'Huberman Lab'],
    'Comedy': ['The Joe Rogan Experience', 'Conan O’Brien Needs A Friend'],
    'Self-Improvement': ['The Daily Stoic', 'The Tim Ferriss Show'],
  };

  // ==== CACHE TRONG BỘ NHỚ ====
  static List<Podcast>? _cachedAll;
  static DateTime? _lastFetch;
  static const _cacheDuration = Duration(hours: 6);

  // dùng để sinh id ổn định theo series + episode
  static int _autoId = 1;
  static final Map<String, int> _idMap = {}; // key: seriesName + episodeUuid

  static void clearCache() {
    _cachedAll = null;
    _lastFetch = null;
  }

  // Lấy tất cả podcast (dùng cho Home + YourLikes)
  static Future<List<Podcast>> getPodcasts() async {
    final now = DateTime.now();
    final hasCache =
        _cachedAll != null &&
        _lastFetch != null &&
        now.difference(_lastFetch!) < _cacheDuration;

    if (hasCache) {
      return _cachedAll!;
    }

    final List<Podcast> all = [];
    for (final cat in _categoryShows.keys) {
      all.addAll(await getByCategory(cat));
    }
    all.shuffle();

    _cachedAll = all;
    _lastFetch = now;
    return all;
  }

  // Lấy theo category (Home filter dùng category từ Podcast.category)
  static Future<List<Podcast>> getByCategory(String category) async {
    final names = _categoryShows[category] ?? [];
    final List<Podcast> result = [];

    for (final name in names) {
      final p = await _fetchOnePodcastFromTaddy(name, category);
      if (p != null) result.add(p);
    }

    return result;
  }

  static Future<List<Podcast>> getTrending() async {
    final List<Podcast> all = await getPodcasts();
    all.sort((a, b) => b.durationSeconds.compareTo(a.durationSeconds));
    return all.take(4).toList();
  }

  static Future<List<Podcast>> getTodayPicks() async {
    final List<Podcast> all = await getPodcasts();
    all.shuffle();
    return all.take(4).toList();
  }

  // Hàm gỡ thẻ HTML trong mô tả (nếu cần)
  static String _stripHtml(String html) {
    return html.replaceAll(RegExp(r'<[^>]*>'), '');
  }

  // ====== HÀM PRIVATE GỌI TADDY ======
  static Future<Podcast?> _fetchOnePodcastFromTaddy(
    String seriesName,
    String category,
  ) async {
    const query = r'''
      query GetSeriesWithEpisodes($name: String!) {
        getPodcastSeries(name: $name) {
          uuid
          name
          description(shouldStripHtmlTags: true)
          imageUrl
          authorName
          totalEpisodesCount
          episodes(sortOrder: LATEST, page: 1, limitPerPage: 1) {
            uuid
            name
            description
            audioUrl
            duration
            datePublished
          }
        }
      }
    ''';

    final body = jsonEncode({
      'query': query,
      'variables': {'name': seriesName},
    });

    final res = await http.post(
      Uri.parse(_endpoint),
      headers: _headers,
      body: body,
    );

    if (res.statusCode != 200) {
      // debug nếu cần
      // print(res.body);
      return null;
    }

    final data = jsonDecode(res.body);
    final series = data['data']?['getPodcastSeries'];
    if (series == null) return null;

    final episodes = series['episodes'] as List<dynamic>? ?? [];
    if (episodes.isEmpty) return null;
    final ep = episodes.first;

    // convert epoch seconds → DateTime
    final int? epoch = ep['datePublished'];
    final publishedAt = epoch != null
        ? DateTime.fromMillisecondsSinceEpoch(epoch * 1000, isUtc: true)
        : DateTime.now();

    // tạo id ổn định cho (series + episode)
    final String key =
        '${seriesName}_${ep['uuid'] ?? ''}'; // nếu không có uuid thì vẫn ổn định theo series
    if (!_idMap.containsKey(key)) {
      _idMap[key] = _autoId++;
    }
    final int id = _idMap[key]!;

    final rawDescription = ep['description'] ?? series['description'] ?? '';

    return Podcast(
      id: id,
      title: ep['name'] ?? series['name'] ?? '',
      description: _stripHtml(rawDescription), // bỏ HTML
      imageUrl: series['imageUrl'] ?? '',
      audioUrl: ep['audioUrl'] ?? '',
      author: series['authorName'] ?? '',
      durationSeconds: ep['duration'] ?? 0,
      publishedAt: publishedAt,
      category: category,
    );
  }
}

// import 'dart:async';
// import '../models/podcast.dart';

// class PodcastService {
//   // Dữ liệu mẫu cho bài thi
//   static final List<Podcast> _dummyPodcasts = [
//     Podcast(
//       id: 1,
//       title: 'Summer Vibes #1',
//       description: 'Những câu chuyện nhẹ nhàng cho buổi chiều mùa hè.',
//       imageUrl:
//           'https://images.pexels.com/photos/1647161/pexels-photo-1647161.jpeg',
//       audioUrl:
//           'https://www2.cs.uic.edu/~i101/SoundFiles/StarWars60.wav', // thay bằng mp3 nếu bạn có
//       author: 'Summer Team',
//       durationSeconds: 1800,
//       publishedAt: DateTime(2025, 6, 1, 10, 0),
//       category: 'Thư giãn',
//     ),
//     Podcast(
//       id: 2,
//       title: 'Code & Chill: Flutter',
//       description:
//           'Tám chuyện xoay quanh Flutter, tips cho sinh viên công nghệ.',
//       imageUrl:
//           'https://images.pexels.com/photos/1181675/pexels-photo-1181675.jpeg',
//       audioUrl:
//           'https://www2.cs.uic.edu/~i101/SoundFiles/ImperialMarch60.wav',
//       author: 'Dev Radio',
//       durationSeconds: 2100,
//       publishedAt: DateTime(2025, 6, 3, 20, 0),
//       category: 'Công nghệ',
//     ),
//     Podcast(
//       id: 3,
//       title: 'Focus Session: Lo-fi Beats',
//       description: 'Nhạc nền giúp tập trung học tập và làm việc.',
//       imageUrl:
//           'https://images.pexels.com/photos/374870/pexels-photo-374870.jpeg',
//       audioUrl:
//           'https://www2.cs.uic.edu/~i101/SoundFiles/PinkPanther30.wav',
//       author: 'Lo-fi Studio',
//       durationSeconds: 2400,
//       publishedAt: DateTime(2025, 6, 5, 8, 30),
//       category: 'Âm nhạc',
//     ),
//   ];

//   // Lấy danh sách podcast (giả lập call API)
//   static Future<List<Podcast>> getPodcasts() async {
//     await Future.delayed(const Duration(milliseconds: 600)); // giả lập loading
//     return _dummyPodcasts;
//   }

//   static Future<Podcast?> getPodcastById(int id) async {
//     await Future.delayed(const Duration(milliseconds: 300));
//     try {
//       return _dummyPodcasts.firstWhere((p) => p.id == id);
//     } catch (_) {
//       return null;
//     }
//   }
// }
