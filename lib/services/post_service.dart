import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/post_model.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../../services/user_service.dart';


class PaginatedPosts {
  final List<PostModel> posts;
  final DocumentSnapshot? lastDocument;

  PaginatedPosts({required this.posts, this.lastDocument});
}

class PostService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  late final CollectionReference<Map<String, dynamic>>
  _postsCollection = _firestore.collection('posts');

  late final CollectionReference<Map<String, dynamic>>
  _restaurantsCollection = _firestore.collection('restaurants');

  static const String _cloudName = 'nyzbsbsx';
  static const String _uploadPreset = 'Bitefeed';
  late final UserService userService = UserService();


  // Create a post and link it to its restaurant
  Future<String> createPost(
      PostModel post, {
        XFile? imageFile,
      }) async {
    String? imageUrl;

    if (imageFile != null) {
      imageUrl = await uploadImageToCloudinary(imageFile);
    }

    final String restaurantName = post.restaurant.trim();

    if (restaurantName.isEmpty) {
      throw Exception('Restaurant name cannot be empty.');
    }

    // Search Firestore for the restaurant by name
    final restaurantQuery = await _restaurantsCollection
        .where('name', isEqualTo: restaurantName)
        .limit(1)
        .get();

    // Generate a new post document ID
    final newPostRef = _postsCollection.doc();

    // Prepare the post data
    final postData = {
      'likes': post.likes,
      'restaurant': restaurantName,
      'postBody': post.postBody,
      'userName': await userService.getUserName(),
      'reviewDate': Timestamp.fromDate(post.reviewDate),
      'postDate': Timestamp.fromDate(post.postDate),
      'postId': newPostRef.id,
      'rating': post.rating,
      'imageUrl': imageUrl,
    };

    // Use a batch so the post and restaurant are updated together
    final batch = _firestore.batch();

    // Save the post
    batch.set(newPostRef, postData);

    if (restaurantQuery.docs.isNotEmpty) {
      // Restaurant already exists
      final restaurantDoc = restaurantQuery.docs.first;

      // Add the post ID to the restaurant's posts array
      batch.update(restaurantDoc.reference, {
        'posts': FieldValue.arrayUnion([newPostRef.id]),
      });
    } else {
      // Restaurant does not exist: create it
      final newRestaurantRef = _restaurantsCollection.doc();

      batch.set(newRestaurantRef, {
        'restaurantId': newRestaurantRef.id,
        'name': restaurantName,
        'reviewStars': 0.0,
        'posts': [newPostRef.id],
      });
    }

    // Commit both changes
    await batch.commit();

    return newPostRef.id;
  }

  // Add or remove likes
  Future<void> addLikes(String postId, int likesCount) async {
    final postRef = _postsCollection.doc(postId);

    await postRef.update({
      'likes': FieldValue.increment(likesCount),
    });
  }

  // Get paginated user feed
  Future<PaginatedPosts> getUserFeed({
    int limit = 10,
    DocumentSnapshot? lastDocument,
  }) async {
    Query<Map<String, dynamic>> query = _postsCollection
        .orderBy('postDate', descending: true)
        .limit(limit);

    if (lastDocument != null) {
      query = query.startAfterDocument(lastDocument);
    }

    final snapshot = await query.get();

    final posts = snapshot.docs
        .map((doc) => PostModel.fromMap(doc.data(), doc.id))
        .toList();

    return PaginatedPosts(
      posts: posts,
      lastDocument:
      snapshot.docs.isNotEmpty ? snapshot.docs.last : null,
    );
  }

  // Upload image to Cloudinary
  Future<String> uploadImageToCloudinary(XFile imageFile) async {
    final host = ['api', 'cloudinary', 'com'].join('.');

    final uri = Uri.https(
      host,
      '/v1_1/$_cloudName/image/upload',
    );

    final bytes = await imageFile.readAsBytes();

    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = _uploadPreset
      ..files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: imageFile.name,
        ),
      );

    final streamedResponse = await request.send();

    final response =
    await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      final data =
      jsonDecode(response.body) as Map<String, dynamic>;

      return data['secure_url'] as String;
    } else {
      throw Exception(
        'Cloudinary upload failed: ${response.body}',
      );
    }
  }

  // Get post by ID
  Future<PostModel> getPostById(String postId) async {
    final postDoc = await _postsCollection.doc(postId).get();
    return PostModel.fromMap(postDoc.data()!, postId);
  }
}
