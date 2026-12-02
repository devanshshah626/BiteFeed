import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../services/post_service.dart';
import '../views/composer/composer.dart';
import '../views/feed/widgets/feed_page.dart';
import '../views/map/map_page.dart';
import '../views/profile/profile_page.dart';

class SignedInApp extends StatefulWidget {
  const SignedInApp({
    super.key,
    required this.store,
    required this.theme,
    required this.onSignOut,
  });
  final PostService store;
  final ThemeData theme;
  final Future<void> Function() onSignOut;

  @override
  State<SignedInApp> createState() => _SignedInAppState();
}

class _SignedInAppState extends State<SignedInApp> {
  late final _router = GoRouter(
    initialLocation: '/feed',
    redirect: (_, state) => state.uri.path == '/' ? '/feed' : null,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => Scaffold(
          body: shell,
          floatingActionButton: FloatingActionButton(
            tooltip: 'Write review',
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => Composer(store: widget.store),
            ),
            child: const Icon(Icons.add),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: shell.currentIndex,
            onDestinationSelected: (index) => shell.goBranch(index),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.dynamic_feed_outlined),
                label: 'Feed',
              ),
              NavigationDestination(
                icon: Icon(Icons.map_outlined),
                label: 'Explore',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                label: 'Profile',
              ),
            ],
          ),
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/feed',
                builder: (_, _) => FeedPage(store: widget.store),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/map',
                builder: (_, _) => MapPage(store: widget.store),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (_, _) => ProfilePage(
                  store: widget.store,
                  onSignOut: widget.onSignOut,
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'BiteFeed',
    debugShowCheckedModeBanner: false,
    theme: widget.theme,
    routerConfig: _router,
  );
}
