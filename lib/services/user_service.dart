import 'package:bite_feed/services/post_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

typedef UserDataMap = Map<String, dynamic>;

class UserService {

  String get _userId {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      throw StateError('A signed-in user is required to access their profile.');
    }
    return userId;
  }

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final PostService postService = PostService();


  DocumentReference get _userDoc => _firestore.collection('users').doc(_userId);

  Stream<UserDataMap> getUserProfileStream() {
    return _userDoc.snapshots().map((snapshot) {
      return (snapshot.data() as UserDataMap?) ?? {};
    });
  }

  Stream<List<UserDataMap>> getUserReviewsStream() {
    return _firestore
        .collection('reviews')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  Stream<List<UserDataMap>> getSavedSpotsStream() {
    return _userDoc.collection('favouritedPosts').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => (doc.data() as UserDataMap?) ?? {})
          .toList();
    });
  }

  Future<void> updateUserProfile({
    required String username,
    required String bio,
  }) async {
    await _userDoc.set({
      'username': username.trim(),
      'bio': bio.trim(),
    }, SetOptions(merge: true));
  }

  String formatDate(dynamic rawDate) {
    if (rawDate is Timestamp) {
      return DateFormat('MMM d, yyyy').format(rawDate.toDate());
    }
    if (rawDate is String && rawDate.isNotEmpty) {
      return rawDate;
    }
    return 'Recent';
  }

  Future<void> toggleLike(String postId) async {
    final likesCollection = _userDoc.collection('likedPosts');
    final likeRef = likesCollection.doc(postId);
    final likeSnapshot = await likeRef.get();

    if(likeSnapshot.exists){
      await likeRef.delete();
      await postService.addLikes(postId, -1);
    }
    else {
      await likeRef.set({
        'likedAt' : DateTime.timestamp()
      });
      await postService.addLikes(postId, 1);
    }
  }

  Future<void> toggleFavourite(String postId) async {
    final favCollection = _userDoc.collection('favouritedPosts');
    final favRef = favCollection.doc(postId);
    final favSnapshot = await favRef.get();

    if(favSnapshot.exists){
      await favRef.delete();
    }
    else {
      await favRef.set({
        'favouritedAt' : DateTime.timestamp()
      });
    }
  }

  Future<bool> isLiked(String postId) async{
    final likedCollection = _userDoc.collection('likedPosts');
    final likedRef = likedCollection.doc(postId);
    final favSnapshot = await likedRef.get();

    return favSnapshot.exists;
  }

  Future<bool> isFavourited(String postId) async{
    final favCollection = _userDoc.collection('favouritedPosts');
    final favRef = favCollection.doc(postId);
    final favSnapshot = await favRef.get();

    return favSnapshot.exists;
  }


}

