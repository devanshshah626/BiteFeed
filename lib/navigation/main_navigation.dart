import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../services/post_service.dart';
import 'desktop_navigation.dart';
import '../views/composer/Composer.dart';
import '../views/feed/widgets/FeedPage.dart';
import '../views/map/MapPage.dart';
import '../views/profile/ProfilePage.dart';

class SignedInApp extends StatefulWidget {
  const SignedInApp({
    super.key,
    required this.store,
    required this.theme,
    required this.darkTheme,
    required this.themeMode,
    required this.onThemeChanged,
    required this.onSignOut,
  });
  final PostService store;
  final ThemeData theme;
  final ThemeData darkTheme;
  final ThemeMode themeMode;
  final Future<void> Function(bool) onThemeChanged;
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
        builder: (context, state, shell) => LayoutBuilder(
          builder: (context, constraints) {
            void compose() => showDialog<void>(
              context: context,
              builder: (_) => Composer(store: widget.store),
            );
            if (constraints.maxWidth >= 960) {
              return Scaffold(
                body: Row(
                  children: [
                    DesktopNavigation(shell: shell, compose: compose),
                    Expanded(child: shell),
                  ],
                ),
              );
            }
            return Scaffold(
              body: shell,
              floatingActionButton: FloatingActionButton(
                tooltip: 'Write review',
                onPressed: compose,
                child: const Icon(Icons.edit_outlined),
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
            );
          },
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
                  onThemeChanged: (dark) => widget.onThemeChanged(dark),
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
    darkTheme: widget.darkTheme,
    themeMode: widget.themeMode,
    routerConfig: _router,
  );
}
