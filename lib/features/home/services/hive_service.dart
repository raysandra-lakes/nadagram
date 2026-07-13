import 'package:hive_ce/hive.dart';
import '../models/post_model.dart';

class HiveService {
  static const String boxName = 'posts';

  Box<Post> get _box => Hive.box<Post>(boxName);

  List<Post> getAllPosts() {
    final posts = _box.values.toList();
    posts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return posts;
  }

  Future<void> addPost(Post post) async {
    await _box.put(post.id, post);
  }

  Future<void> updatePost(Post post) async {
    await post.save(); // pakai method bawaan HiveObject
  }

  Future<void> deletePost(String id) async {
    await _box.delete(id);
  }
}