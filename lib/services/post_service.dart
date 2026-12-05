import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/PostModel.dart';

class PostService {
  final CollectionReference<Map<String, dynamic>> _postsCollection =
      FirebaseFirestore.instance.collection('posts');

  Future<String> createPost(PostModel post) async {
    // adding the posts this way allows the post model to store its own id.
    // bit redundant, but makes some other stuff easier.
    final newPostRef = _postsCollection.doc();
    await newPostRef.set({
      // newPost is reference to the post created in firestore collection
      'likes': post.likes,
      'restaurant': post.restaurant,
      'postBody': post.postBody,
      'userName': post.userName,
      'reviewDate': Timestamp.fromDate(post.reviewDate),
      'postDate': Timestamp.fromDate(post.postDate),
      'postId' : newPostRef.id
    });
    return newPostRef.id;
  }

  Future<void> addLikes(String postId, int likesCount) async {
    //likesCount should be either 1 or -1 depending on if a user is liking or unliking a post
    final postRef = FirebaseFirestore.instance.collection('posts').doc(postId);

    await postRef.update({
      'likes': FieldValue.increment(likesCount),
    });
  }




}
