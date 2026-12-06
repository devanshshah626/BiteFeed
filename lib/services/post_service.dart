import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/PostModel.dart';

class PaginatedPosts {
  final List<PostModel> posts;
  final DocumentSnapshot? lastDocument;

  PaginatedPosts({required this.posts, this.lastDocument});
}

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
      'postId' : newPostRef.id,
      'rating' : post.rating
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
      lastDocument: snapshot.docs.isNotEmpty ? snapshot.docs.last : null,
    );
  }
}
