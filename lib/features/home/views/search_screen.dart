import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../home/providers/post_provider.dart';
import '../../home/widgets/post_card.dart';
import '../../../core/theme/color.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          'Search',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          const Divider(height: 1, color: Colors.grey),
          Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 800),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  onChanged: (v) => context.read<PostProvider>().search(v),
                  style: const TextStyle(color: textSecondary),
                  decoration: InputDecoration(
                    hintText: 'Cari postingan...',
                    hintStyle: const TextStyle(color: Colors.grey),
                    prefixIcon: const Icon(Icons.search, color: textSecondary),
                    filled: true,
                    fillColor: Colors.grey[800],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Consumer<PostProvider>(
              builder: (_, provider, __) {
                final posts = provider.posts;

                if (posts.isEmpty) {
                  return const Center(
                    child: Text('Tidak ada hasil.', style: TextStyle(color: Colors.white)),
                  );
                }
                return Center(
                
                child: ConstrainedBox (
                  constraints: BoxConstraints(maxWidth: 800),
                child: ListView.builder(
                  itemCount: provider.posts.length,
                  itemBuilder: (_, i) => PostCard(
                    post: provider.posts[i],
                    onLike: () => provider.toggleLike(provider.posts[i]),
                    onFavorite: () =>
                        provider.toggleFavorite(provider.posts[i]),
                  ),
                )
                )
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
