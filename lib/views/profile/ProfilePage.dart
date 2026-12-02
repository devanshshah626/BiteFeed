import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:bite_feed/views/profile/widgets/StarRatingWidget.dart';
import 'package:bite_feed/services/notification_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // Replace with FirebaseAuth.instance.currentUser?.uid once auth is wired
  static const String _userId = 's8c30WICuG5sjuCDm3Ka';

  final _firestore = FirebaseFirestore.instance;

  DocumentReference get _userDoc =>
      _firestore.collection('users').doc(_userId);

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
                final newName = nameController.text.trim();
                final newBio = bioController.text.trim();

                await _userDoc.set({
                  'username': newName,
                  'bio': newBio,
                }, SetOptions(merge: true));

                if (!context.mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Profile updated in Firebase!'),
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

  String _formatDate(dynamic rawDate) {
    if (rawDate is Timestamp) {
      return DateFormat('MMM d, yyyy').format(rawDate.toDate());
    }
    if (rawDate is String && rawDate.isNotEmpty) {
      return rawDate;
    }
    return 'Recent';
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: _userDoc.snapshots(),
      builder: (context, userSnapshot) {
        final userData =
            (userSnapshot.data?.data() as Map<String, dynamic>?) ?? {};
        final rawUsername = (userData['username'] ?? '').toString().trim();
        final username = rawUsername.isNotEmpty ? rawUsername : 'Devansh Shah';
        final handle = (userData['handle'] ??
                '@${username.toLowerCase().replaceAll(' ', '_')}')
            .toString();
        final bio = (userData['bio'] ??
                'CS student & foodie exploring the best spots in the GTA.')
            .toString();

        return StreamBuilder<QuerySnapshot>(
          stream: _firestore
              .collection('reviews')
              .orderBy('createdAt', descending: true)
              .snapshots(),
          builder: (context, reviewsSnapshot) {
            final reviewDocs = reviewsSnapshot.data?.docs ?? [];

            return StreamBuilder<QuerySnapshot>(
              stream: _userDoc.collection('favouritedPosts').snapshots(),
              builder: (context, savedSnapshot) {
                final savedDocs = savedSnapshot.data?.docs ?? [];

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
                                          reviewDocs.length.toString(),
                                          'Reviews',
                                        ),
                                        _buildStatColumn(
                                          savedDocs.length.toString(),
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
                              reviewDocs.isEmpty
                                  ? const Center(
                                      child: Text(
                                        'No reviews yet. Tap + to post your first bite!',
                                        style: TextStyle(color: Colors.grey),
                                      ),
                                    )
                                  : ListView.builder(
                                      padding: const EdgeInsets.all(12),
                                      itemCount: reviewDocs.length,
                                      itemBuilder: (context, index) {
                                        final item = (reviewDocs[index].data()
                                                as Map<String, dynamic>?) ??
                                            {};
                                        final rating = (item['rating'] is int)
                                            ? item['rating'] as int
                                            : 5;
                                        return Card(
                                          margin: const EdgeInsets.only(
                                            bottom: 12,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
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
                                                                FontWeight.bold,
                                                            fontSize: 16,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    Text(
                                                      _formatDate(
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
                              savedDocs.isEmpty
                                  ? const Center(
                                      child: Text(
                                        'No saved spots yet.',
                                        style: TextStyle(color: Colors.grey),
                                      ),
                                    )
                                  : ListView.builder(
                                      padding: const EdgeInsets.all(12),
                                      itemCount: savedDocs.length,
                                      itemBuilder: (context, index) {
                                        final spot = (savedDocs[index].data()
                                                as Map<String, dynamic>?) ??
                                            {};
                                        return Card(
                                          margin: const EdgeInsets.only(
                                            bottom: 10,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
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