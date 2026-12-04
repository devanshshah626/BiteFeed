import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/PostModel.dart';
import '../models/review_comment.dart';
import '../models/venue.dart';
import 'local_store.dart';
import 'user_service.dart';

class PostService extends ChangeNotifier {
  PostService({
    required this.userId,
    required this.userName,
    required this.cloud,
  });

  final String userId;
  String userName;
  String bio = '';
  final bool cloud;
  final LocalStore _local = LocalStore();
  CollectionReference<Map<String, dynamic>> get _posts =>
      FirebaseFirestore.instance.collection('posts');
  DocumentReference<Map<String, dynamic>> get _user =>
      UserService.profileDocument(userId);

  CollectionReference<Map<String, dynamic>> get _venues =>
      FirebaseFirestore.instance.collection('communityVenues');

  List<PostModel> posts = const [];
  List<Venue> communityVenues = const [];
  final _comments = <String, List<ReviewComment>>{};
  int newReviews = 0;
  DateTime? _newestLiveReview;
  Set<String>? _seenLiveReviews;
  Set<String> liked = {}, saved = {}, following = {};
  Map<String, String> savedNames = {};
  bool ready = false;
  String? error;
  bool _disposed = false;
  final _subscriptions = <StreamSubscription<dynamic>>[];

  Future<void> initialize() async {
    try {
      final state =
          jsonDecode(await _local.read('state:$userId') ?? '{}') as Map;
      userName = state['name'] as String? ?? userName;
      bio = state['bio'] as String? ?? '';
      liked = Set<String>.from(state['liked'] ?? []);
      saved = Set<String>.from(state['saved'] ?? []);
      savedNames = Map<String, String>.from(state['savedNames'] ?? {});
      following = Set<String>.from(state['following'] ?? []);
      if (!cloud) {
        final comments =
            jsonDecode(await _local.read('comments:$userId') ?? '{}') as Map;
        for (final entry in comments.entries) {
          _comments[entry.key as String] = (entry.value as List)
              .map(
                (row) => ReviewComment.fromJson(
                  Map<String, dynamic>.from(row as Map),
                ),
              )
              .toList();
        }
      }
      communityVenues =
          (jsonDecode(await _local.read('venues:$userId') ?? '[]') as List)
              .map(
                (row) => Venue.fromJson(Map<String, dynamic>.from(row as Map)),
              )
              .toList();
      final cached = await _local.read('posts:$userId');
      if (cached != null) {
        posts = (jsonDecode(cached) as List)
            .map(
              (row) => PostModel.fromJson(
                row['id'] as String,
                Map<String, dynamic>.from(row as Map),
              ),
            )
            .toList();
      } else if (!cloud) {
        posts = _demoPosts();
      }
    } catch (_) {
      error = 'Unable to load on-device data.';
    }
    if (_disposed) return;
    ready = true;
    notifyListeners();
    if (!cloud) return;
    _subscriptions.add(
      _posts
          .orderBy('postDate', descending: true)
          .limit(50)
          .snapshots(includeMetadataChanges: true)
          .listen(
            (snapshot) {
              if (snapshot.metadata.isFromCache && snapshot.docs.isEmpty) {
                return;
              }
              posts = snapshot.docs.map((doc) {
                final data = doc.data();
                for (final field in ['postDate', 'reviewDate']) {
                  final value = data[field];
                  if (value is Timestamp) {
                    data[field] = value.toDate().toIso8601String();
                  }
                }
                return PostModel.fromJson(doc.id, data);
              }).toList()..sort((a, b) => b.postDate.compareTo(a.postDate));
              if (!snapshot.metadata.isFromCache &&
                  !snapshot.metadata.hasPendingWrites) {
                final seen = _seenLiveReviews;
                if (seen != null) {
                  final previousNewest =
                      _newestLiveReview ??
                      DateTime.fromMillisecondsSinceEpoch(0);
                  newReviews += posts
                      .where(
                        (post) =>
                            !seen.contains(post.id) &&
                            post.userId != userId &&
                            post.postDate.isAfter(previousNewest),
                      )
                      .length;
                }
                _seenLiveReviews = posts.map((post) => post.id).toSet();
                _newestLiveReview =
                    posts.firstOrNull?.postDate ?? _newestLiveReview;
              }
              error = null;
              notifyListeners();
              unawaited(_savePosts().catchError((Object _) {}));
            },
            onError: (Object _) {
              error = 'Live feed unavailable. Showing downloaded reviews.';
              notifyListeners();
            },
          ),
    );
    _subscriptions.add(
      _venues
          .orderBy('name')
          .limit(200)
          .snapshots(includeMetadataChanges: true)
          .listen((snapshot) {
            if (snapshot.metadata.isFromCache && snapshot.docs.isEmpty) return;
            communityVenues = snapshot.docs
                .map(
                  (doc) => Venue.fromJson({
                    ...doc.data(),
                    'id': 'community:${doc.id}',
                  }),
                )
                .toList();
            notifyListeners();
            unawaited(_saveVenues().catchError((Object _) {}));
          }, onError: (Object _) {}),
    );
    _subscriptions.add(
      _user.snapshots(includeMetadataChanges: true).listen((snapshot) {
        if (snapshot.metadata.isFromCache) return;
        final data = snapshot.data();
        if (!snapshot.exists) {
          unawaited(
            _user
                .set({'username': userName}, SetOptions(merge: true))
                .catchError((Object _) {}),
          );
          return;
        }
        userName =
            data?['username'] as String? ??
            data?['name'] as String? ??
            userName;
        bio = data?['bio'] as String? ?? '';
        saved = Set<String>.from(data?['saved'] as List? ?? []);
        savedNames = Map<String, String>.from(
          data?['savedNames'] as Map? ?? {},
        );
        following = Set<String>.from(data?['following'] as List? ?? []);
        notifyListeners();
        unawaited(_saveState().catchError((Object _) {}));
      }, onError: (Object _) {}),
    );
  }

