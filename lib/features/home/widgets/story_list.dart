import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/post_provider.dart';
import '../views/story_view_screen.dart';
import 'story_avatar.dart';

class StoryList extends StatefulWidget {
  const StoryList({super.key});

  @override
  State<StoryList> createState() => _StoryListState();
}

class _StoryListState extends State<StoryList> {
  // nyimpen id post yang storinya udah dibuka, cuma di memory (sementara)
  final Set<String> _viewedIds = {};

  @override
  Widget build(BuildContext context) {
    return Consumer<PostProvider>(
      builder: (context, provider, _) {
        final stories = provider.stories;

        if (stories.isEmpty) return const SizedBox.shrink();

        return SizedBox(
          height: 108,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: stories.length, // <- fix: stories, bukan posts
            itemBuilder: (context, index) {
              final post = stories[index]; // <- fix: ambil elemen ke-index dari stories
              final isViewed = _viewedIds.contains(post.id);

              return Padding(
                padding: const EdgeInsets.only(right: 20),
                child: StoryAvatar(
                  imageUrl: post.imageUrl,
                  label: post.title,
                  isViewed: isViewed,
                  onTap: () {
                    setState(() => _viewedIds.add(post.id));
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => StoryViewerScreen(posts: stories, initialIndex: index),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }
}