import 'package:flutter/material.dart';
import 'package:bite_feed/models/post_model.dart';
import 'package:bite_feed/repositories/auth_repository.dart';
import 'package:bite_feed/services/notification_service.dart';
import 'package:bite_feed/services/user_service.dart';
import 'package:bite_feed/views/feed/widgets/Post.dart';

import '../widgets/theme_toggle.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final UserService _userService = UserService();

  void _showEditProfileDialog(String currentName, String currentBio) {
    final nameController = TextEditingController(text: currentName);
    final bioController = TextEditingController(text: currentBio);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Profile'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: bioController,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Bio'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                await _userService.updateUserProfile(
                  username: nameController.text,
                  bio: bioController.text,
                );

                if (!context.mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Profile updated!'),
                    duration: Duration(seconds: 3),
                  ),
                );

                await NotificationService.showNotification(
                  title: 'Profile Updated',
                  body: 'Your profile details have been successfully updated.',
                );
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UserDataMap>(
      stream: _userService.getUserProfileStream(),
      builder: (context, userSnapshot) {
        final userData = userSnapshot.data ?? {};
        final rawUsername = (userData['username'] ?? '').toString().trim();
        final username = rawUsername.isNotEmpty ? rawUsername : 'User';
        final handle =
            (userData['handle'] ??
                    '@${username.toLowerCase().replaceAll(' ', '_')}')
                .toString();
        final bio = (userData['bio'] ?? 'No bio yet.').toString();

        return StreamBuilder<List<PostModel>>(
          stream: _userService.getLikedPostsStream(),
          builder: (context, likedSnapshot) {
            final likedPosts = likedSnapshot.data ?? [];

            return StreamBuilder<List<PostModel>>(
              stream: _userService.getFavouritedPostsStream(),
              builder: (context, favouritedSnapshot) {
                final favouritedPosts = favouritedSnapshot.data ?? [];

                final theme = Theme.of(context);
                final scheme = theme.colorScheme;
                return DefaultTabController(
                  length: 2,
                  child: Scaffold(
                    appBar: AppBar(
                      title: Text(
                        'Profile',
                        style: theme.textTheme.headlineMedium,
                      ),
                      actions: [
                        const ThemeToggle(),
                        IconButton(
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () =>
                              _showEditProfileDialog(username, bio),
                          tooltip: 'Edit Profile',
                        ),
                        IconButton(
                          icon: const Icon(Icons.logout),
                          tooltip: 'Sign out',
                          onPressed: () async {
                            try {
                              await AuthRepository().signOut();
                            } catch (_) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Could not sign out. Try again.',
                                  ),
                                ),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                    body: Column(
                      children: [
                        // Top Profile Header
                        Container(
                          color: scheme.surfaceContainerLow,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 36,
                                    backgroundColor: scheme.secondaryContainer,
                                    foregroundColor:
                                        scheme.onSecondaryContainer,
                                    child: const Icon(Icons.person, size: 40),
                                  ),
                                  const SizedBox(width: 24),
                                  Expanded(
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceAround,
                                      children: [
                                        _buildStatColumn(
                                          likedPosts.length.toString(),
                                          'Liked',
                                        ),
                                        _buildStatColumn(
                                          favouritedPosts.length.toString(),
                                          'Saved',
                                        ),
                                        _buildStatColumn(
                                          (userData['followers'] ?? 0)
                                              .toString(),
                                          'Followers',
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Text(
                                username,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                handle,
                                style: const TextStyle(fontSize: 14),
                              ),
                              const SizedBox(height: 8),
                              Text(bio, style: const TextStyle(fontSize: 14)),
                            ],
                          ),
                        ),

                        // Tabs for Liked Posts vs Saved Posts
                        Container(
                          color: scheme.surfaceContainerLow,
                          child: const TabBar(
                            tabs: [
                              Tab(
                                icon: Icon(Icons.favorite_border),
                                text: 'Liked Posts',
                              ),
                              Tab(
                                icon: Icon(Icons.bookmark_border),
                                text: 'Saved Posts',
                              ),
                            ],
                          ),
                        ),

                        // Tab Views
                        Expanded(
                          child: TabBarView(
                            children: [
                              // Tab 1: Firestore Liked Posts
                              likedPosts.isEmpty
                                  ? const Center(
                                      child: Text('No liked posts yet.'),
                                    )
                                  : ListView.builder(
                                      padding: const EdgeInsets.all(12),
                                      itemCount: likedPosts.length,
                                      itemBuilder: (context, index) {
                                        final post = likedPosts[index];
                                        return Post(
                                          key: ValueKey(post.postId),
                                          data: post,
                                        );
                                      },
                                    ),

                              // Tab 2: Firestore Favourited Posts
                              favouritedPosts.isEmpty
                                  ? const Center(
                                      child: Text('No saved posts yet.'),
                                    )
                                  : ListView.builder(
                                      padding: const EdgeInsets.all(12),
                                      itemCount: favouritedPosts.length,
                                      itemBuilder: (context, index) {
                                        final post = favouritedPosts[index];
                                        return Post(
                                          key: ValueKey(post.postId),
                                          data: post,
                                        );
                                      },
                                    ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildStatColumn(String count, String label) {
    return Column(
      children: [
        Text(
          count,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 13)),
      ],
    );
  }
}