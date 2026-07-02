import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/post_model.dart';

class DebugHiveScreen extends StatelessWidget {
  const DebugHiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<Post>('posts');

    return Scaffold(
      appBar: AppBar(title: Text('Debug Hive: (${box.length} posts/${box.keys.length} keys)')),
      body: ValueListenableBuilder<Box<Post>>(
        valueListenable: box.listenable(),
        builder: (context, box, _) {
          if (box.isEmpty) {
            return const Center(child: Text('Box kosong'));
          }

          final keys = box.keys.toList(); // ambil key, BUKAN index posisi

          return ListView.builder(
            itemCount: keys.length,
            itemBuilder: (context, index) {
              final key = keys[index];
              final post = box.get(key); // ambil pakai key, bukan getAt(index)

              if (post == null) return const SizedBox.shrink();

              return ListTile(
                leading: Text('${index + 1}'),
                title: Text(post.title),
                subtitle: Text(
                  'ID: ${post.id}\n'
                  'Type: ${post.type}\n'
                  'Liked: ${post.isLiked} | Favorite: ${post.isFavorite}\n'
                  'URL: ${post.imageUrl}',
                ),
                isThreeLine: true,
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => box.delete(key), // hapus pakai key
                ),
              );
            },
          );
        },
      ),
    );
  }
}