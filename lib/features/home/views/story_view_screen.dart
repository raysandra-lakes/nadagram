import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/post_model.dart';
import '../providers/post_provider.dart';
import 'update_post_screen.dart';

class StoryViewerScreen extends StatefulWidget {
  final List<Post> posts;
  final int initialIndex;
// tambahkan parameter opsional untuk EditPostScreen

  const StoryViewerScreen({
    super.key,
    required this.posts,
    required this.initialIndex,
 // inisialisasi parameter opsional
  });

  @override
  State<StoryViewerScreen> createState() => _StoryViewerScreenState();
}

class _StoryViewerScreenState extends State<StoryViewerScreen> {
  late final PageController _pageController;
  late List<Post> _posts; // salinan lokal, biar bisa dikurangi pas delete
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _posts = List.from(widget.posts);
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
  Future<void> _editStory(Post post) async { // navigasi ke EditPostScreen
    await Navigator.push<Post>(
      context,
      MaterialPageRoute(
        builder: (context) => EditPostScreen(post: post),
      ),
    );


    if (mounted) setState(() {});
  }

  Future<void> _deleteStory(Post post) async {
    // konfirmasi dulu biar nggak kehapus nggak sengaja
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Story?'),
        content: const Text('Story ini akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    // hapus dari Hive lewat provider
    await context.read<PostProvider>().deletePost(post.id);

    setState(() {
      _posts.removeAt(_currentIndex);
    });

    if (_posts.isEmpty) {
      // udah nggak ada story tersisa, tutup viewer
      if (mounted) Navigator.pop(context);
    } else if (_currentIndex >= _posts.length) {
      // kalau yang dihapus itu story terakhir dalam list, mundur 1
      setState(() => _currentIndex = _posts.length - 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_posts.isEmpty) return const SizedBox.shrink();

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: PageView.builder(
          controller: _pageController,
          itemCount: _posts.length,
          onPageChanged: (index) => setState(() => _currentIndex = index),
          itemBuilder: (context, index) {
            final post = _posts[index];
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          post.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.white,
                        ),
                        onPressed: () => _deleteStory(post) // <- tombol delete
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.edit,
                          color: Colors.white,
                        ),
                        onPressed: () => _editStory(post), // <- tombol edit
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Image.network(
                    post.imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Center(
                      child: Icon(
                        Icons.broken_image,
                        color: Colors.white54,
                        size: 48,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
