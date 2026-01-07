// lib/screens/podcast/favorite_screen.dart
import 'package:flutter/material.dart';
import 'your_likes_screen.dart'; // màn con mới

class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFFF5F5F5);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        titleSpacing: 16,
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Image.asset(
          'assets/images/logo2.png',
          height: 28,
          fit: BoxFit.contain,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Bộ sưu tập của bạn',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          _LibraryItem(
            icon: Icons.favorite_rounded,
            title: 'Podcast đã thích',
            subtitle: 'Các tập bạn đã đánh dấu yêu thích',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const YourLikesScreen()),
              );
            },
          ),

          const SizedBox(height: 12),

          _LibraryItem(
            icon: Icons.history_rounded,
            title: 'Đã nghe gần đây',
            subtitle: 'Các tập bạn vừa nghe',
            onTap: () {
              // TODO: màn recent nếu muốn
            },
          ),

          const SizedBox(height: 12),

          _LibraryItem(
            icon: Icons.download_rounded,
            title: 'Đã tải xuống',
            subtitle: 'Những tập có sẵn offline',
            onTap: () {
              // TODO: màn downloads nếu có
            },
          ),
        ],
      ),
    );
  }
}

class _LibraryItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _LibraryItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFF7F00FF).withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: const Color(0xFF7F00FF)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
