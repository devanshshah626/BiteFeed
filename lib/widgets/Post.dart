import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Post extends StatefulWidget {

  final int likes;
  final bool isLiked;
  final bool isSaved;
  final double rating;
  final String reviewBody;
  final DateTime reviewDate;
  final String userName;
  final String restaurant;
  final String postBody;

  const Post({
    super.key,
    this.likes = 0,
    this.isLiked = false,
    this.isSaved = false,
    this.rating = 0.0,
    this.reviewBody = '',
    required this.reviewDate,
    this.userName = 'Test User',
    this.restaurant = 'Test restaurant name',
    this.postBody = "This is a test body, its static and doesn't change right now... but it will soon!"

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

  @override
  void initState() {
    super.initState();
    _likes = widget.likes;
    _isSaved = widget.isSaved;
    _isLiked = widget.isLiked;
    _reviewDate = DateFormat('MMM dd, yyyy').format(widget.reviewDate);
    _userName = widget.userName;
    _postBody = widget.postBody;
    _restaurant = widget.restaurant;


  }

  void ToggleLiked(){
    setState(() {
      if (_isLiked){
        _likes--;
        _isLiked = false;
      }

      else {
        _likes++;
        _isLiked = true;
      }
    });

  }

  void ToggleSaved() {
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
                // user profile picture
                const CircleAvatar(
                  radius: 25,
                  backgroundColor: Colors.grey,
                  // TODO: replace Icon with actual user photo
                  child: Icon(Icons.person, color: Colors.white),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Username
                          Text(
                            _userName,
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),

                          // Restaurant Name
                          Text(
                            _restaurant,
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),

                      //TODO: add star ratings.
                      Spacer(),
                      Text(
                        'Rating Number - Food type ',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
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
              // TODO: Fill this with image of post, consider adding slides
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    style: TextStyle(color: Colors.black, fontSize: 14),
                    children: [
                      TextSpan(
                        text: _postBody,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5.0),
            child: Row(
              children: [
                RichText(
                  text: TextSpan(
                    style: TextStyle(color: Colors.black, fontSize: 14),
                    children: [
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Icon(
                          Icons.calendar_today_outlined,
                          color: Colors.black,
                          size: 24.0,
                        ),
                      ),
                      TextSpan(text: _reviewDate ),
                    ],
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(
                    _isLiked ? Icons.favorite : Icons.favorite_border,
                    color: _isLiked ? Colors.deepOrangeAccent : Colors.black,
                  ),
                  onPressed: ToggleLiked,
                ),

                RichText(
                  text: TextSpan(
                    style: TextStyle(color: Colors.deepOrangeAccent, fontSize: 14),
                    children: [
                      TextSpan(text: _likes.toString()),
                    ],
                  ),
                ),

                IconButton(
                  icon: Icon(
                    _isSaved ? Icons.bookmark : Icons.bookmark_border,
                    color: _isSaved ? Colors.deepOrangeAccent : Colors.black,
                  ),
                  onPressed: ToggleSaved,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
