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
        appBar: AppBar(
          title: const Text('BiteFeed'),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilterChip(
                label: const Text('Following'),
                selected: _followingOnly,
                onSelected: (value) => setState(() => _followingOnly = value),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            if (!store.cloud)
              const Padding(
                padding: EdgeInsets.all(8),
                child: Text('Local demo · Reviews stay on this device'),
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
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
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
