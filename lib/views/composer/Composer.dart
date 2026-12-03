import 'package:bite_feed/models/PostModel.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:bite_feed/views/feed/widgets/Post.dart';
import 'package:intl/intl.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

import '../../services/post_service.dart';

class Composer extends StatefulWidget {
  const Composer({super.key});

  @override
  State<Composer> createState() => _ComposerState();
}

class _ComposerState extends State<Composer> {
  final _formKey = GlobalKey<FormState>();
  final _restaurantTitleController = TextEditingController();
  final _reviewBodyController = TextEditingController();
  final _dateController = TextEditingController();
  DateTime? _selectedDate;
  double _rating = 1;
  final PostService postService = PostService();

  @override
  void dispose() {
    _restaurantTitleController.dispose();
    _reviewBodyController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    _selectedDate = await showDatePicker(
      context: context,
      // show today if no date has been picked yet, otherwise the input date
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(), // users shouldn't make post about future visits
    );

    if (_selectedDate != null) {
      setState(() {
        _dateController.text = DateFormat('yyyy/MM/dd').format(_selectedDate!);
      });
    }
  }

  Future<void> _createPost() async {
    PostModel newPost = PostModel(
      likes: 0,
      isLiked: false, // need to change this
      isSaved: false, // need to change this
      postDate: DateTime.now().toUtc(), // date post was made, utc everything to get rid of timezone diff, if any
      //DateTime.parse throws a fit when using slashes, replace with - to parse
      reviewDate: DateTime.parse(_dateController.text.replaceAll('/', '-')),
      rating: _rating,
      userName:
          'static for now', //need a way to get current user ID instead of name
      restaurant: _restaurantTitleController.text,
      postBody: _reviewBodyController.text,
    );

    postService.createPost(newPost);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Compose a Review'),
      content: SizedBox(
        width: 500,
        height: 500,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _restaurantTitleController,
                  decoration: const InputDecoration(
                    labelText: 'What restaurant are you reviewing?',
                  ),
                  textInputAction: TextInputAction.next,
                  validator: (value) => (value == null || value.isEmpty)
                      ? 'Select a Valid Restaurant'
                      : null,
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _reviewBodyController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Write your review',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                  textInputAction: TextInputAction.next,
                  validator: (value) => (value == null || value.isEmpty)
                      ? 'Please Add a Description'
                      : null,
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _dateController,
                  readOnly: true,
                  onTap: _pickDate,
                  decoration: const InputDecoration(
                    labelText: 'Date of Visit / Order',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  validator: (value) => (value == null || value.isEmpty)
                      ? 'Please Select a Date'
                      : null,
                ),

                SizedBox(height: 32),

                RatingBar.builder(
                  initialRating: 1,
                  minRating: 1,
                  direction: Axis.horizontal,
                  itemCount: 5,
                  itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
                  itemBuilder: (context, _) =>
                      const Icon(Icons.star, color: Colors.orangeAccent),
                  onRatingUpdate: (rating) {
                    _rating = rating;
                  },
                ),

                FilledButton(
                  onPressed: _createPost,
                  child: const Text('Post Review'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.deepOrangeAccent,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
