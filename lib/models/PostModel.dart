class PostModel {
  int likes;
  bool isSaved;
  bool isLiked;
  DateTime reviewDate;
  String userName;
  String restaurant;
  String postBody;
  int rating;

  PostModel({
    required this.likes,
    required this.isLiked,
    required this.isSaved,
    required this.reviewDate,
    required this.userName,
    required this.restaurant,
    required this.postBody,
    this.rating = 5,
  });
}
