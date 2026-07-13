import 'package:flutter/foundation.dart';
import '../models/post_model.dart';
import '../services/hive_service.dart';

class PostProvider extends ChangeNotifier {
  // ini adalah hive service, dan provider ini adalah penghubung antara view dan hive
  final HiveService _hiveService = HiveService();

  List<Post> _allPosts = [];
  List<Post> _filteredPosts = [];
  // untuk keyword pada search bar
  String _keyword = '';

  // membuat fungsi untuk memunculkan posting berdasarkan posttype (post) yang sudah di filter di search
  List<Post> get posts =>
      _filteredPosts.where((p) => p.type == PostType.post).toList();

  // untuk filter data bertipe stories
  List<Post> get stories =>
      _allPosts.where((p) => p.type == PostType.story).toList();

  String get keyword => _keyword;

  Future<void> refresh() async {
  // beri jeda kecil biar animasi RefreshIndicator terlihat
  await Future.delayed(const Duration(milliseconds: 500));
  loadPosts(); // reload ulang semua data dari Hive
}

  void loadPosts() {
    // _allPost mengambil data post dari hive
    _allPosts = _hiveService.getAllPosts();
    _applyFilter();
  }

  // digunakan untuk membuat postingan. dengan metode await sistem akan menunggu user untuk menginput data sebelum melanjutkan ke code berikut nya
  Future<void> addPost(Post post) async {
    await _hiveService.addPost(post);
    _allPosts.insert(0, post);
    _applyFilter();
  }

  // menghapus data post berdasarkan id
  Future<void> deletePost(String id) async {
    await _hiveService.deletePost(id);
    _allPosts.removeWhere((p) => p.id == id);
    // _applyFilter itu ibarat tombol refresh otomatis
    _applyFilter();
  }

  // 
  Future<void> toggleLike(Post post) async {
    // mengatur kondisi true/false dari post.isLiked, jika post.isLiked = true maka angka akan bertambah jika false maka akan berkurang
    post.isLiked = !post.isLiked;
    post.likeCount += post.isLiked ? 1 : -1;
    // menyimpan perubahan di hive sembari menunggu proses nya menggunakan await. data berupa angka
    await _hiveService.updatePost(post);
    // untuk otomatis merubah tampilan
    notifyListeners();
  }
  // sama seperti like, hanya tampilan nya saja yang berubah. data berupa true or false
  Future<void> toggleFavorite(Post post) async {
    post.isFavorite = !post.isFavorite;
    await _hiveService.updatePost(post);
    notifyListeners();
  }
// digunakan untuk menyimpan perubahan dari edit ke hive
  Future<void> editPost(Post post) async {
  await _hiveService.updatePost(post); // simpan perubahan ke Hive
  _applyFilter(); // refresh tampilan (siapa tau judul yang diubah kena filter search)
}

  // digunakan untuk keyword pencarian per huruf 
  void search(String value) {
    _keyword = value;
    _applyFilter();
  }

// fungsi update data filter
  void _applyFilter() {
    // jika keyword atau search kosong maka tampilkan seluruh post
    if (_keyword.trim().isEmpty) {
      _filteredPosts = List.from(_allPosts);
    } else {
      // fungsi jika search terisi maka akan memfilter post berdasarkan huruf
      final lower = _keyword.toLowerCase();
      _filteredPosts = _allPosts
          .where(
            (p) =>
            // filter di ambil berdasarkan deskripsi dan title
            // merubah sementara data text title dan deskripsi menjadi huruf kecil untuk di filter dengan mudah
                p.title.toLowerCase().contains(lower) ||
                p.description.toLowerCase().contains(lower),
          )
          .toList();
    }
    // lakukan pembangunan ulang pada setiap post card yang ter filter
    notifyListeners();
  }
}
