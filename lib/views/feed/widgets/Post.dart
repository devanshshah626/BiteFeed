import 'package:bite_feed/services/post_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../models/PostModel.dart';
import '../../../services/user_service.dart';


class Post extends StatefulWidget {
  final PostModel data;
  final String? samplePhoto;

  const Post({super.key, required this.data, this.samplePhoto});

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
    //give defaults, then go get the real values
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



  void ToggleLiked(){
    // hard coded id for now, change with model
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

  void ToggleSaved() {
    _userService.toggleFavourite(_postId);
    setState(() {
      _isSaved = !_isSaved;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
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
                for (var index = 0; index < 5; index++)
                  Icon(
                    widget.data.rating >= index + 1
                        ? Icons.star
                        : widget.data.rating > index
                        ? Icons.star_half
                        : Icons.star_outline,
                    size: 18,
                    color: scheme.secondary,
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
                onPressed: (){_userService.toggleLike;},
                icon: Icon(_isLiked ? Icons.favorite : Icons.favorite_border),
                label: Text('$_likes', semanticsLabel: '$_likes likes'),
              ),
              const Spacer(),
              IconButton(
                tooltip: _isSaved ? 'Remove bookmark' : 'Bookmark review',
                onPressed: (){_userService.toggleFavourite;},
                icon: Icon(_isSaved ? Icons.bookmark : Icons.bookmark_border),
              ),
            ],
          ),
        ],
      ),
    );
    final photo = widget.samplePhoto;
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 14),
      child: photo == null
          ? details
          : LayoutBuilder(
              builder: (context, constraints) {
                final image = Image.asset(
                  photo,
                  fit: BoxFit.cover,
                  semanticLabel: 'Sample meal photo',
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