  void dismissFeedUpdate() {
    newReviews = 0;
    notifyListeners();
  }

  Future<void> _saveVenues() => _local.write(
    'venues:$userId',
    jsonEncode(communityVenues.map((venue) => venue.toJson()).toList()),
  );

  Future<Venue> addRestaurant(
    String name,
    String address,
    double lat,
    double lng,
  ) async {
    final id = cloud
        ? _venues.doc().id
        : DateTime.now().microsecondsSinceEpoch.toString();
    final venue = Venue('community:$id', name, address, lat, lng);
    if (cloud) {
      await _venues.doc(id).set({
        'name': name,
        'address': address,
        'lat': lat,
        'lng': lng,
        'ownerId': userId,
      });
    } else {
      final previous = communityVenues;
      communityVenues = [...communityVenues, venue];
      try {
        await _saveVenues();
      } catch (_) {
        communityVenues = previous;
        rethrow;
      }
      if (!_disposed) notifyListeners();
    }
    return venue;
  }

  Future<Venue> restaurantDetails(String id) async {
    final cached = communityVenues.where((venue) => venue.id == id).firstOrNull;
    if (cached != null) return cached;
    final doc = await _venues.doc(id.substring('community:'.length)).get();
    return Venue.fromJson({...doc.data()!, 'id': id});
  }

  List<ReviewComment> localComments(String postId) =>
      _comments[postId] ?? const [];

  Stream<List<ReviewComment>>? commentsFor(String postId) => cloud
      ? _posts
            .doc(postId)
            .collection('comments')
            .orderBy('createdAt', descending: true)
            .limit(50)
            .snapshots()
            .map(
              (snapshot) => snapshot.docs.reversed
                  .map((doc) => ReviewComment.fromJson(doc.data()))
                  .toList(),
            )
      : null;

