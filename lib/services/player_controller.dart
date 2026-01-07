// lib/services/player_controller.dart
import 'package:flutter/material.dart';
import '../models/podcast.dart';

class PlayerState {
  final Podcast? current;
  final bool isPlaying;
  final Duration position;
  final Duration duration;

  const PlayerState({
    this.current,
    this.isPlaying = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
  });

  PlayerState copyWith({
    Podcast? current,
    bool? isPlaying,
    Duration? position,
    Duration? duration,
  }) {
    return PlayerState(
      current: current ?? this.current,
      isPlaying: isPlaying ?? this.isPlaying,
      position: position ?? this.position,
      duration: duration ?? this.duration,
    );
  }
}

class PlayerController {
  static final ValueNotifier<PlayerState> notifier =
      ValueNotifier<PlayerState>(const PlayerState());

  static void setPodcast(Podcast podcast, Duration duration) {
    notifier.value = PlayerState(
      current: podcast,
      isPlaying: true,
      position: Duration.zero,
      duration: duration,
    );
  }

  static void updatePosition(Duration position) {
    notifier.value = notifier.value.copyWith(position: position);
  }

  static void setPlaying(bool playing) {
    notifier.value = notifier.value.copyWith(isPlaying: playing);
  }

  static void clear() {
    notifier.value = const PlayerState();
  }
}
