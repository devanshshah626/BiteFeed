class PostModel {
  int likes;
  String postId;
  DateTime reviewDate;
  DateTime postDate;
  String restaurant;
  String postBody;
  double rating; // needs to be a double to handle half stars
  String userName;


  PostModel({
    required this.likes,
    required this.postId,
    required this.rating,
    required this.reviewDate,
    required this.postDate,
    required this.userName,
    required this.restaurant,
    required this.postBody,
  });
}
