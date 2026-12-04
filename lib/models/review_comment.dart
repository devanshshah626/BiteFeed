class ReviewComment {
  const ReviewComment(this.author, this.body);

  factory ReviewComment.fromJson(Map<String, dynamic> json) =>
      ReviewComment(json['author'] as String, json['body'] as String);

  final String author;
  final String body;

  Map<String, String> toJson() => {'author': author, 'body': body};
}
