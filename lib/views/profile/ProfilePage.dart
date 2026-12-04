import 'package:flutter/material.dart';
import 'package:bite_feed/repositories/auth_repository.dart';
import 'package:bite_feed/services/notification_service.dart';
import 'package:bite_feed/services/user_service.dart';
import 'package:bite_feed/views/profile/widgets/StarRatingWidget.dart';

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
        return StreamBuilder<List<UserDataMap>>(
          stream: _userService.getUserReviewsStream(),
          builder: (context, reviewsSnapshot) {
            final reviews = reviewsSnapshot.data ?? [];

            return StreamBuilder<List<UserDataMap>>(
              stream: _userService.getSavedSpotsStream(),
              builder: (context, savedSnapshot) {
                final savedSpots = savedSnapshot.data ?? [];

                return DefaultTabController(
                  length: 2,
                  child: Scaffold(
                    backgroundColor: Colors.grey[100],
                    appBar: AppBar(
                      backgroundColor: Colors.white,
                      elevation: 0,
                      title: const Text(
                        'Profile',
                        style: TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      actions: [
                        IconButton(
                          icon: const Icon(
                            Icons.edit_outlined,
                            color: Colors.black87,
                          ),
                          onPressed: () =>
                              _showEditProfileDialog(username, bio),
                          tooltip: 'Edit Profile',
                        ),
                        IconButton(
                          icon: const Icon(Icons.logout, color: Colors.black87),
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
                          color: Colors.white,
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
                                    backgroundColor: Colors.deepOrange.shade100,
                                    child: const Icon(
                                      Icons.person,
                                      size: 40,
                                      color: Colors.deepOrange,
                                    ),
                                  ),
                                  const SizedBox(width: 24),
                                  Expanded(
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceAround,
                                      children: [
                                        _buildStatColumn(
                                          reviews.length.toString(),
                                          'Reviews',
                                        ),
                                        _buildStatColumn(
                                          savedSpots.length.toString(),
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
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(bio, style: const TextStyle(fontSize: 14)),
                            ],
                          ),
                        ),

                        // Tabs for My Reviews vs Saved Spots
                        Container(
                          color: Colors.white,
                          child: const TabBar(
                            labelColor: Colors.deepOrange,
                            unselectedLabelColor: Colors.grey,
                            indicatorColor: Colors.deepOrange,
                            tabs: [
                              Tab(
                                icon: Icon(Icons.rate_review_outlined),
                                text: 'My Reviews',
                              ),
                              Tab(
                                icon: Icon(Icons.bookmark_border),
                                text: 'Saved Spots',
                              ),
                            ],
                          ),
                        ),

                        // Tab Views
                        Expanded(
                          child: TabBarView(
                            children: [
                              // Tab 1: Firestore Reviews
                              reviews.isEmpty
                                  ? const Center(
                                      child: Text(
                                        'No reviews yet. Tap + to post your first bite!',
                                        style: TextStyle(color: Colors.grey),
                                      ),
                                    )
                                  : ListView.builder(
                                      padding: const EdgeInsets.all(12),
                                      itemCount: reviews.length,
                                      itemBuilder: (context, index) {
                                        final item = reviews[index];
                                        final rating = (item['rating'] is int)
                                            ? item['rating'] as int
                                            : 5;
                                        return Card(
                                          margin: const EdgeInsets.only(
                                            bottom: 12,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.all(14),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Row(
                                                      children: [
                                                        const Icon(
                                                          Icons.location_on,
                                                          color:
                                                              Colors.deepOrange,
                                                          size: 18,
                                                        ),
                                                        const SizedBox(
                                                          width: 4,
                                                        ),
                                                        Text(
                                                          (item['restaurant'] ??
                                                                  'Unknown Spot')
                                                              .toString(),
                                                          style:
                                                              const TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                fontSize: 16,
                                                              ),
                                                        ),
                                                      ],
                                                    ),
                                                    Text(
                                                      _userService.formatDate(
                                                        item['reviewDate'],
                                                      ),
                                                      style: const TextStyle(
                                                        color: Colors.grey,
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 6),
                                                StarRatingWidget(
                                                  rating: rating,
                                                ),
                                                const SizedBox(height: 8),
                                                Text(
                                                  (item['postBody'] ?? '')
                                                      .toString(),
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                  ),
                                                ),
                                                const SizedBox(height: 10),
                                                Row(
                                                  children: [
                                                    const Icon(
                                                      Icons.favorite_border,
                                                      size: 16,
                                                      color: Colors.grey,
                                                    ),
                                                    const SizedBox(width: 4),
                                                    Text(
                                                      '${item['likes'] ?? 0}',
                                                      style: const TextStyle(
                                                        color: Colors.grey,
                                                        fontSize: 13,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    ),

                              // Tab 2: Firestore Favourited Posts
                              savedSpots.isEmpty
                                  ? const Center(
                                      child: Text(
                                        'No saved spots yet.',
                                        style: TextStyle(color: Colors.grey),
                                      ),
                                    )
                                  : ListView.builder(
                                      padding: const EdgeInsets.all(12),
                                      itemCount: savedSpots.length,
                                      itemBuilder: (context, index) {
                                        final spot = savedSpots[index];
                                        return Card(
                                          margin: const EdgeInsets.only(
                                            bottom: 10,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: ListTile(
                                            leading: CircleAvatar(
                                              backgroundColor:
                                                  Colors.deepOrange.shade50,
                                              child: const Icon(
                                                Icons.restaurant,
                                                color: Colors.deepOrange,
                                              ),
                                            ),
                                            title: Text(
                                              (spot['restaurant'] ??
                                                      spot['name'] ??
                                                      'Saved Spot')
                                                  .toString(),
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            subtitle: Text(
                                              (spot['postBody'] ??
                                                      spot['address'] ??
                                                      '')
                                                  .toString(),
                                            ),
                                            trailing: const Icon(
                                              Icons.bookmark,
                                              color: Colors.deepOrange,
                                            ),
                                          ),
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
        Text(label, style: const TextStyle(fontSize: 13, color: Colors.grey)),
      ],
    );
  }
}
