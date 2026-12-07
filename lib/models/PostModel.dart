import 'package:cloud_firestore/cloud_firestore.dart';

class PostModel {
  int likes;
  String postId;
  DateTime reviewDate;
  DateTime postDate;
  String restaurant;
  String postBody;
  double rating; // needs to be a double to handle half stars
  String userName;
  String? imageUrl;


  PostModel({
    required this.likes,
    required this.postId,
    required this.rating,
    required this.reviewDate,
    required this.postDate,
    required this.userName,
    required this.restaurant,
    required this.postBody,
    this.imageUrl
  });

  factory PostModel.fromMap(Map<String, dynamic> data, String documentId) {
    return PostModel(
      postId: data['postId'] ?? documentId,
      likes: (data['likes'] ?? 0) as int,
      rating: (data['rating'] ?? 0.0).toDouble(),
      reviewDate: (data['reviewDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      postDate: (data['postDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      userName: data['userName'] ?? '',
      restaurant: data['restaurant'] ?? '',
      postBody: data['postBody'] ?? '',
      imageUrl: data['imageUrl'] as String?
    );
  }
}
