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

  static DocumentReference<Map<String, dynamic>> profileDocument(
    String userId,
  ) => FirebaseFirestore.instance.collection('users').doc(userId);

  DocumentReference get _userDoc => profileDocument(_userId);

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
}
