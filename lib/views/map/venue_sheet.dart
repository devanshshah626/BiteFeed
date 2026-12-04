import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/venue.dart';
import '../../services/notification_service.dart';
import '../../services/post_service.dart';
import '../composer/Composer.dart';
import '../feed/widgets/Post.dart';

Future<void> showVenue(BuildContext context, PostService store, Venue venue) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _VenueSheet(store: store, venue: venue),
    );

class _VenueSheet extends StatefulWidget {
  const _VenueSheet({required this.store, required this.venue});
  final PostService store;
  final Venue venue;

  @override
  State<_VenueSheet> createState() => _VenueSheetState();
}

class _VenueSheetState extends State<_VenueSheet> {
  bool _busy = false;

  Future<void> _run(Future<String?> Function() action) async {
    setState(() => _busy = true);
    String? message;
    try {
      message = await action();
    } catch (_) {
      message = 'Could not complete this action. Try again.';
    }
    if (mounted) {
      setState(() => _busy = false);
      if (message != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.store,
    builder: (context, _) {
      final store = widget.store;
      final venue = widget.venue;
      final saved = store.saved.contains('venue:${venue.id}');
      final reviews = store.posts.where((post) => post.placeId == venue.id);
      return FractionallySizedBox(
        heightFactor: .78,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(venue.name, style: Theme.of(context).textTheme.headlineSmall),
            Text(venue.address),
            if (venue.hours.isNotEmpty)
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: const Text('Opening hours'),
                children: venue.hours
                    .map((day) => ListTile(dense: true, title: Text(day)))
                    .toList(),
              ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonal(
                  onPressed: _busy
                      ? null
                      : () => _run(() async {
                          await store.toggleVenue(venue.id, venue.name);
                          return null;
                        }),
                  child: Text(saved ? 'Remove saved place' : 'Save place'),
                ),
                OutlinedButton(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => Composer(store: store, venue: venue),
                  ),
                  child: const Text('Review this place'),
                ),
                OutlinedButton(
                  onPressed: _busy
                      ? null
                      : () => _run(() async {
                          final opened = await launchUrl(
                            Uri.https('www.google.com', '/maps/dir/', {
                              'api': '1',
                              'destination': '${venue.lat},${venue.lng}',
                            }),
                            mode: LaunchMode.externalApplication,
                          );
                          return opened
                              ? null
                              : 'Directions could not be opened.';
                        }),
                  child: const Text('Directions'),
                ),
                if (saved && NotificationService.supported)
                  OutlinedButton(
                    onPressed: _busy
                        ? null
                        : () => _run(
                            () async =>
                                await NotificationService.remind(
                                  store.userId,
                                  venue.id,
                                  venue.name,
                                )
                                ? 'Review reminder set for about 3 hours from now.'
                                : 'Allow notifications to set a reminder.',
                          ),
                    child: const Text('I visited · Remind me'),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text('Reviews', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (reviews.isEmpty) const Text('No reviews for this place yet.'),
            for (final review in reviews)
              Post(key: ValueKey(review.id), data: review, store: store),
          ],
        ),
      );
    },
  );
}
