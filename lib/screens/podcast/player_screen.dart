// lib/screens/podcast/player_screen.dart
import 'package:flutter/material.dart';
import 'package:summerpodcast/screens/podcast/podcast_detail_screen.dart';
import '../../models/podcast.dart';
import '../../services/player_controller.dart';
import '../../services/auth_service.dart';
import '../../services/local_storage_service.dart';
import '../../widgets/comment_sheet.dart';
import '../../services/audio_service.dart';

class PlayerScreen extends StatefulWidget {
  final Podcast podcast;
  final List<Podcast>? playlist;
  final int? initialIndex;
  final bool autoPlay;

  const PlayerScreen({
    super.key,
    required this.podcast,
    this.playlist,
    this.initialIndex,
    this.autoPlay = false,
  });

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  late Podcast _currentPodcast;
  late int _currentIndex;

  bool _isPlaying = false;
  Duration _position = Duration.zero;

  int? _userId;
  bool _isFavorite = false;

  Duration get _duration => Duration(seconds: _currentPodcast.durationSeconds);

  bool get _hasPlaylist =>
      widget.playlist != null && widget.playlist!.isNotEmpty;

  bool get _canPrev => _hasPlaylist && _currentIndex > 0;
  bool get _canNext =>
      _hasPlaylist && _currentIndex < widget.playlist!.length - 1;

  @override
  void initState() {
    super.initState();

    _currentPodcast = widget.podcast;
    _currentIndex = widget.initialIndex ?? 0;

    final d = Duration(seconds: _currentPodcast.durationSeconds);
    PlayerController.setPodcast(_currentPodcast, d);

    AudioService.player.setUrl(_currentPodcast.audioUrl);

    // lắng nghe vị trí để cập nhật UI + mini player
    AudioService.player.positionStream.listen((pos) {
      if (!mounted) return;
      setState(() {
        _position = pos;
      });
      PlayerController.updatePosition(pos);
    });

    _isPlaying = widget.autoPlay;
    if (_isPlaying) {
      AudioService.player.play();
      PlayerController.setPlaying(true);
    } else {
      PlayerController.setPlaying(false);
    }

    _initFavorite();
  }

  Future<void> _initFavorite() async {
    final user = await AuthService.getCurrentUser();
    if (!mounted || user == null) return;
    final favIds = await LocalStorageService.getFavoritePodcastIds(user.id);
    setState(() {
      _userId = user.id;
      _isFavorite = favIds.contains(_currentPodcast.id);
    });
  }

  Future<void> _toggleFavorite() async {
    if (_userId == null) return;
    await LocalStorageService.toggleFavoritePodcast(
      _userId!,
      _currentPodcast.id,
    );
    final favIds = await LocalStorageService.getFavoritePodcastIds(_userId!);
    setState(() {
      _isFavorite = favIds.contains(_currentPodcast.id);
    });
  }

