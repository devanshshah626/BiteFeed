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
                    _DesktopNavigation(shell: shell, compose: compose),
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

class _DesktopNavigation extends StatelessWidget {
  const _DesktopNavigation({required this.shell, required this.compose});

  final StatefulNavigationShell shell;
  final VoidCallback compose;

  @override
  Widget build(BuildContext context) {
    const labels = ['Feed', 'Explore', 'Profile'];
    const icons = [
      Icons.dynamic_feed_outlined,
      Icons.map_outlined,
      Icons.person_outline,
    ];
    const ink = Color(0xff15382c);
    const paper = Color(0xfff6f7ed);

    return SizedBox(
      width: 216,
      child: Material(
        color: ink,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 32, 18, 16),
            children: [
              Row(
                children: [
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.restaurant_menu,
                    size: 23,
                    color: Color(0xffffb69d),
                  ),
                  const SizedBox(width: 9),
                  Text(
                    'BiteFeed',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(color: paper),
                  ),
                ],
              ),
              const SizedBox(height: 34),
              for (var index = 0; index < labels.length; index++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Semantics(
                    selected: shell.currentIndex == index,
                    child: ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      selected: shell.currentIndex == index,
                      selectedTileColor: const Color(0xff315548),
                      selectedColor: paper,
                      iconColor: const Color(0xffc3dacf),
                      textColor: const Color(0xffe2ece6),
                      leading: Icon(icons[index], size: 21),
                      title: Text(labels[index]),
                      onTap: () => shell.goBranch(index),
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xfff9c6b1),
                  foregroundColor: const Color(0xff452216),
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: compose,
                icon: const Icon(Icons.edit_outlined, size: 19),
                label: const Text('Write review'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
