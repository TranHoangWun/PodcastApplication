import 'package:flutter/material.dart';
import 'dart:math';

class AnimatedAudioWaveform extends StatefulWidget {
  final Color color;
  final double height;

  const AnimatedAudioWaveform({
    super.key,
    this.color = Colors.black,
    this.height = 90,
  });

  @override
  State<AnimatedAudioWaveform> createState() => _AnimatedAudioWaveformState();
}

class _AnimatedAudioWaveformState extends State<AnimatedAudioWaveform>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) {
          return CustomPaint(
            painter: _AudioWavePainter(
              color: widget.color,
              time: _controller.value,
            ),
          );
        },
      ),
    );
  }
}

class _AudioWavePainter extends CustomPainter {
  final Color color;
  final double time;

  _AudioWavePainter({required this.color, required this.time});

  @override
  void paint(Canvas canvas, Size size) {
   final centerY = size.height / 2;
const barWidth = 1.8;
const gap = 3.6;

final paint = Paint()
  ..color = color.withValues(alpha: 0.32)
  ..strokeCap = StrokeCap.round
  ..strokeWidth = barWidth;

for (double x = 0; x < size.width; x += barWidth + gap) {
  final nx = x / size.width;
  final dist = (nx - 0.5).abs();

  final envelope = exp(-pow(dist * 3.6, 2));
  final centerBoost = exp(-pow(dist * 11.0, 2));

  final microMotion =
      sin((nx * 8 + time) * 2 * pi) * 0.12 + 0.88;

  final secondary =
      sin((nx * 6 - time * 1.2) * 2 * pi) * 0.06 + 0.94;

  final barHeight =
      envelope *
      microMotion *
      secondary *
      (1 + centerBoost * 0.35) *
      size.height *
      0.95;

  canvas.drawLine(
    Offset(x, centerY - barHeight),
    Offset(x, centerY + barHeight),
    paint,
  );
}

  }

  @override
  bool shouldRepaint(covariant _AudioWavePainter oldDelegate) => true;
}
