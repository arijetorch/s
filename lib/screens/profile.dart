import 'package:flutter/material.dart';
import 'package:app/services/auth_services.dart';
import 'package:app/models/account.dart';
import 'package:app/models/post.dart';

class UserProfileScreen extends StatefulWidget {
  final Account user;
  const UserProfileScreen({super.key, required this.user});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final AuthService _authService = AuthService();
  List<Post> userPosts = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserPosts();
  }

  Future<void> _loadUserPosts() async {
    print("Fetching posts for userId: ${widget.user.id}");
    final posts = await _authService
        .fetchPostsByUser(widget.user.id); // or use userId if available
    setState(() {
      userPosts = posts;
      isLoading = false;
    });
  }

  Future<void> _likePost(String postId) async {
    await _authService.likePost(postId);
    await _loadUserPosts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Profile Header
                  CircleAvatar(
                    radius: 50,
                    backgroundImage: NetworkImage(widget.user.imageUrl),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${widget.user.name} ${widget.user.lastName}',
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Text(widget.user.job,
                      style: const TextStyle(color: Colors.grey)),
                  const SizedBox(height: 8),
                  Text(
                    widget.user.bio,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('${widget.user.followers.length} followers',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      const Text(' • '),
                      Text('${widget.user.following.length} following',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.favorite_border),
                        label: const Text("Like"),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.message_outlined),
                        label: const Text("Message"),
                      ),
                    ],
                  ),
                  const Divider(height: 40),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text("Posts",
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 10),

                  // Posts List
                  ...userPosts.map((post) => Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        elevation: 3,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: CircleAvatar(
                                  backgroundImage:
                                      NetworkImage(widget.user.imageUrl),
                                ),
                                title: Text(
                                    '${widget.user.name} ${widget.user.lastName}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                                subtitle: Text(widget.user.job),
                                trailing: const Icon(Icons.more_horiz),
                              ),
                              const SizedBox(height: 10),
                              Text(post.caption ?? "No content",
                                  style: const TextStyle(fontSize: 16)),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                children: (post.caption.split(" ") ?? [])
                                    .where((word) => word.startsWith("#"))
                                    .map((tag) {
                                  return Chip(label: Text(tag));
                                }).toList(),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                  '${post.likes} likes • ${post.comments.length} comments'),
                              const Divider(),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: [
                                  TextButton.icon(
                                    onPressed: () => _likePost(post.id),
                                    icon: const Icon(Icons.thumb_up_off_alt),
                                    label: const Text("Like"),
                                  ),
                                  TextButton.icon(
                                    onPressed:
                                        () {}, // Add comment function later
                                    icon: const Icon(Icons.comment_outlined),
                                    label: const Text("Comment"),
                                  ),
                                  TextButton.icon(
                                    onPressed: () {}, // Add share feature
                                    icon: const Icon(Icons.share),
                                    label: const Text("Share"),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      )),
                ],
              ),
            ),
    );
  }
}
