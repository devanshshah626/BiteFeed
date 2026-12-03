import 'package:flutter/material.dart';
import 'package:bite_feed/repositories/auth_repository.dart';
import 'package:bite_feed/views/profile/widgets/StarRatingWidget.dart';
// Notification service
import 'package:bite_feed/services/notification_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State createState() => _ProfilePageState();
}

class _ProfilePageState extends State {
  // Sample user data until Firebase backend is connected
  String username = 'Devansh Shah';
  String handle = '@devansh_bites';
  String bio = 'CS student & foodie exploring the best spots in the GTA.';

  // Sample micro-reviews (up to 250 chars, 1-5 stars, visit date)
  final List myReviews = [
    {
      'restaurant': 'Che Lahkeel',
      'date': 'Nov 5, 2026',
      'rating': 5,
      'review': 'Tried the QuesaBirria and Mexican Nachos after a heavy gym session. Unreal flavor, super tender meat, and huge portions!',
      'likes': 14,
    },
    {
      'restaurant': 'Osmows Shawarma',
      'date': 'Nov 2, 2026',
      'rating': 4,
      'review': 'Chicken on the rocks after afternoon lectures. Always hits the spot when you need quick protein before the commute home.',
      'likes': 9,
    },
    {
      'restaurant': 'Insomnia Cookies',
      'date': 'Oct 28, 2026',
      'rating': 5,
      'review': 'Warm chocolate chunk cookies right out of the oven. Easily a 5/5 late night dessert spot.',
      'likes': 21,
    },
  ];

  // Saved / bookmarked places
  final List savedRestaurants = [
    {
      'name': 'Pai Northern Thai Kitchen',
      'address': '18 Duncan St, Toronto',
      'category': 'Thai • Moderate',
    },
    {
      'name': 'Aloette Restaurant',
      'address': '163 Spadina Ave, Toronto',
      'category': 'Bistro • Expensive',
    },
    {
      'name': 'SumiLicious Smoked Meat',
      'address': '5631 Steeles Ave E, Scarborough',
      'category': 'Deli • Budget',
    },
  ];

  // Simple dialog to edit profile details
  void _showEditProfileDialog() {
    final nameController = TextEditingController(text: username);
    final bioController = TextEditingController(text: bio);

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
                setState(() {
                  username = nameController.text;
                  bio = bioController.text;
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text(
                      'Notification: Item saved successfully!',
                    ),
                    duration: const Duration(seconds: 3),
                  ),
                );
                //Add notification when profile is updated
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
              icon: const Icon(Icons.edit_outlined, color: Colors.black87),
              onPressed: _showEditProfileDialog,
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
                      content: Text('Could not sign out. Try again.'),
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
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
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
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildStatColumn(
                              myReviews.length.toString(),
                              'Reviews',
                            ),
                            _buildStatColumn(
                              savedRestaurants.length.toString(),
                              'Saved',
                            ),
                            _buildStatColumn('48', 'Followers'),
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
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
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
                  Tab(icon: Icon(Icons.bookmark_border), text: 'Saved Spots'),
                ],
              ),
            ),

            // Tab Views
            Expanded(
              child: TabBarView(
                children: [
                  // Tab 1: Micro-Review Feed Cards
                  ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: myReviews.length,
                    itemBuilder: (context, index) {
                      final item = myReviews[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.location_on,
                                        color: Colors.deepOrange,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        item['restaurant'].toString(),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    item['date'].toString(),
                                    style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              StarRatingWidget(rating: item['rating'] as int),
                              const SizedBox(height: 8),
                              Text(
                                item['review'].toString(),
                                style: const TextStyle(fontSize: 14),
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
                                    '${item['likes']}',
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

                  // Tab 2: Saved Restaurants List
                  ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: savedRestaurants.length,
                    itemBuilder: (context, index) {
                      final spot = savedRestaurants[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.deepOrange.shade50,
                            child: const Icon(
                              Icons.restaurant,
                              color: Colors.deepOrange,
                            ),
                          ),
                          title: Text(
                            spot['name'].toString(),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '${spot['category']} • ${spot['address']}',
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
