// lib/screens/podcast/your_likes_screen.dart
import 'package:flutter/material.dart';
import 'package:summerpodcast/screens/podcast/player_screen.dart';
import '../../models/podcast.dart';
import '../../services/auth_service.dart';
import '../../services/local_storage_service.dart';
import '../../services/podcast_service.dart';
import '../../widgets/podcast_item.dart';
import 'podcast_detail_screen.dart';

class YourLikesScreen extends StatefulWidget {
  const YourLikesScreen({super.key});

  @override
  State<YourLikesScreen> createState() => _YourLikesScreenState();
}

class _YourLikesScreenState extends State<YourLikesScreen> {
  List<Podcast> _favoritePodcasts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavoritePodcasts();
  }

  Future<void> _loadFavoritePodcasts() async {
    final user = await AuthService.getCurrentUser();
    if (!mounted || user == null) return;

    final favIds = await LocalStorageService.getFavoritePodcastIds(user.id);
    final all = await PodcastService.getPodcasts();
    final fav = all.where((p) => favIds.contains(p.id)).toList();

    setState(() {
      _favoritePodcasts = fav;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFFF5F3FF);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text('Podcast đã thích'),
        backgroundColor: bgColor,
        elevation: 0,
        foregroundColor: Colors.black87,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _favoritePodcasts.isEmpty
          ? const Center(child: Text('Bạn chưa thích podcast nào.'))
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: _favoritePodcasts.length,
              itemBuilder: (context, index) {
                final podcast = _favoritePodcasts[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: PodcastItem(
                    podcast: podcast,
                    // không cần tim nữa:
                    // isFavorite: true,
                    // onTap: () async {
                    //   await Navigator.push(
                    //     context,
                    //     MaterialPageRoute(
                    //       builder: (_) =>
                    //           PodcastDetailScreen(podcast: podcast),
                    //     ),
                    //   );
                    //   _loadFavoritePodcasts();
                    // },
                    onTap: () async {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PlayerScreen(
                            podcast: podcast,
                            playlist:
                                _favoritePodcasts, // toàn bộ danh sách đã thích
                            initialIndex: index, // vị trí hiện tại
                            autoPlay: true,
                          ),
                        ),
                      );

                      // nếu vẫn muốn khi quay lại màn này thì reload lại danh sách:
                      _loadFavoritePodcasts();
                    },
                  ),
                );
              },
            ),
    );
  }
}
