import 'package:hive/hive.dart';

enum PostType { post, story }

class Post extends HiveObject {
  String id;
  String title;
  String description;
  String imageUrl;
  bool isLiked;
  int likeCount;
  bool isFavorite;
  DateTime createdAt;
  PostType type;

  Post({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    this.isLiked = false,
    this.likeCount = 0,
    this.isFavorite = false,
    required this.createdAt,
    this.type = PostType.post,
  });
}
