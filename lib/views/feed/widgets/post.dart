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
    final scheme = theme.colorScheme;
    final demoPhoto = store.cloud
        ? null
        : switch (post.id) {
            'demo-1' => 'assets/images/demo-ramen.jpg',
            'demo-2' => 'assets/images/demo-duck.jpg',
            _ => null,
          };
    final photo = post.photo;
    final visual = photo != null
        ? _mealPhoto(photo)
        : demoPhoto == null
        ? null
        : Image.asset(
            demoPhoto,
            fit: BoxFit.cover,
            semanticLabel: post.id == 'demo-1'
                ? 'Spicy miso ramen'
                : 'Duck confit',
          );
    final details = Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 17,
                backgroundColor: scheme.secondaryContainer,
                foregroundColor: scheme.onSecondaryContainer,
                child: Text(
                  post.userName.characters.firstOrNull?.toUpperCase() ?? '?',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(post.restaurant, style: theme.textTheme.titleLarge),
                    Text(
                      '${post.userName} · ${DateFormat.yMMMd().format(post.reviewDate)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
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
          Text(
            post.postBody,
            style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
          ),
          const SizedBox(height: 8),
          Divider(height: 1, color: scheme.outlineVariant),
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
                    icon: Icon(liked ? Icons.favorite : Icons.favorite_border),
                    label: Text('$count', semanticsLabel: '$count likes'),
                  );
                },
              ),
              IconButton(
                tooltip: 'Comments',
                icon: const Icon(Icons.chat_bubble_outline),
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  useRootNavigator: true,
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
    );
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 14),
      child: visual == null
          ? details
          : LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth >= 620) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: SizedBox(
                            width: constraints.maxWidth * .38,
                            height: 188,
                            child: visual,
                          ),
                        ),
                      ),
                      Expanded(child: details),
                    ],
                  );
                }
                return Column(
                  children: [
                    AspectRatio(aspectRatio: 2, child: visual),
                    details,
                  ],
                );
              },
            ),
    );
  }
}
