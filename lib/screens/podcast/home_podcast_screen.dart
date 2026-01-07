import 'package:flutter/material.dart';
import 'package:summerpodcast/screens/podcast/player_screen.dart';
import '../../models/podcast.dart';
import '../../services/podcast_service.dart';
import '../../services/auth_service.dart';
import '../../services/local_storage_service.dart';
import '../../widgets/podcast_item.dart';
import '../auth/login_screen.dart';
import '../auth/profile_screen.dart';
import 'podcast_detail_screen.dart';

class HomePodcastScreen extends StatefulWidget {
  const HomePodcastScreen({super.key});

  @override
  State<HomePodcastScreen> createState() => _HomePodcastScreenState();
}

class _HomePodcastScreenState extends State<HomePodcastScreen> {
  late Future<List<Podcast>> _futurePodcasts;
  String _searchText = '';
  final _searchController = TextEditingController();
  int _selectedCategoryIndex = 0;

  final List<String> _categories = [
    'Tất cả',
    'News',
    'Tech',
    'Business',
    'Education',
    'Lifestyle',
    'Lofi',
    'Coffee',
    'Health',
    'Comedy',
    'Self-Improvement',
  ];

  // Đã nghe gần đây
  List<Podcast> _recent = [];
  bool _loadingRecent = true;

  @override
  void initState() {
    super.initState();
    _futurePodcasts = PodcastService.getPodcasts();
    _loadRecent();
  }

  Future<void> _loadRecent() async {
    final user = await AuthService.getCurrentUser();
    if (!mounted) return;

    if (user == null) {
      setState(() {
        _recent = [];
        _loadingRecent = false;
      });
      return;
    }

    final recentIds = await LocalStorageService.getRecentPodcastIds(user.id);
    final all = await PodcastService.getPodcasts(); // dùng cache
    final recent = all.where((p) => recentIds.contains(p.id)).toList();

    setState(() {
      _recent = recent;
      _loadingRecent = false;
    });
  }

