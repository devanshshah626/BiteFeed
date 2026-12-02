import 'package:material_ui/material_ui.dart';

import '../../services/places_service.dart';
import '../../services/post_service.dart';
import '../feed/widgets/feed_page.dart';
import '../map/venue_sheet.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, required this.store, required this.onSignOut});
  final PostService store;
  final Future<void> Function() onSignOut;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  int _section = 0;
  String? _opening;
  bool _signingOut = false;

  Future<void> _signOut() async {
    setState(() => _signingOut = true);
    try {
      await widget.onSignOut();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not sign out. Try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _signingOut = false);
    }
  }

  Future<void> _open(String id) async {
    setState(() => _opening = id);
    try {
      final venue = await PlacesService.details(id);
      if (mounted) await showVenue(context, widget.store, venue);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Venue details require a connection.')),
        );
      }
    } finally {
      if (mounted) setState(() => _opening = null);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.store,
    builder: (context, _) {
      final store = widget.store;
      final places = store.saved
          .where((id) => id.startsWith('venue:'))
          .map((id) => id.substring(6))
          .toList();
      return Scaffold(
        appBar: AppBar(
          title: const Text('Profile'),
          actions: [
            TextButton(
              onPressed: _signingOut ? null : _signOut,
              child: const Text('Sign out'),
            ),
          ],
        ),
        body: Column(
          children: [
            ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text(store.userName),
              subtitle: Text(
                'Following ${store.following.length} · ${places.length} saved places',
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 0, label: Text('Reviews')),
                  ButtonSegment(value: 1, label: Text('Bookmarks')),
                  ButtonSegment(value: 2, label: Text('Places')),
                ],
                selected: {_section},
                onSelectionChanged: (value) =>
                    setState(() => _section = value.single),
              ),
            ),
            Expanded(
              child: _section == 2
                  ? places.isEmpty
                        ? const Center(
                            child: Text('Save a restaurant from Explore.'),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.only(bottom: 80),
                            itemCount: places.length,
                            itemBuilder: (context, index) {
                              final id = places[index];
                              final key = 'venue:$id';
                              final title =
                                  store.savedNames[key] ?? 'Saved restaurant';
                              return ListTile(
                                title: Text(title),
                                onTap: _opening == null
                                    ? () => _open(id)
                                    : null,
                                leading: const Icon(Icons.place_outlined),
                              );
                            },
                          )
                  : ReviewList(
                      key: ValueKey(_section),
                      store: store,
                      posts: store.posts
                          .where(
                            (post) => _section == 0
                                ? post.userId == store.userId
                                : store.saved.contains('post:${post.id}'),
                          )
                          .toList(),
                      empty: _section == 0
                          ? 'Your reviews appear here.'
                          : 'Bookmarked reviews appear here.',
                    ),
            ),
          ],
        ),
      );
    },
  );
}
