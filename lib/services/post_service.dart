import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/PostModel.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../../services/user_service.dart';


class PaginatedPosts {
  final List<PostModel> posts;
  final DocumentSnapshot? lastDocument;

  PaginatedPosts({required this.posts, this.lastDocument});
}

class PostService {
  final CollectionReference<Map<String, dynamic>> _postsCollection =
      FirebaseFirestore.instance.collection('posts');

  static const String _cloudName = 'nyzbsbsx';
  static const String _uploadPreset = 'Bitefeed';
  late final UserService userService = UserService();


  Future<String> createPost(PostModel post, {XFile? imageFile}) async {
    String? imageUrl;

    if (imageFile != null) {
      imageUrl = await uploadImageToCloudinary(imageFile);
    }

    // adding the posts this way allows the post model to store its own id.
    // bit redundant, but makes some other stuff easier.
    final newPostRef = _postsCollection.doc();
    await newPostRef.set({
      // newPost is reference to the post created in firestore collection
      'likes': post.likes,
      'restaurant': post.restaurant,
      'postBody': post.postBody,
      'userName': await userService.getUserName(),
      'reviewDate': Timestamp.fromDate(post.reviewDate),
      'postDate': Timestamp.fromDate(post.postDate),
      'postId' : newPostRef.id,
      'rating' : post.rating,
      'imageUrl': imageUrl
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
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return data['secure_url'] as String;
    } else {
      throw Exception('Cloudinary upload failed: ${response.body}');
    }
  }
}
