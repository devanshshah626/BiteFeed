import 'package:material_ui/material_ui.dart';

import '../../../models/post_model.dart';
import '../../../services/post_service.dart';
import 'post.dart';

class FeedPage extends StatefulWidget {
  const FeedPage({super.key, required this.store});
  final PostService store;

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  bool _followingOnly = false;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.store,
    builder: (context, _) {
      final store = widget.store;
      final posts = _followingOnly
          ? store.posts
                .where((post) => store.following.contains(post.userId))
                .toList()
          : store.posts;
      return Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1020),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 30, 20, 12),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final wide = constraints.maxWidth >= 560;
                        final theme = Theme.of(context);
                        return SizedBox(
                          width: double.infinity,
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.end,
                            spacing: 18,
                            runSpacing: 10,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Latest reviews',
                                    style: wide
                                        ? theme.textTheme.displaySmall
                                        : theme.textTheme.headlineMedium,
                                  ),
                                  if (!store.cloud)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: Text(
                                        'Local demo · Reviews stay on this device',
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              color: theme
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                      ),
                                    ),
                                ],
                              ),
                              FilterChip(
                                avatar: const Icon(
                                  Icons.people_outline,
                                  size: 18,
                                ),
                                label: const Text('Following'),
                                selected: _followingOnly,
                                onSelected: (value) =>
                                    setState(() => _followingOnly = value),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              if (store.error case final error?)
                Padding(padding: const EdgeInsets.all(8), child: Text(error)),
              if (store.newReviews > 0)
                ListTile(
                  leading: const Icon(Icons.notifications_outlined),
                  title: Text(
                    store.newReviews == 1
                        ? 'A new review was posted'
                        : '${store.newReviews} new reviews were posted',
                  ),
                  trailing: IconButton(
                    tooltip: 'Dismiss feed update',
                    onPressed: store.dismissFeedUpdate,
                    icon: const Icon(Icons.close),
                  ),
                ),
              Expanded(
                child: store.ready
                    ? ReviewList(
                        store: store,
                        posts: posts,
                        empty: _followingOnly
                            ? 'Follow a diner to see their reviews here.'
                            : 'Be the first to share a bite.',
                      )
                    : const Center(child: CircularProgressIndicator()),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class ReviewList extends StatelessWidget {
  const ReviewList({
    super.key,
    required this.store,
    required this.posts,
    required this.empty,
  });
  final PostService store;
  final List<PostModel> posts;
  final String empty;

  @override
  Widget build(BuildContext context) {
    if (posts.isEmpty) {
      return Center(
        child: Padding(padding: const EdgeInsets.all(24), child: Text(empty)),
      );
    }
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1020),
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 88),
          itemCount: posts.length,
          findChildIndexCallback: (key) {
            final index = posts.indexWhere(
              (post) => post.id == (key as ValueKey<String>).value,
            );
            return index < 0 ? null : index;
          },
          itemBuilder: (context, index) => Post(
            key: ValueKey(posts[index].id),
            data: posts[index],
            store: store,
          ),
        ),
      ),
    );
  }
}
