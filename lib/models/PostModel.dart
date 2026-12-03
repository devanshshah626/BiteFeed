class PostModel {
  int likes;
  DateTime reviewDate;
  DateTime postDate;
  String restaurant;
  String postBody;
  double rating; // needs to be a double to handle half stars

  // remove these fields
  String userName;
  bool isSaved;
  bool isLiked;

  PostModel({
    required this.likes,
    required this.rating,
    required this.isLiked,
    required this.isSaved,
    required this.reviewDate,
    required this.postDate,
    required this.userName,
    required this.restaurant,
    required this.postBody,
  });
}
