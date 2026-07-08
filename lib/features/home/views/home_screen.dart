import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/post_provider.dart';
import '../widgets/post_card.dart';
import '../../../core/theme/color.dart';
import '../widgets/story_list.dart';
import 'add_post_screen.dart';
import 'update_post_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching; 
      // !_isSearching = true -> masuk mode search
      if (!_isSearching) {
        // pas ditutup, bersihin keyword biar list balik nampilin semua post
        _searchController.clear();
        context.read<PostProvider>().search('');
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: mainColor,
      appBar: AppBar(
        backgroundColor: mainColor,
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(color: textPrimary),
                onChanged: (v) => context.read<PostProvider>().search(v),
                decoration: InputDecoration(
                  hintText: 'Cari postingan...',
                  hintStyle: TextStyle(color: textSecondary),
                  filled: true,
                  fillColor: const Color.fromARGB(255, 40, 40, 40),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                ),
              )
            : const Text(
                'NadaGram',
                style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
              ),
        actions: [
          if (!_isSearching)
            IconButton(
              icon: const Icon(Icons.add_box_outlined, color: textPrimary),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddPostScreen()),
              ),
            ),
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search, color: textPrimary),
            onPressed: _toggleSearch,
            // mengubah serach manjadi kondisi true/false, kalau true muncul textfield, kalau false muncul title
          ),
          Divider(color: const Color.fromARGB(255, 255, 255, 255), height: 20,),
        ],
        centerTitle: false,
      ),
      body: Column(
        children: [
          if (!_isSearching) ...[
            const StoryList(),
            const Divider(height: 1, color: Colors.grey),
          ],
          Expanded(
            child: Consumer<PostProvider>(
              builder: (context, postProvider, _) {
                final posts = postProvider.posts;

                if (posts.isEmpty) {
                  return Center(
                    child: Text(
                      _isSearching ? 'Tidak ada hasil.' : 'Belum ada postingan.',
                      style: const TextStyle(color: Colors.white),
                    ),
                  );
                }

                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 800),
                    child: ListView.builder(
                      shrinkWrap: false,
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: posts.length,
                      itemBuilder: (context, index) {
                        final post = posts[index];
                        return PostCard(
                          post: post,
                          onLike: () => postProvider.toggleLike(post),
                          onFavorite: () => postProvider.toggleFavorite(post),
                          onDelete: () => postProvider.deletePost(post.id),
                          onEdit: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EditPostScreen(post: post),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}