  Future<void> _refresh() async {
    setState(() {
      _futurePodcasts = PodcastService.getPodcasts();
    });
    await _loadRecent();
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  List<Podcast> _filter(List<Podcast> list) {
    var result = list;

    // filter theo search
    if (_searchText.isNotEmpty) {
      final lower = _searchText.toLowerCase();
      result = result
          .where(
            (p) =>
                p.title.toLowerCase().contains(lower) ||
                p.author.toLowerCase().contains(lower),
          )
          .toList();
    }

    // filter theo category đã chọn (trừ "Tất cả")
    if (_selectedCategoryIndex > 0) {
      final selectedCat = _categories[_selectedCategoryIndex];
      result = result.where((p) => p.category == selectedCat).toList();
    }

    return result;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget buildUserAvatarSmall() {
    return CircleAvatar(
      radius: 18,
      backgroundColor: const Color(0xFF7F00FF),
      child: ClipOval(
        child: Image.asset(
          'assets/images/avatar.jpg',
          fit: BoxFit.cover,
          width: 36,
          height: 36,
        ),
      ),
    );
  }

  // Helper dùng logo khi ảnh lỗi / rỗng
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        titleSpacing: 16,
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Image.asset(
          'assets/images/logo2.png',
          height: 28,
          fit: BoxFit.contain,
        ),
        actions: [
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              child: buildUserAvatarSmall(),
            ),
          ),
          IconButton(
            tooltip: 'Đăng xuất',
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<Podcast>>(
          future: _futurePodcasts,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: Text(
                  'Có lỗi xảy ra khi tải podcast',
                  style: TextStyle(color: Colors.red[400]),
                ),
              );
            }

            final allData = snapshot.data ?? [];
            final filtered = _filter(allData);

            if (filtered.isEmpty) {
              return const Center(child: Text('Không tìm thấy podcast nào'));
            }

            final todayPick = filtered.first;
            final suggestions = filtered.length > 1
                ? filtered.sublist(1)
                : <Podcast>[];

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                const SizedBox(height: 8),

                // Thanh tìm kiếm
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Tìm kiếm podcast, chủ đề...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 0,
                      horizontal: 0,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchText = value;
                    });
                  },
                ),

                const SizedBox(height: 16),

                // Banner "Hôm nay nghe gì?"
                _TodayBanner(
                  podcast: todayPick,
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PodcastDetailScreen(podcast: todayPick),
                      ),
                    );
                    _loadRecent();
                  },
                ),

                const SizedBox(height: 18),

                // Đề xuất cho bạn (Trending)
                Text(
                  'Đề xuất cho bạn',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                FutureBuilder<List<Podcast>>(
                  future: PodcastService.getTrending(),
                  builder: (context, snap) {
                    if (snap.connectionState == ConnectionState.waiting) {
                      return const SizedBox(
                        height: 120,
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    if (snap.hasError || !snap.hasData) {
                      return const SizedBox.shrink();
                    }

                    final trending = snap.data!;
                    if (trending.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    return SizedBox(
                      height: 150,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: trending.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final p = trending[index];
                          return SizedBox(
                            width: 210,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        PodcastDetailScreen(podcast: p),
                                  ),
                                );
                                _loadRecent();
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Colors.black12,
                                      blurRadius: 8,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius:
                                          const BorderRadius.horizontal(
                                            left: Radius.circular(16),
                                          ),
                                      child: SizedBox(
                                        width: 80,
                                        height: double.infinity,
                                        child: networkOrLogo(
                                          p.imageUrl,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.all(8),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              p.title,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              p.author,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: Colors.grey[600],
                                              ),
                                            ),
                                            const Spacer(),
                                            Text(
                                              '${p.durationSeconds ~/ 60} phút',
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: Colors.grey[600],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),

                const SizedBox(height: 18),

                // Danh mục
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    padding: const EdgeInsets.only(right: 4),
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final selected = index == _selectedCategoryIndex;
                      return ChoiceChip(
                        label: Text(_categories[index]),
                        selected: selected,
                        onSelected: (_) {
                          setState(() {
                            _selectedCategoryIndex = index;
                          });
                        },
                        selectedColor: const Color(0xFF7F00FF),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : Colors.black87,
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 18),

                // Playlist dành cho bạn
                if (suggestions.isNotEmpty) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Playlist dành cho bạn',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () {},
                        child: const Text(
                          'Xem tất cả',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 210,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: suggestions.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final podcast = suggestions[index];
                        return SizedBox(
                          width: 170,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(24),
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      PodcastDetailScreen(podcast: podcast),
                                ),
                              );
                              _loadRecent();
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 8,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Ảnh
                                  ClipRRect(
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(24),
                                      topRight: Radius.circular(24),
                                    ),
                                    child: AspectRatio(
                                      aspectRatio: 16 / 10,
                                      child: networkOrLogo(
                                        podcast.imageUrl,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  // Text + info
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            podcast.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            podcast.author,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                          const Spacer(),
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.access_time,
                                                size: 12,
                                                color: Colors.grey,
                                              ),
                                              const SizedBox(width: 3),
                                              Text(
                                                '${podcast.durationSeconds ~/ 60} ph',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: Colors.grey[600],
                                                ),
                                              ),
                                              const Spacer(),
                                              const CircleAvatar(
                                                radius: 13,
                                                backgroundColor: Color(
                                                  0xFF7F00FF,
                                                ),
                                                child: Icon(
                                                  Icons.play_arrow_rounded,
                                                  size: 18,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 18),
                ],

                // Kênh phổ biến
                Text(
                  'Kênh phổ biến',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                if (filtered.isEmpty)
                  const Text(
                    'Chưa có kênh nào trong danh mục này.',
                    style: TextStyle(fontSize: 13, color: Colors.grey),
                  )
                else
                  SizedBox(
                    height: 60,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: filtered.length.clamp(0, 6),
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final p = filtered[index];
                        return Chip(
                          avatar: CircleAvatar(
                            backgroundColor: const Color(0xFF7F00FF),
                            child: Text(
                              p.author.isNotEmpty
                                  ? p.author[0].toUpperCase()
                                  : 'S',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          label: Text(p.author),
                          backgroundColor: Colors.white,
                        );
                      },
                    ),
                  ),

                const SizedBox(height: 18),

                // Đã nghe gần đây
                Text(
                  'Đã nghe gần đây',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                if (_loadingRecent)
                  const Center(child: CircularProgressIndicator())
                else if (_recent.isEmpty)
                  const Text(
                    'Chưa có tập nào, hãy bắt đầu nghe một podcast nhé!',
                    style: TextStyle(fontSize: 13, color: Colors.grey),
                  )
                else
                  Column(
                    children: [
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _recent.length,
                        // itemBuilder: (context, index) {
                        //   final podcast = _recent[index];
                        //   return Padding(
                        //     padding: const EdgeInsets.only(bottom: 4),
                        //     child: PodcastItem(
                        //       podcast: podcast,
                        //       onTap: () async {
                        //         await Navigator.push(
                        //           context,
                        //           MaterialPageRoute(
                        //             builder: (_) =>
                        //                 PodcastDetailScreen(podcast: podcast),
                        //           ),
                        //         );
                        //         _loadRecent();
                        //       },
                        //     ),
                        //   );
                        // },
                        itemBuilder: (context, index) {
                          final podcast = _recent[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: PodcastItem(
                              podcast: podcast,
                              onTap: () async {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => PlayerScreen(
                                      podcast: podcast,
                                      playlist:
                                          _recent, // toàn bộ danh sách đã nghe
                                      initialIndex: index, // vị trí hiện tại
                                      autoPlay: true,
                                    ),
                                  ),
                                );
                                _loadRecent();
                              },
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 4),
                    ],
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Banner hôm nay nghe gì
class _TodayBanner extends StatelessWidget {
  final Podcast podcast;
  final VoidCallback onTap;

  const _TodayBanner({required this.podcast, required this.onTap});

  String _formatDuration(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 150,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            colors: [Color(0xFF7F00FF), Color(0xFFE100FF)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 12,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            // Text bên trái
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 14, 18),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Hôm nay nghe gì?',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          podcast.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          podcast.author,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const Icon(
                          Icons.access_time,
                          size: 13,
                          color: Colors.white70,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _formatDuration(podcast.durationSeconds),
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Ảnh / logo bên phải
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
              child: SizedBox(
                width: 120,
                height: double.infinity,
                child: (podcast.imageUrl.isEmpty)
                    ? const _BannerLogo()
                    : Image.network(
                        podcast.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const _BannerLogo(),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BannerLogo extends StatelessWidget {
  const _BannerLogo();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white.withOpacity(0.10),
      alignment: Alignment.center,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Image.asset('assets/images/logo.png', fit: BoxFit.contain),
      ),
    );
  }
}
