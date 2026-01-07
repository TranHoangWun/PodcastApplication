// lib/widgets/comment_sheet.dart
import 'package:flutter/material.dart';
import '../models/comment.dart';
import '../services/comment_service.dart';
import '../services/auth_service.dart';
import '../models/user_lite.dart';

class CommentSheet extends StatefulWidget {
  final int podcastId;

  const CommentSheet({super.key, required this.podcastId});

  @override
  State<CommentSheet> createState() => _CommentSheetState();
}

class _CommentSheetState extends State<CommentSheet> {
  final TextEditingController _controller = TextEditingController();
  bool _sending = false;
  late Future<List<Comment>> _futureComments;
  List<Comment> _comments = [];

  @override
  void initState() {
    super.initState();
    _futureComments = CommentService.getCommentsForPodcast(widget.podcastId)
        .then((list) {
          _comments = list;
          return list;
        });
  }

  // Future<void> _reload() async {
  //   final list = await CommentService.getCommentsForPodcast(widget.podcastId);
  //   if (!mounted) return;
  //   setState(() {
  //     _comments = list;
  //     _futureComments = Future.value(list);
  //   });
  // }

  Future<void> _sendComment() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;

    setState(() => _sending = true);

    final UserLite? user = await AuthService.getCurrentUser();
    if (!mounted) return;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bạn cần đăng nhập để bình luận')),
      );
      setState(() => _sending = false);
      return;
    }

    final newComment = await CommentService.addComment(
      podcastId: widget.podcastId,
      userId: user.id,
      body: text,
      username: user.username,
      fullName: '${user.firstName} ${user.lastName}',
    );

    _controller.clear();
    setState(() {
      _sending = false;
      if (newComment != null) {
        _comments = [newComment, ..._comments];
        _futureComments = Future.value(_comments);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      top: false,
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.8,
        child: Column(
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 8, bottom: 12),
              decoration: BoxDecoration(
                color: Colors.grey[400],
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  Text(
                    'Bình luận',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            // Danh sách comment
            Expanded(
              child: FutureBuilder<List<Comment>>(
                future: _futureComments,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting &&
                      _comments.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final comments = snapshot.data ?? _comments;
                  final total = comments.length;

                  if (comments.isEmpty) {
                    return const Center(child: Text('Chưa có bình luận nào.'));
                  }

                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '$total bình luận',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          itemCount: comments.length,
                          itemBuilder: (context, index) {
                            final c = comments[index];
                            return _CommentTile(comment: c);
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            const Divider(height: 1),

            // Ô nhập comment
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      maxLines: 3,
                      minLines: 1,
                      decoration: InputDecoration(
                        hintText: 'Thêm bình luận...',
                        filled: true,
                        fillColor: Colors.grey[100],
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _sending ? null : _sendComment,
                    icon: _sending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(
                            Icons.send_rounded,
                            color: Color(0xFF7F00FF),
                          ),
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

class _CommentTile extends StatelessWidget {
  final Comment comment;

  const _CommentTile({required this.comment});

  @override
  Widget build(BuildContext context) {
    final CommentUser user = comment.user; // kiểu non-null

    // ảnh đại diện
    Widget avatar;
    final String image = user.image ?? ''; // ép về String non-null

    if (image.isNotEmpty) {
      avatar = ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: Image.network(
          image,
          width: 36,
          height: 36,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _fallbackAvatar(),
        ),
      );
    } else {
      avatar = _fallbackAvatar();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          avatar,
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.fullName.isNotEmpty
                        ? user.fullName
                        : user.username,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    comment.body,
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          Column(
            children: [
              Icon(
                Icons.favorite_border_rounded,
                size: 18,
                color:
                    comment.likes > 0 ? Colors.pinkAccent : Colors.grey,
              ),
              const SizedBox(height: 2),
              Text(
                '${comment.likes}',
                style: TextStyle(
                  fontSize: 11,
                  color: comment.likes > 0
                      ? Colors.pinkAccent
                      : Colors.grey,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _fallbackAvatar() {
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
}
