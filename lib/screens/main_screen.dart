// lib/screens/main_screen.dart
import 'package:flutter/material.dart';
import 'package:summerpodcast/screens/podcast/podcast_detail_screen.dart';
import 'package:summerpodcast/services/audio_service.dart';
import '../services/player_controller.dart';
import 'podcast/home_podcast_screen.dart';
import 'podcast/explore_screen.dart';
import 'podcast/favorite_screen.dart';
import 'podcast/player_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final _pages = const [HomePodcastScreen(), ExploreScreen(), FavoriteScreen()];

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF7F00FF);

    return Scaffold(
      body: Column(
        children: [
          Expanded(child: _pages[_currentIndex]),
          // Mini player
          ValueListenableBuilder<PlayerState>(
            valueListenable: PlayerController.notifier,
            builder: (context, state, _) {
              if (state.current == null) return const SizedBox.shrink();

              final podcast = state.current!;
              final pos = state.position;
              final dur = state.duration.inSeconds == 0
                  ? Duration(seconds: podcast.durationSeconds)
                  : state.duration;

              final progress = dur.inSeconds == 0
                  ? 0.0
                  : pos.inSeconds / dur.inSeconds;

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PlayerScreen(
                        podcast: podcast,
                        playlist: [podcast],
                        initialIndex: 0,
                        autoPlay: state.isPlaying,
                      ),
                    ),
                  );
                },

                child: Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF161B22),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                        offset: Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      LinearProgressIndicator(
                        value: progress.clamp(0.0, 1.0),
                        backgroundColor: Colors.white10,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Colors.deepPurpleAccent,
                        ),
                        minHeight: 2,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: SizedBox(
                              width: 44,
                              height: 44,
                              child: networkOrLogo(
                                podcast.imageUrl,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),

                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  podcast.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        podcast.author,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${_fmt(pos)} / ${_fmt(dur)}',
                                      style: const TextStyle(
                                        color: Colors.white54,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              state.isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              color: Colors.white,
                            ),
                            onPressed: () {
                              PlayerController.setPlaying(!state.isPlaying);
                              // TODO: play/pause audio thực
                            },
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.close_rounded,
                              color: Colors.white70,
                              size: 18,
                            ),
                            onPressed: () async {
                              await AudioService.player.stop(); // dừng hẳn
                              PlayerController.clear(); // xóa state → mini player ẩn
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: primaryColor,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Trang chủ',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.explore_rounded),
            label: 'Khám phá',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.library_music_rounded),
            label: 'Thư viện',
          ),
        ],
      ),
    );
  }
}
