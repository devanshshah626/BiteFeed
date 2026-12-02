import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/PostModel.dart';
import '../../profile/widgets/StarRatingWidget.dart';

class Post extends StatefulWidget {
  final PostModel data;

  const Post({
    super.key,
    required this.data,
  });

  @override
  State<Post> createState() => _PostState();
}

class _PostState extends State<Post> {
  late int _likes;
  late bool _isSaved;
  late bool _isLiked;
  late String _reviewDate;
  late String _userName;
  late String _restaurant;
  late String _postBody;
  late int _rating;

  @override
  void initState() {
    super.initState();
    _likes = widget.data.likes;
    _isSaved = widget.data.isSaved;
    _isLiked = widget.data.isLiked;
    _reviewDate = DateFormat('MMM dd, yyyy').format(widget.data.reviewDate);
    _userName = widget.data.userName;
    _postBody = widget.data.postBody;
    _restaurant = widget.data.restaurant;
    _rating = widget.data.rating;
  }

  void toggleLiked() {
    setState(() {
      if (_isLiked) {
        _likes--;
        _isLiked = false;
      } else {
        _likes++;
        _isLiked = true;
      }
    });
  }

  void toggleSaved() {
    setState(() {
      _isSaved = !_isSaved;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 10.0),
      elevation: 1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 25,
                  backgroundColor: Colors.grey,
                  child: Icon(Icons.person, color: Colors.white),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _userName,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            _restaurant,
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                      const Spacer(),
                      StarRatingWidget(rating: _rating, size: 18),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            height: 400,
            color: Colors.grey[300],
            child: const Center(
              child: Icon(Icons.fastfood_outlined, size: 48, color: Colors.grey),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
            child: Text(
              _postBody,
              style: const TextStyle(color: Colors.black, fontSize: 14),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5.0),
            child: Row(
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      color: Colors.black,
                      size: 20.0,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _reviewDate,
                      style: const TextStyle(color: Colors.black, fontSize: 14),
                    ),
                  ],
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(
                    _isLiked ? Icons.favorite : Icons.favorite_border,
                    color: _isLiked ? Colors.deepOrangeAccent : Colors.black,
                  ),
                  onPressed: toggleLiked,
                ),
                Text(
                  _likes.toString(),
                  style: const TextStyle(
                    color: Colors.deepOrangeAccent,
                    fontSize: 14,
                  ),
                ),
                IconButton(
                  icon: Icon(
                    _isSaved ? Icons.bookmark : Icons.bookmark_border,
                    color: _isSaved ? Colors.deepOrangeAccent : Colors.black,
                  ),
                  onPressed: toggleSaved,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}