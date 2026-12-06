import 'dart:io';
import 'package:bite_feed/models/PostModel.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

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
  final ImagePicker _picker = ImagePicker();
  final PostService postService = PostService();

  XFile? _selectedImage;
  DateTime? _selectedDate;
  double _rating = 1;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _restaurantTitleController.dispose();
    _reviewBodyController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    _selectedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (_selectedDate != null) {
      setState(() {
        _dateController.text = DateFormat('yyyy/MM/dd').format(_selectedDate!);
      });
    }
  }

  Future<void> _pickImage() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      imageQuality: 85,
    );

    if (picked != null) {
      setState(() {
        _selectedImage = picked;
      });
    }
  }

  Future<void> _createPost() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      PostModel newPost = PostModel(
        likes: 0,
        postDate: DateTime.now().toUtc(),
        reviewDate: DateTime.parse(_dateController.text.replaceAll('/', '-')),
        rating: _rating,
        userName: 'static for now',
        restaurant: _restaurantTitleController.text.trim(),
        postBody: _reviewBodyController.text.trim(),
        postId: '',
      );

      await postService.createPost(newPost, imageFile: _selectedImage);

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to post review: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Compose a Review'),
      content: SizedBox(
        width: 500,
        height: 550,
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

                const SizedBox(height: 20),

                if (_selectedImage != null) ...[
                  Stack(
                    alignment: Alignment.topRight,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child:
                        Image.file(
                          File(_selectedImage!.path),
                          height: 150,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      IconButton(
                        icon: const CircleAvatar(
                          backgroundColor: Colors.black54,
                          radius: 14,
                          child: Icon(Icons.close, size: 16, color: Colors.white),
                        ),
                        onPressed: _isSubmitting
                            ? null
                            : () => setState(() => _selectedImage = null),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],

                OutlinedButton.icon(
                  onPressed: _isSubmitting ? null : _pickImage,
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  label: Text(
                    _selectedImage == null
                        ? 'Add Photo (Optional)'
                        : 'Change Photo',
                  ),
                ),

                const SizedBox(height: 20),

                RatingBar.builder(
                  initialRating: 1,
                  minRating: 1,
                  allowHalfRating: true,
                  direction: Axis.horizontal,
                  itemCount: 5,
                  itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
                  itemBuilder: (context, _) => const Icon(
                    Icons.star,
                    color: Colors.orangeAccent,
                  ),
                  onRatingUpdate: (rating) {
                    _rating = rating;
                  },
                ),

                const SizedBox(height: 20),

                FilledButton(
                  onPressed: _isSubmitting ? null : _createPost,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.deepOrangeAccent,
                    foregroundColor: Colors.white,
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Text('Post Review'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}