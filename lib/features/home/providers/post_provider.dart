import 'package:flutter/foundation.dart';
import '../models/post_model.dart';
import '../services/hive_service.dart';

class PostProvider extends ChangeNotifier {
  final HiveService _hiveService = HiveService();

  List<Post> _allPosts = [];
  List<Post> _filteredPosts = [];
  String _keyword = '';

  // hanya post biasa, sudah kefilter search
  List<Post> get posts =>
      _filteredPosts.where((p) => p.type == PostType.post).toList();

  // hanya story, TIDAK ikut kefilter search (story emang ga ada search bar-nya)
  List<Post> get stories =>
      _allPosts.where((p) => p.type == PostType.story).toList();

  String get keyword => _keyword;

  void loadPosts() {
    _allPosts = _hiveService.getAllPosts();
    _applyFilter();
  }

  Future<void> addPost(Post post) async {
    await _hiveService.addPost(post);
    _allPosts.insert(0, post);
    _applyFilter();
  }

  Future<void> deletePost(String id) async {
    await _hiveService.deletePost(id);
    _allPosts.removeWhere((p) => p.id == id);
    _applyFilter();
  }

  Future<void> toggleLike(Post post) async {
    post.isLiked = !post.isLiked;
    post.likeCount += post.isLiked ? 1 : -1;
    await _hiveService.updatePost(post);
    notifyListeners();
  }

  Future<void> toggleFavorite(Post post) async {
    post.isFavorite = !post.isFavorite;
    await _hiveService.updatePost(post);
    notifyListeners();
  }
  Future<void> updatePost(Post post) async {
  await _hiveService.updatePost(post); // simpan perubahan ke Hive
  _applyFilter(); // refresh tampilan (siapa tau judul yang diubah kena filter search)
}

  void search(String value) {
    _keyword = value;
    _applyFilter();
  }

  void _applyFilter() {
    if (_keyword.trim().isEmpty) {
      _filteredPosts = List.from(_allPosts);
    } else {
      final lower = _keyword.toLowerCase();
      _filteredPosts = _allPosts
          .where(
            (p) =>
                p.title.toLowerCase().contains(lower) ||
                p.description.toLowerCase().contains(lower),
          )
          .toList();
    }
    notifyListeners();
  }
}
