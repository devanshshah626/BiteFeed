import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../models/post_model.dart';
import '../../../services/post_service.dart';
import '../../profile/widgets/star_rating_widget.dart';
import 'review_comments.dart';

class Post extends StatefulWidget {
  const Post({super.key, required this.data, required this.store});
  final PostModel data;
  final PostService store;

  @override
  State<Post> createState() => _PostState();
}

class _PostState extends State<Post> {
  late final _likes = widget.store.likesFor(widget.data.id);
  final _pending = <String>{};

  Future<void> _run(String action, Future<void> Function() update) async {
    setState(() => _pending.add(action));
    try {
      await update();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not update $action. Try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _pending.remove(action));
    }
  }

  Widget _mealPhoto(String photo) {
    try {
      return Image.memory(
        base64Decode(photo),
        height: 240,
        width: double.infinity,
        fit: BoxFit.cover,
        semanticLabel: 'Meal photo',
        errorBuilder: (_, _, _) => const Text('Meal photo unavailable'),
      );
    } on FormatException {
      return const Text('Meal photo unavailable');
    }
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.data;
    final store = widget.store;
    final theme = Theme.of(context);
    final isSaved = store.saved.contains('post:${post.id}');
    final isFollowing = store.following.contains(post.userId);
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  child: Text(
                    post.userName.characters.firstOrNull?.toUpperCase() ?? '?',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(post.restaurant, style: theme.textTheme.titleMedium),
                      Text(
                        '${post.userName} · ${DateFormat.yMMMd().format(post.reviewDate)}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (post.userId.isNotEmpty && post.userId != store.userId)
                  IconButton(
                    tooltip: isFollowing
                        ? 'Unfollow ${post.userName}'
                        : 'Follow ${post.userName}',
                    onPressed: _pending.contains('follow')
                        ? null
                        : () => _run(
                            'follow',
                            () => store.toggleFollow(post.userId),
                          ),
                    icon: Icon(
                      isFollowing
                          ? Icons.person_remove_outlined
                          : Icons.person_add_outlined,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (post.rating > 0)
              Semantics(
                label: '${post.rating.round()} out of 5 stars',
                child: StarRatingWidget(rating: post.rating.round()),
              ),
            const SizedBox(height: 4),
            Text(post.postBody, style: theme.textTheme.bodyLarge),
            if (post.photo case final photo?)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: _mealPhoto(photo),
                ),
              ),
            Row(
              children: [
                StreamBuilder<Set<String>>(
                  stream: _likes,
                  builder: (context, snapshot) {
                    final liked = store.cloud
                        ? snapshot.data?.contains(store.userId) ?? false
                        : store.liked.contains(post.id);
                    final count =
                        post.likes +
                        (snapshot.data?.length ??
                            (!store.cloud && liked ? 1 : 0));
                    return TextButton.icon(
                      onPressed: _pending.contains('like')
                          ? null
                          : () => _run(
                              'like',
                              () => store.toggleLike(post.id, !liked),
                            ),
                      icon: Icon(
                        liked ? Icons.favorite : Icons.favorite_border,
                      ),
                      label: Text('$count', semanticsLabel: '$count likes'),
                    );
                  },
                ),
                IconButton(
                  tooltip: 'Comments',
                  icon: const Icon(Icons.chat_bubble_outline),
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    useSafeArea: true,
                    isScrollControlled: true,
                    builder: (_) => ReviewComments(post: post, store: store),
                  ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: isSaved ? 'Remove bookmark' : 'Bookmark review',
                  onPressed: _pending.contains('bookmark')
                      ? null
                      : () => _run(
                          'bookmark',
                          () => store.toggleSaved('post:${post.id}'),
                        ),
                  icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_border),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
