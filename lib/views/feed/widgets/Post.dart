import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:intl/intl.dart';

import '../../../models/post_model.dart';
import '../../../services/user_service.dart';

class Post extends StatefulWidget {
  final PostModel data;

  const Post({super.key, required this.data});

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
  late UserService _userService;
  late String _postId;

  @override
  void initState() {
    super.initState();
    _userService = UserService();
    _likes = widget.data.likes;
    _reviewDate = DateFormat('MMM dd, yyyy').format(widget.data.reviewDate);
    _userName = widget.data.userName;
    _postBody = widget.data.postBody;
    _restaurant = widget.data.restaurant;
    _postId = widget.data.postId;
    _isSaved = false;
    _isLiked = false;
    _loadPostStatus();
  }

  Future<void> _loadPostStatus() async {
    final results = await Future.wait([
      _userService.isFavourited(widget.data.postId),
      _userService.isLiked(widget.data.postId),
    ]);

    if (!mounted) return;

    setState(() {
      _isSaved = results[0];
      _isLiked = results[1];
    });
  }

  void _toggleLiked() {
    _userService.toggleLike(_postId);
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

  void _toggleSaved() {
    _userService.toggleFavourite(_postId);
    setState(() {
      _isSaved = !_isSaved;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    // Replace `imageUrl` with the exact field name in your PostModel
    final String? photoUrl = widget.data.imageUrl;
    final bool hasImage = photoUrl != null && photoUrl.trim().isNotEmpty;

    final details = Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 17,
                backgroundColor: scheme.secondaryContainer,
                foregroundColor: scheme.onSecondaryContainer,
                child: Text(
                  _userName.characters.firstOrNull?.toUpperCase() ?? '?',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_restaurant, style: theme.textTheme.titleLarge),
                    Text(
                      '$_userName · $_reviewDate',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Semantics(
            label: '${widget.data.rating} out of 5 stars',
            child: Row(
              children: [
                RatingBar.builder(
                  itemSize: 24,
                  initialRating: widget.data.rating,
                  minRating: 1,
                  ignoreGestures: true,
                  direction: Axis.horizontal,
                  itemCount: 5,
                  itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
                  itemBuilder: (context, _) => const Icon(
                    Icons.star,
                    color: Colors.orangeAccent,
                  ),
                  onRatingUpdate: (rating) {},
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _postBody,
            style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
          ),
          const SizedBox(height: 10),
          Divider(height: 1, color: scheme.outlineVariant),
          Row(
            children: [
              TextButton.icon(
                onPressed: _toggleLiked,
                icon: Icon(_isLiked ? Icons.favorite : Icons.favorite_border),
                label: Text('$_likes', semanticsLabel: '$_likes likes'),
              ),
              const Spacer(),
              IconButton(
                tooltip: _isSaved ? 'Remove bookmark' : 'Bookmark review',
                onPressed: _toggleSaved,
                icon: Icon(_isSaved ? Icons.bookmark : Icons.bookmark_border),
              ),
            ],
          ),
        ],
      ),
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 14),
      // If there is no image, return ONLY details with zero extra layout space
      child: !hasImage
          ? details
          : LayoutBuilder(
        builder: (context, constraints) {
          final image = Image.network(
            photoUrl,
            fit: BoxFit.cover,
            semanticLabel: 'Meal photo for $_restaurant',
            errorBuilder: (context, error, stackTrace) =>
            const SizedBox.shrink(),
          );

          if (constraints.maxWidth >= 620) {
            return Row(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: SizedBox(
                      width: constraints.maxWidth * .38,
                      height: 188,
                      child: image,
                    ),
                  ),
                ),
                Expanded(child: details),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(aspectRatio: 2, child: image),
              details,
            ],
          );
        },
      ),
    );
  }
}
