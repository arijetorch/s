class Account {
  final String id;
  final String name;
  final String lastName;
  final int age;
  final int likes;
  final String type;
  final String job;
  final String imageUrl;
  final String bio;
  final List<String> followers;
  final List<String> following;
  final List<String> competences;

  Account({
    required this.id,
    required this.name,
    required this.lastName,
    required this.age,
    required this.likes,
    required this.type,
    required this.job,
    required this.imageUrl,
    required this.bio,
    required this.followers,
    required this.following,
    this.competences = const [],
  });
}