  Future<void> addComment(String postId, String body) async {
    final comment = ReviewComment(userName, body);
    if (cloud) {
      await _posts.doc(postId).collection('comments').add({
        ...comment.toJson(),
        'authorId': userId,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } else {
      final previous = localComments(postId);
      _comments[postId] = [...previous, comment];
      try {
        await _local.write(
          'comments:$userId',
          jsonEncode(
            _comments.map(
              (id, comments) => MapEntry(
                id,
                comments.map((comment) => comment.toJson()).toList(),
              ),
            ),
          ),
        );
      } catch (_) {
        _comments[postId] = previous;
        rethrow;
      }
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> updateProfile(String name, String description) async {
    if (cloud) {
      await _user.set({
        'username': name,
        'bio': description,
      }, SetOptions(merge: true));
      return;
    }
    final previousName = userName;
    final previousBio = bio;
    userName = name;
    bio = description;
    try {
      await _saveState();
    } catch (_) {
      userName = previousName;
      bio = previousBio;
      rethrow;
    }
    if (!_disposed) notifyListeners();
  }

  List<PostModel> _demoPosts() {
    final now = DateTime.now();
    return [
      PostModel(
        id: 'demo-1',
        userId: 'demo-alex',
        userName: 'Alex Chen',
        restaurant: 'Golden Noodle',
        placeId: 'sample-noodle',
        rating: 5,
        postBody: 'Spicy miso ramen with rich broth and tender chashu. Order the extra egg.',
        reviewDate: now,
        postDate: now,
        likes: 12,
      ),
      PostModel(
        id: 'demo-2',
        userId: 'demo-sarah',
        userName: 'Sarah Morgan',
        restaurant: 'Petit Bistro',
        placeId: 'sample-bistro',
        rating: 4,
        postBody:
            'Crisp duck confit and a lovely little patio. Worth booking ahead.',
        reviewDate: now.subtract(const Duration(days: 1)),
        postDate: now.subtract(const Duration(days: 1)),
        likes: 8,
      ),
    ];
  }

  Future<void> _savePosts() => _local.write(
    'posts:$userId',
    jsonEncode(posts.map((post) => {'id': post.id, ...post.toJson()}).toList()),
  );

  Future<void> _saveState() => _local.write(
    'state:$userId',
    jsonEncode({
      'name': userName,
      'bio': bio,
      'liked': liked.toList(),
      'saved': saved.toList(),
      'following': following.toList(),
      'savedNames': savedNames,
    }),
  );

  Future<void> createPost(PostModel post) async {
    if (cloud) {
      await _posts.doc(post.id).set({
        ...post.toJson(),
        'rating': post.rating.toInt(),
        'reviewDate': Timestamp.fromDate(post.reviewDate),
        'postDate': Timestamp.fromDate(post.postDate),
      });
    } else {
      final previous = posts;
      posts = [post, ...posts];
      try {
        await _savePosts();
      } catch (_) {
        posts = previous;
        rethrow;
      }
      if (!_disposed) notifyListeners();
    }
  }

  String newId() => cloud
      ? _posts.doc().id
      : DateTime.now().microsecondsSinceEpoch.toString();

  Stream<Set<String>>? likesFor(String id) => cloud
      ? _posts
            .doc(id)
            .collection('likes')
            .snapshots()
            .map((snapshot) => snapshot.docs.map((doc) => doc.id).toSet())
      : null;

  Future<void> toggleLike(String id, bool enabled) async {
    if (cloud) {
      final like = _posts.doc(id).collection('likes').doc(userId);
      if (enabled) {
        await like.set({});
      } else {
        await like.delete();
      }
    } else {
      await _toggleLocal(liked, id, enabled);
    }
  }

  Future<void> toggleSaved(String id) => _toggle('saved', saved, id);
  Future<void> toggleVenue(String id, String name) async {
    final key = 'venue:$id';
    final enabled = !saved.contains(key);
    if (cloud) {
      await _user.set({
        'saved': enabled
            ? FieldValue.arrayUnion([key])
            : FieldValue.arrayRemove([key]),
        'savedNames': {key: enabled ? name : FieldValue.delete()},
      }, SetOptions(merge: true));
      return;
    }
    if (enabled) {
      savedNames[key] = name;
    } else {
      savedNames.remove(key);
    }
    try {
      await _toggleLocal(saved, key, enabled);
    } catch (_) {
      if (enabled) {
        savedNames.remove(key);
      } else {
        savedNames[key] = name;
      }
      rethrow;
    }
  }

  Future<void> toggleFollow(String id) => _toggle('following', following, id);

  Future<void> _toggle(String field, Set<String> values, String id) async {
    final enabled = !values.contains(id);
    if (cloud) {
      await _user.set({
        field: enabled
            ? FieldValue.arrayUnion([id])
            : FieldValue.arrayRemove([id]),
      }, SetOptions(merge: true));
    } else {
      await _toggleLocal(values, id, enabled);
    }
  }

  Future<void> _toggleLocal(Set<String> values, String id, bool enabled) async {
    if (enabled) {
      values.add(id);
    } else {
      values.remove(id);
    }
    try {
      await _saveState();
    } catch (_) {
      if (enabled) {
        values.remove(id);
      } else {
        values.add(id);
      }
      rethrow;
    }
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    super.dispose();
  }
}
