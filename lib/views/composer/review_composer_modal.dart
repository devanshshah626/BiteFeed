import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class ReviewComposerModal extends StatefulWidget {
  const ReviewComposerModal({super.key});

  @override
  State<ReviewComposerModal> createState() => _ReviewComposerModalState();
}

class _ReviewComposerModalState extends State<ReviewComposerModal> {
  final _formKey = GlobalKey<FormState>();
  final _restaurantController = TextEditingController();
  final _reviewController = TextEditingController();

  int _rating = 0;
  DateTime _visitDate = DateTime.now();
  XFile? _selectedImage;
  bool _isSubmitting = false;

  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _restaurantController.dispose();
    _reviewController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1080,
        imageQuality: 85,
      );
      if (image != null) {
        setState(() => _selectedImage = image);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not pick image: $e')),
      );
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _visitDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _visitDate = picked);
    }
  }

  Future<void> _submitReview() async {
    if (!_formKey.currentState!.validate()) return;

    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a 1–5 star rating.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      await FirebaseFirestore.instance.collection('reviews').add({
        'restaurant': _restaurantController.text.trim(),
        'postBody': _reviewController.text.trim(),
        'rating': _rating,
        'reviewDate': Timestamp.fromDate(_visitDate),
        'createdAt': FieldValue.serverTimestamp(),
        'userName': 'Devansh Shah', // Replace with FirebaseAuth user once wired
        'likes': 0,
        'isLiked': false,
        'isSaved': false,
        'hasPhoto': _selectedImage != null,
      });

      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Review posted to BiteFeed!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to post review: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Widget _buildStarSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        final starValue = index + 1;
        return IconButton(
          onPressed: () => setState(() => _rating = starValue),
          icon: Icon(
            starValue <= _rating ? Icons.star_rounded : Icons.star_outline_rounded,
            color: starValue <= _rating ? Colors.amber : Colors.grey,
            size: 36,
          ),
        );
      }),
    );
  }

  Widget _buildImagePreview() {
    if (_selectedImage == null) return const SizedBox.shrink();

    return Stack(
      alignment: Alignment.topRight,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: kIsWeb
              ? Image.network(
                  _selectedImage!.path,
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                )
              : Image.file(
                  File(_selectedImage!.path),
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
        ),
        IconButton(
          onPressed: () => setState(() => _selectedImage = null),
          icon: const CircleAvatar(
            radius: 14,
            backgroundColor: Colors.black54,
            child: Icon(Icons.close, size: 16, color: Colors.white),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset + 20),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Drag handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),

                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'New Bite Review',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Restaurant Name
                TextFormField(
                  controller: _restaurantController,
                  decoration: const InputDecoration(
                    labelText: 'Restaurant Name',
                    hintText: 'e.g., Street Momo, Che Lahkeel',
                    prefixIcon: Icon(Icons.restaurant),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Enter a restaurant name'
                      : null,
                ),
                const SizedBox(height: 16),

                // Interactive 1-5 Star Rating
                const Text(
                  'Your Rating',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                _buildStarSelector(),
                const SizedBox(height: 12),

                // 250-char Micro-Review Input
                TextFormField(
                  controller: _reviewController,
                  maxLength: 250,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Micro-Review',
                    hintText: 'What did you order? Worth the hype?',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Write a quick review before posting'
                      : null,
                ),
                const SizedBox(height: 12),

                // Visit Date & Photo Actions Row
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickDate,
                        icon: const Icon(Icons.calendar_today, size: 18),
                        label: Text(DateFormat('MMM d, y').format(_visitDate)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      onPressed: () => _pickImage(ImageSource.camera),
                      tooltip: 'Take Meal Photo',
                      icon: const Icon(Icons.camera_alt_outlined),
                    ),
                    const SizedBox(width: 4),
                    IconButton.filledTonal(
                      onPressed: () => _pickImage(ImageSource.gallery),
                      tooltip: 'Choose from Gallery',
                      icon: const Icon(Icons.photo_library_outlined),
                    ),
                  ],
                ),

                if (_selectedImage != null) ...[
                  const SizedBox(height: 12),
                  _buildImagePreview(),
                ],

                const SizedBox(height: 20),

                // Submit Button
                FilledButton.icon(
                  onPressed: _isSubmitting ? null : _submitReview,
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send_rounded),
                  label: Text(_isSubmitting ? 'Posting...' : 'Post Review'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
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