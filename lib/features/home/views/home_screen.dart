import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/post_provider.dart';
import '../widgets/post_card.dart';
import '../../../core/theme/color.dart';
import '../widgets/story_list.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: mainColor,
      appBar: AppBar(
        backgroundColor: mainColor,
        title: const Text(
          'MyInsta',
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_box_outlined, color: textPrimary),
            onPressed: () {
              // Aksi ketika tombol add ditekan
            },
          ),
          IconButton(
            icon: const Icon(Icons.search, color: textPrimary),
            onPressed: () {},
          ),
        ],
        centerTitle: false,
      ),
      body: Column(
        children: [
          // Row story — pakai StoryList yang reuse data Post asli
          const StoryList(),
          const Divider(height: 1, color: Colors.grey),

          Expanded(
            child: Consumer<PostProvider>(
              builder: (context, postProvider, _) {
                final posts = postProvider.posts;

                if (posts.isEmpty) {
                  return const Center(
                    child: Text(
                      'Belum ada postingan.',
                      style: TextStyle(color: Colors.white),
                    ),
                  );
                }

                return Container(
                  color: mainColor,
                  child: Center(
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
                          );
                        },
                      ),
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