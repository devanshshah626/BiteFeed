import 'package:material_ui/material_ui.dart';

import '../../services/places_service.dart';
import '../../services/post_service.dart';
import '../feed/widgets/feed_page.dart';
import '../map/venue_sheet.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({
    super.key,
    required this.store,
    required this.onSignOut,
    required this.onThemeChanged,
  });
  final PostService store;
  final Future<void> Function() onSignOut;
  final Future<void> Function(bool) onThemeChanged;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  int _section = 0;
  String? _opening;
  bool _signingOut = false;
  bool _savingProfile = false;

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

  Future<void> _editProfile() async {
    final store = widget.store;
    final fields = GlobalKey<FormState>();
    var name = store.userName;
    var bio = store.bio;
    final changes = await showDialog<(String, String)>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit profile'),
        scrollable: true,
        content: Form(
          key: fields,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: name,
                maxLength: 150,
                decoration: const InputDecoration(labelText: 'Display name'),
                onChanged: (value) => name = value.trim(),
                validator: (value) =>
                    value!.trim().isEmpty ? 'Enter a name' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: bio,
                maxLength: 200,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Bio'),
                onChanged: (value) => bio = value.trim(),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (fields.currentState!.validate()) {
                Navigator.pop(context, (name, bio));
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (!mounted || changes == null) return;
    setState(() => _savingProfile = true);
    try {
      await store.updateProfile(changes.$1, changes.$2);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save your profile. Try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _savingProfile = false);
    }
  }

  Future<void> _open(String id) async {
    setState(() => _opening = id);
    try {
      final venue = id.startsWith('community:')
          ? await widget.store.restaurantDetails(id)
          : await PlacesService.details(id);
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
      final dark = Theme.of(context).brightness == Brightness.dark;
      return Scaffold(
        appBar: AppBar(
          title: Text(
            'Profile',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          actions: [
            IconButton(
              tooltip: dark ? 'Switch to light mode' : 'Switch to dark mode',
              onPressed: () async {
                try {
                  await widget.onThemeChanged(!dark);
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Could not save the theme preference.'),
                      ),
                    );
                  }
                }
              },
              icon: Icon(
                dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              ),
            ),
            TextButton(
              onPressed: _signingOut ? null : _signOut,
              child: const Text('Sign out'),
            ),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 730),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Column(
                children: [
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ListTile(
                            leading: CircleAvatar(
                              child: Text(
                                store.userName.characters.firstOrNull
                                        ?.toUpperCase() ??
                                    '?',
                              ),
                            ),
                            title: Text(
                              store.userName,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            trailing: IconButton(
                              tooltip: 'Edit profile',
                              onPressed: store.ready && !_savingProfile
                                  ? _editProfile
                                  : null,
                              icon: const Icon(Icons.edit_outlined),
                            ),
                            subtitle: Text(
                              'Following ${store.following.length} · ${places.length} saved places',
                            ),
                          ),
                          if (store.bio.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                              child: Text(store.bio),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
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
                                  child: Text(
                                    'Save a restaurant from Explore.',
                                  ),
                                )
                              : ListView.builder(
                                  padding: const EdgeInsets.only(bottom: 80),
                                  itemCount: places.length,
                                  itemBuilder: (context, index) {
                                    final id = places[index];
                                    final key = 'venue:$id';
                                    final title =
                                        store.savedNames[key] ??
                                        'Saved restaurant';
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
            ),
          ),
        ),
      );
    },
  );
}
