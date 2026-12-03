import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:bite_feed/views/feed/widgets/FeedPage.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:bite_feed/views/map/MapPage.dart';

import '../views/profile/ProfilePage.dart';
import '../views/auth/login_view.dart';
import '../repositories/auth_repository.dart';

final _authRepository = AuthRepository();
final _authStateNotifier = AuthStateNotifier(_authRepository.authStateChanges);

final GoRouter appRouter = GoRouter(
  initialLocation: '/login',
  refreshListenable: _authStateNotifier,
  redirect: (context, state) {
    final isSignedIn = _authRepository.currentUser != null;
    final isOnLoginPage = state.matchedLocation == '/login';

    if (!isSignedIn && !isOnLoginPage) return '/login';
    if (isSignedIn && isOnLoginPage) return '/feed';
    return null;
  },
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginView()),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainNavigationPage(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/feed', builder: (context, state) => FeedPage()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/map', builder: (context, state) => const MapPage()),
          ],
        ),
      ],
    ),
    GoRoute(path: '/profile', builder: (context, state) => const ProfilePage()),
  ],
);

/// Refreshes GoRouter whenever Firebase reports a sign-in or sign-out event.
class AuthStateNotifier extends ChangeNotifier {
  AuthStateNotifier(Stream<User?> authStateChanges) {
    _subscription = authStateChanges.listen((_) => notifyListeners());
  }

  late final StreamSubscription<User?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

class MainNavigationPage extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainNavigationPage({super.key, required this.navigationShell});

  void _showReviewComposer(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return const SafeArea(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: SizedBox(
              height: 300,
              child: Center(
                child: Text('Review Composer', style: TextStyle(fontSize: 22)),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showReviewComposer(context),
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Feed',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: 'Explore',
          ),
        ],
      ),
    );
  }
}
