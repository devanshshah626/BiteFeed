import 'package:material_ui/material_ui.dart';

import '../../../models/post_model.dart';
import '../../../models/review_comment.dart';
import '../../../services/post_service.dart';

class ReviewComments extends StatefulWidget {
  const ReviewComments({super.key, required this.post, required this.store});

  final PostModel post;
  final PostService store;

  @override
  State<ReviewComments> createState() => _ReviewCommentsState();
}

class _ReviewCommentsState extends State<ReviewComments> {
  final _text = TextEditingController();
  late final _comments = widget.store.commentsFor(widget.post.id);
  bool _sending = false;
  String? _error;

  Future<void> _send() async {
    final body = _text.text.trim();
    if (body.isEmpty || _sending) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await widget.store.addComment(widget.post.id, body);
      if (mounted) _text.clear();
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not add your comment.');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: FractionallySizedBox(
      heightFactor: .78,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Comments',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  tooltip: 'Close comments',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: widget.store,
                builder: (context, _) => StreamBuilder<List<ReviewComment>>(
                  stream: _comments,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Center(
                        child: Text('Comments are unavailable.'),
                      );
                    }
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final comments =
                        snapshot.data ??
                        widget.store.localComments(widget.post.id);
                    if (comments.isEmpty) {
                      return const Center(child: Text('No comments yet.'));
                    }
                    return ListView.builder(
                      itemCount: comments.length,
                      itemBuilder: (context, index) => ListTile(
                        title: Text(comments[index].author),
                        subtitle: Text(comments[index].body),
                      ),
                    );
                  },
                ),
              ),
            ),
            TextField(
              controller: _text,
              enabled: !_sending,
              maxLength: 250,
              decoration: InputDecoration(
                labelText: 'Your comment',
                errorText: _error,
              ),
              onSubmitted: (_) => _send(),
            ),
            FilledButton(
              onPressed: _sending ? null : _send,
              child: const Text('Send comment'),
            ),
          ],
        ),
      ),
    ),
  );
}
