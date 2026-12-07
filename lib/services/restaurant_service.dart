
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/post_model.dart';

class RestaurantService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<PostModel>> getPostsByRestaurant(
      String restaurantId, {
        String? restaurantName,
      }) async {
    try {
      debugPrint('Fetching restaurant: $restaurantName');

      // Find restaurant using its name.
      if (restaurantName == null || restaurantName.trim().isEmpty) {
        throw Exception('Restaurant name is required.');
      }

      final restaurantQuery = await _firestore
          .collection('restaurants')
          .where('name', isEqualTo: restaurantName.trim())
          .limit(1)
          .get();

      if (restaurantQuery.docs.isEmpty) {
        debugPrint('Restaurant not found in Firestore.');
        return [];
      }

      final restaurantDoc = restaurantQuery.docs.first;

      debugPrint('Firestore restaurant ID: ${restaurantDoc.id}');

      // Retrieve post IDs.
      final data = restaurantDoc.data();

      final List<String> postIds =
      List<String>.from(data['posts'] ?? []);

      debugPrint('Post IDs: $postIds');

      if (postIds.isEmpty) {
        return [];
      }

      // Fetch associated posts.
      final List<PostModel> posts = [];

      for (final postId in postIds) {
        final postDoc =
        await _firestore.collection('posts').doc(postId).get();

        if (postDoc.exists && postDoc.data() != null) {
          posts.add(
            PostModel.fromMap(postDoc.data()!, postDoc.id),
          );
        }
      }

      debugPrint('Successfully loaded ${posts.length} posts.');

      return posts;
    } on FirebaseException catch (e) {
      debugPrint('Firebase error: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('Restaurant service error: $e');
      rethrow;
    }
  }
}
