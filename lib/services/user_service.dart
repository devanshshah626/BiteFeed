import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

typedef UserDataMap = Map<String, dynamic>;

class UserService {
  // Replace with FirebaseAuth.instance.currentUser?.uid once auth is wired
  static const String _userId = 's8c30WICuG5sjuCDm3Ka';

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  DocumentReference get _userDoc =>
      _firestore.collection('users').doc(_userId);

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