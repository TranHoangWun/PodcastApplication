// lib/screens/podcast/podcast_detail_screen.dart
import 'dart:ui';
import 'package:flutter/material.dart';
import '../../models/podcast.dart';
import '../../services/auth_service.dart';
import '../../services/local_storage_service.dart';
import 'player_screen.dart';

// Nếu đã có helper chung thì xóa hàm này và import helper đó.
Widget networkOrLogo(String? url, {BoxFit fit = BoxFit.cover}) {
  if (url == null || url.isEmpty) {
    return Image.asset('assets/images/logo.png', fit: fit);
  }
  return Image.network(
    url,
    fit: fit,
    errorBuilder: (_, __, ___) =>
        Image.asset('assets/images/logo.png', fit: fit),
  );
}

class PodcastDetailScreen extends StatefulWidget {
  final Podcast podcast;

  const PodcastDetailScreen({super.key, required this.podcast});

  @override
  State<PodcastDetailScreen> createState() => _PodcastDetailScreenState();
}

class _PodcastDetailScreenState extends State<PodcastDetailScreen> {
  bool _isFavorite = false;
  int? _userId;

  @override
  void initState() {
    super.initState();
    _initUserAndFavorite();
  }

  Future<void> _initUserAndFavorite() async {
    final user = await AuthService.getCurrentUser();
    if (!mounted || user == null) return;
    final favIds = await LocalStorageService.getFavoritePodcastIds(user.id);
    await LocalStorageService.addRecentPodcast(user.id, widget.podcast.id);
    setState(() {
      _userId = user.id;
      _isFavorite = favIds.contains(widget.podcast.id);
    });
  }

  Future<void> _toggleFavorite() async {
    if (_userId == null) return;
    await LocalStorageService.toggleFavoritePodcast(
      _userId!,
      widget.podcast.id,
    );
    final favIds = await LocalStorageService.getFavoritePodcastIds(_userId!);
    setState(() {
      _isFavorite = favIds.contains(widget.podcast.id);
    });
  }

  String _formatDuration(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  String _shorten(String text, {int max = 400}) {
    final t = text.replaceAll(RegExp(r'<[^>]*>'), '');
    if (t.length <= max) return t;
    return '${t.substring(0, max)}...';
  }

  @override
  Widget build(BuildContext context) {
    final podcast = widget.podcast;
    final theme = Theme.of(context);
    const primaryColor = Color(0xFF7F00FF);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            stretch: true,
            elevation: 0,
            backgroundColor: primaryColor,
            leadingWidth: 64,
            leading: Padding(
              padding: const EdgeInsets.only(left: 12, top: 6, bottom: 6),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.25),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: IconButton(
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                splashRadius: 22,
                icon: Icon(
                  _isFavorite
                      ? Icons.favorite
                      : Icons.favorite_border_rounded,
                  color: const Color.fromARGB(255, 234, 63, 85),
                ),
                onPressed: _toggleFavorite,
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(right: 12, top: 6, bottom: 6),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.share_rounded,
                          color: Colors.white,
                        ),
                        onPressed: () {
                          // TODO: share
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsetsDirectional.only(
                start: 20,
                bottom: 16,
              ),
              centerTitle: false,
              title: SizedBox(
                width: MediaQuery.of(context).size.width * 0.8,
                child: Text(
                  podcast.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'podcast_${podcast.id}',
                    child: networkOrLogo(
                      podcast.imageUrl,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withOpacity(0.7),
                          Colors.transparent,
                          Colors.black.withOpacity(0.85),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Card info tác giả
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.deepPurple.shade100.withOpacity(0.5),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: primaryColor.withOpacity(0.1),
                          child: Text(
                            podcast.author.isNotEmpty
                                ? podcast.author[0].toUpperCase()
                                : 'S',
                            style: const TextStyle(
                              color: primaryColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                podcast.author,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Icon(
                                    Icons.access_time_rounded,
                                    size: 16,
                                    color: Colors.grey.shade600,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _formatDuration(podcast.durationSeconds),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Icon(
                                    Icons.calendar_today_rounded,
                                    size: 15,
                                    color: Colors.grey.shade600,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${podcast.publishedAt.day.toString().padLeft(2, '0')}/'
                                    '${podcast.publishedAt.month.toString().padLeft(2, '0')}/'
                                    '${podcast.publishedAt.year}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Chips
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      Chip(
                        avatar: const Icon(
                          Icons.category_rounded,
                          size: 18,
                          color: primaryColor,
                        ),
                        label: Text(
                          podcast.category,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        backgroundColor: const Color(0xFFEDE7FF),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 2,
                        ),
                      ),
                      Chip(
                        avatar: const Icon(
                          Icons.headphones_rounded,
                          size: 18,
                          color: Colors.blueAccent,
                        ),
                        label: Text(
                          '${_formatDuration(podcast.durationSeconds)} nghe',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        backgroundColor: const Color(0xFFE3F2FD),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 2,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),

                  // Giới thiệu
                  Text(
                    'Giới thiệu',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _shorten(podcast.description),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      height: 1.5,
                      color: Colors.grey.shade800,
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Nút play
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PlayerScreen(
                              podcast: podcast,
                              playlist: [podcast],
                              initialIndex: 0,
                              autoPlay: true,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.play_arrow_rounded, size: 26),
                      label: const Text(
                        'Tiếp tục nghe',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        elevation: 4,
                        shadowColor: primaryColor.withOpacity(0.6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
