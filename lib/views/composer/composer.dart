import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../models/post_model.dart';
import '../../models/venue.dart';
import '../../services/post_service.dart';

class Composer extends StatefulWidget {
  const Composer({super.key, required this.store, this.venue});
  final PostService store;
  final Venue? venue;

  @override
  State<Composer> createState() => _ComposerState();
}

class _ComposerState extends State<Composer> {
  final _formKey = GlobalKey<FormState>();
  late final _restaurant = TextEditingController(text: widget.venue?.name);
  final _review = TextEditingController();
  DateTime _date = DateUtils.dateOnly(DateTime.now());
  int _rating = 5;
  Uint8List? _photo;
  bool _posting = false;
  bool _pickingPhoto = false;
  String? _error;

  @override
  void dispose() {
    _restaurant.dispose();
    _review.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (mounted && date != null) setState(() => _date = date);
  }

  Future<void> _pickPhoto(ImageSource source) async {
    setState(() => _pickingPhoto = true);
    try {
      final file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 900,
        maxHeight: 900,
        imageQuality: 70,
      );
      if (file == null || !mounted) return;
      if (await file.length() > 150 * 1024) {
        if (mounted) {
          setState(
            () =>
                _error = 'Choose a smaller meal photo (150 KB after resizing).',
          );
        }
        return;
      }
      final bytes = await file.readAsBytes();
      if (mounted) {
        setState(() {
          _photo = bytes;
          _error = null;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not open the photo picker.');
    } finally {
      if (mounted) setState(() => _pickingPhoto = false);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _posting = true;
      _error = null;
    });
    final store = widget.store;
    final photo = _photo;
    try {
      await store.createPost(
        PostModel(
          id: store.newId(),
          userId: store.userId,
          userName: store.userName,
          restaurant: _restaurant.text.trim(),
          postBody: _review.text.trim(),
          rating: _rating.toDouble(),
          reviewDate: _date,
          postDate: DateTime.now(),
          placeId: widget.venue?.id,
          photo: photo == null ? null : base64Encode(photo),
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() {
          _posting = false;
          _error = 'Could not publish your review. Try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_posting,
    child: AlertDialog(
      scrollable: true,
      title: const Text('Write a review'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _restaurant,
                readOnly: widget.venue != null,
                maxLength: 120,
                decoration: const InputDecoration(labelText: 'Restaurant'),
                validator: (value) =>
                    value!.trim().isEmpty ? 'Enter a restaurant' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _review,
                maxLength: 250,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Your review',
                  alignLabelWithHint: true,
                ),
                validator: (value) =>
                    value!.trim().isEmpty ? 'Enter a review' : null,
              ),
              Wrap(
                children: List.generate(
                  5,
                  (index) => IconButton(
                    tooltip: '${index + 1} stars',
                    onPressed: _posting
                        ? null
                        : () => setState(() => _rating = index + 1),
                    icon: Icon(
                      index < _rating ? Icons.star : Icons.star_border,
                    ),
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: _posting ? null : _pickDate,
                icon: const Icon(Icons.calendar_today),
                label: Text('Visited ${DateFormat.yMMMd().format(_date)}'),
              ),
              Wrap(
                spacing: 8,
                children: [
                  TextButton.icon(
                    onPressed: _posting || _pickingPhoto
                        ? null
                        : () => _pickPhoto(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: const Text('Camera'),
                  ),
                  TextButton.icon(
                    onPressed: _posting || _pickingPhoto
                        ? null
                        : () => _pickPhoto(ImageSource.gallery),
                    icon: const Icon(Icons.photo_outlined),
                    label: const Text('Gallery'),
                  ),
                ],
              ),
              if (_photo case final photo?) ...[
                Image.memory(
                  photo,
                  height: 100,
                  errorBuilder: (_, _, _) =>
                      const Text('Photo preview unavailable'),
                ),
                TextButton(
                  onPressed: _posting
                      ? null
                      : () => setState(() => _photo = null),
                  child: const Text('Remove photo'),
                ),
              ],
              if (_error case final error?)
                Text(
                  error,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _posting ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _posting || _pickingPhoto ? null : _submit,
          child: Text(_posting ? 'Publishing…' : 'Publish'),
        ),
      ],
    ),
  );
}
