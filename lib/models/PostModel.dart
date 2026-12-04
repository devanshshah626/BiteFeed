class PostModel {
  const PostModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.restaurant,
    required this.postBody,
    required this.rating,
    required this.reviewDate,
    required this.postDate,
    this.placeId,
    this.photo,
    this.likes = 0,
  });

  factory PostModel.fromJson(String id, Map<String, dynamic> json) => PostModel(
    id: id,
    userId: json['userId'] as String? ?? '',
    userName: json['userName'] as String? ?? 'BiteFeed member',
    restaurant: json['restaurant'] as String? ?? '',
    postBody: json['postBody'] as String? ?? '',
    rating: (json['rating'] as num?)?.toDouble() ?? 0,
    reviewDate: DateTime.parse(json['reviewDate'] as String),
    postDate: DateTime.parse(json['postDate'] as String),
    placeId: json['placeId'] as String?,
    photo: json['photo'] as String?,
    likes: (json['likes'] as num?)?.toInt() ?? 0,
  );

  final String id, userId, userName, restaurant, postBody;
  final String? placeId, photo;
  final int likes;
  final double rating;
  final DateTime reviewDate, postDate;

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'userName': userName,
    'restaurant': restaurant,
    'postBody': postBody,
    'rating': rating,
    'reviewDate': reviewDate.toIso8601String(),
    'postDate': postDate.toUtc().toIso8601String(),
    'placeId': placeId,
    'photo': photo,
    'likes': likes,
  };
}
