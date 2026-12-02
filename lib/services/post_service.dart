import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/PostModel.dart';

class PostService {
  final CollectionReference<Map<String, dynamic>> _postsCollection =
      FirebaseFirestore.instance.collection('posts');

  Future<String> createPost(PostModel post) async {
    final newPost = await _postsCollection.add({
      // newPost is reference to the post created in firestore collection
      'likes': post.likes,
      'restaurant': post.restaurant,
      'postBody': post.postBody,
      'userName': post.userName,
      'reviewDate': Timestamp.fromDate(post.reviewDate),
      'postDate': Timestamp.fromDate(post.postDate),
    });
    return newPost.id;
  }

  // need to have stored user id's for each user
}
