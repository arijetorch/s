class Post {
  final String id;
  final String userId;
  final String name;
  final String lastname;
  final String userAvatar;
  final String mediaUrl;
  final String caption;
  final bool isLiked;
  final int likes;
  final List<String> comments;
  final bool isVideo;
  final DateTime createdAt;

  Post({
    required this.id,
    required this.userId,
    required this.name,
    required this.lastname,
    required this.userAvatar,
    required this.mediaUrl,
    required this.caption,
    required this.isLiked,
    required this.likes,
    required this.comments,
    required this.isVideo,
    required this.createdAt,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['_id'],
      userId: json['userId'],
      name: json['name'],
      lastname: json['lastname'],
      userAvatar: json['userAvatar'],
      mediaUrl: json['mediaUrl'],
      caption: json['caption'] ?? '',
      isLiked: json['isLiked'],
      likes: json['likes'],
      comments: json['comments'],
      isVideo: json['isVideo'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
