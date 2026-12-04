import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:bite_feed/views/feed/widgets/Post.dart';

import '../../../models/PostModel.dart';

class FeedPage extends StatelessWidget {
  FeedPage({super.key});

  // just dummy data for now, will change to read from db when its set up
  final List<PostModel> posts = [
    PostModel(
      likes: 42,
      isLiked: true,
      isSaved: false,
      reviewDate: DateTime.now().subtract(Duration(hours: 2)),
      userName: "AlexEatsWorld",
      restaurant: "The Golden Noodle",
      postBody: "Hands down the best spicy miso ramen in the city! The broth was rich and the chashu pork melted in my mouth. 10/10 will come back.",
      rating: 2.5,
      postDate: DateTime.now().subtract(Duration(hours: 2)),
    ),
    PostModel(
      likes: 128,
      isLiked: false,
      isSaved: true,
      reviewDate: DateTime.now().subtract(Duration(days: 1)),
      userName: "Sarah_Connoisseur",
      restaurant: "Le Petit Bistro",
      postBody: "Tried their tasting menu tonight. The duck confit was perfectly crisp, but the service was a bit slow for a Tuesday night.",
      rating: 2.5,
      postDate: DateTime.now().subtract(Duration(hours: 2)),
    ),
    PostModel(
      likes: 0,
      isLiked: false,
      isSaved: false,
      reviewDate: DateTime.now().subtract(Duration(days: 3)),
      userName: "BurgerBoss",
      restaurant: "Smashed & Stacked",
      postBody: "Decent smash burgers, but nothing groundbreaking. Truffle fries are definitely worth ordering though!",
      rating: 2.5,
      postDate: DateTime.now().subtract(Duration(hours: 2)),
    ),
    PostModel(
      likes: 256,
      isLiked: true,
      isSaved: true,
      reviewDate: DateTime.now().subtract(Duration(days: 5)),
      userName: "CafeCaffeine",
      restaurant: "Roast & Brew Co.",
      postBody: "Found my new favorite remote work spot. Incredible oat milk lattes and the lavender croissants are to die for. ☕✨",
      rating: 2.5,
      postDate: DateTime.now().subtract(Duration(hours: 2)),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Latest reviews',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        actions: [
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.person_outline),
            onPressed: () {
              context.push('/profile');
            },
          ),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1020),
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 88),
            itemCount: posts.length,
            itemBuilder: (context, index) => Post(
              data: posts[index],
              samplePhoto: switch (index) {
                0 => 'assets/images/demo-ramen.jpg',
                1 => 'assets/images/demo-duck.jpg',
                _ => null,
              },
            ),
          ),
        ),
      ),
    );
  }
}
