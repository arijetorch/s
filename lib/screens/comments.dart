import 'package:flutter/material.dart';
import 'package:app/models/post.dart';
import 'package:app/services/auth_services.dart';

class AllCommentsPage extends StatefulWidget {
  final Post post;

  const AllCommentsPage({super.key, required this.post});

  @override
  State<AllCommentsPage> createState() => _AllCommentsPageState();
}

class _AllCommentsPageState extends State<AllCommentsPage> {
  final commentController = TextEditingController();
  List<Comment> comments = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadComments();
  }

  Future<void> loadComments() async {
    try {
      final fetchedComments = await AuthService().getComments(widget.post.id);
      setState(() {
        comments = fetchedComments.cast<Comment>();
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  void sendComment() {
    final text = commentController.text.trim();
    if (text.isNotEmpty) {
      setState(() {
        comments.add(Comment(
          text: text,
          likes: 0,
          username: "User",
        ));
        commentController.clear();
      });
    }
  }

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("All Comments")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : comments.isEmpty
              ? const Center(child: Text("No comments available"))
              : ListView.builder(
                  itemCount: comments.length,
                  itemBuilder: (context, index) {
                    final comment = comments[index];
                    return CommentItem(comment: comment);
                  },
                ),
      bottomSheet: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: commentController,
                decoration: const InputDecoration(hintText: 'Add a comment...'),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.send),
              onPressed: sendComment,
            ),
          ],
        ),
      ),
    );
  }
}

class CommentItem extends StatefulWidget {
  final Comment comment;

  const CommentItem({super.key, required this.comment});

  @override
  State<CommentItem> createState() => _CommentItemState();
}

class _CommentItemState extends State<CommentItem> {
  bool isLiked = false;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(child: Text(widget.comment.username[0])),
      title: Text(widget.comment.username),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.comment.text),
          Row(
            children: [
              IconButton(
                icon: Icon(
                  isLiked ? Icons.favorite : Icons.favorite_border,
                  color: isLiked ? Colors.red : Colors.black,
                ),
                onPressed: () {
                  setState(() {
                    isLiked = !isLiked;
                    widget.comment.likes += isLiked ? 1 : -1;
                  });
                },
              ),
              Text('${widget.comment.likes}'),
            ],
          ),
        ],
      ),
    );
  }
}

class Comment {
  final String text;
  int likes;
  final String username;

  Comment({required this.text, required this.likes, required this.username});
}