  String _format(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _togglePlay() async {
    setState(() {
      _isPlaying = !_isPlaying;
    });
    if (_isPlaying) {
      await AudioService.player.play();
    } else {
      await AudioService.player.pause();
    }
    PlayerController.setPlaying(_isPlaying);
  }

  void _onSeek(double value) async {
    final newPos = Duration(seconds: value.toInt());
    setState(() {
      _position = newPos;
    });
    PlayerController.updatePosition(newPos);
    await AudioService.player.seek(newPos);
  }

  void _changeToPodcast(Podcast next, int newIndex) async {
    setState(() {
      _currentPodcast = next;
      _currentIndex = newIndex;
      _position = Duration.zero;
      _isPlaying = true;
    });
    final d = Duration(seconds: _currentPodcast.durationSeconds);
    PlayerController.setPodcast(_currentPodcast, d);
    await AudioService.player.setUrl(_currentPodcast.audioUrl);
    await AudioService.player.play();
    PlayerController.setPlaying(true);
    _initFavorite();
  }

  void _playPrev() {
    if (!_canPrev) return;
    final newIndex = _currentIndex - 1;
    final next = widget.playlist![newIndex];
    _changeToPodcast(next, newIndex);
  }

  void _playNext() {
    if (!_canNext) return;
    final newIndex = _currentIndex + 1;
    final next = widget.playlist![newIndex];
    _changeToPodcast(next, newIndex);
  }

  @override
  Widget build(BuildContext context) {
    final podcast = _currentPodcast;

    return Scaffold(
      backgroundColor: const Color(0xFF050B18),
      body: SafeArea(
        child: Column(
          children: [
            // App bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: Colors.white,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'Đang phát',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(
                      Icons.more_vert_rounded,
                      color: Colors.white70,
                    ),
                    onPressed: () {},
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // Ảnh
            Expanded(
              child: Center(
                child: Hero(
                  tag: 'podcast_${podcast.id}',
                  child: Container(
                    width: 260,
                    height: 260,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(32),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.deepPurple.withOpacity(0.4),
                          blurRadius: 30,
                          offset: const Offset(0, 20),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(32),
                      child: networkOrLogo(podcast.imageUrl, fit: BoxFit.cover),
                    ),
                  ),
                ),
              ),
            ),

            // Title + author
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  Text(
                    podcast.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    podcast.author,
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),

            // Slider + thời gian
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              child: Column(
                children: [
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 4,
                      activeTrackColor: Colors.deepPurpleAccent,
                      inactiveTrackColor: Colors.white24,
                      thumbColor: Colors.white,
                      overlayColor: Colors.deepPurple.withOpacity(0.2),
                    ),
                    child: Slider(
                      min: 0,
                      max: _duration.inSeconds.toDouble(),
                      value: _position.inSeconds
                          .clamp(0, _duration.inSeconds)
                          .toDouble(),
                      onChanged: _onSeek,
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _format(_position),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        _format(_duration),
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

            const SizedBox(height: 12),

            // Favorite + bình luận
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: _toggleFavorite,
                    icon: Icon(
                      _isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: _isFavorite ? Colors.pinkAccent : Colors.white70,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.white,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(24),
                          ),
                        ),
                        builder: (_) => CommentSheet(podcastId: podcast.id),
                      );
                    },
                    icon: const Icon(
                      Icons.mode_comment_outlined,
                      color: Colors.white70,
                      size: 20,
                    ),
                    label: const Text(
                      'Bình luận',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // Nút điều khiển
            Padding(
              padding: const EdgeInsets.fromLTRB(26, 0, 26, 26),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    iconSize: 26,
                    icon: const Icon(Icons.skip_previous_rounded),
                    color: _canPrev ? Colors.white : Colors.white24,
                    onPressed: _canPrev ? _playPrev : null,
                  ),
                  IconButton(
                    iconSize: 24,
                    icon: const Icon(Icons.replay_10_rounded),
                    color: Colors.white,
                    onPressed: () {
                      final newPos = _position - const Duration(seconds: 10);
                      _onSeek(newPos.inSeconds.toDouble());
                    },
                  ),
                  Container(
                    width: 64,
                    height: 64,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [Color(0xFF7F00FF), Color(0xFFE100FF)],
                      ),
                    ),
                    child: IconButton(
                      iconSize: 34,
                      icon: Icon(
                        _isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: Colors.white,
                      ),
                      onPressed: _togglePlay,
                    ),
                  ),
                  IconButton(
                    iconSize: 24,
                    icon: const Icon(Icons.forward_10_rounded),
                    color: Colors.white,
                    onPressed: () {
                      final newPos = _position + const Duration(seconds: 10);
                      _onSeek(newPos.inSeconds.toDouble());
                    },
                  ),
                  IconButton(
                    iconSize: 26,
                    icon: const Icon(Icons.skip_next_rounded),
                    color: _canNext ? Colors.white : Colors.white24,
                    onPressed: _canNext ? _playNext : null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
