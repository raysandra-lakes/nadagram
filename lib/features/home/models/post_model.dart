import 'package:hive_ce/hive.dart';

part 'post_model.g.dart'; // <- WAJIB, file ini akan di-generate otomatis

@HiveType(typeId: 1) // typeId HARUS beda dari PostAdapter lama (yang pakai 0)
enum PostType {
  @HiveField(0)
  post,
  @HiveField(1)
  story,
}

@HiveType(typeId: 0)
class Post extends HiveObject {
  @HiveField(0)
  String id;
  @HiveField(1)
  String title;
  @HiveField(2)
  String description;
  @HiveField(3)
  String imageUrl;
  @HiveField(4)
  bool isLiked;
  @HiveField(5)
  bool isFavorite;
  @HiveField(6)
  DateTime createdAt;
  @HiveField(7)
  PostType type;
  @HiveField(8)
  int likeCount;

  Post({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    this.isLiked = false,
    this.isFavorite = false,
    required this.createdAt,
    this.type = PostType.post,
    this.likeCount = 0,
  });
}