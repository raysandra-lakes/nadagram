import 'package:flutter/material.dart';
import '../models/post_model.dart';
import '../../../core/theme/color.dart';

class PostCard extends StatelessWidget {
  final Post post;
  final VoidCallback onLike;
  final VoidCallback onFavorite;
  final VoidCallback? onDelete;

  const PostCard({
    super.key,
    required this.post,
    required this.onLike,
    required this.onFavorite,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color.fromARGB(255, 0, 0, 0),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // batas username
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
            child: Text(post.title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16,color: Colors.white)),
          ),
          // image generated
            SizedBox(
              width: double.infinity,
              height: 400,
              child: Image.network(
                post.imageUrl,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child; // sudah selesai load
                  return Container(
                    color: Colors.grey[200],
                    alignment: Alignment.center,
                    child: const CircularProgressIndicator(strokeWidth: 2),
                  );
                },
                errorBuilder: (_, __, ___) => Container(
                  color: Colors.grey[300],
                  alignment: Alignment.center,
                  child: const Icon(Icons.broken_image, color: Colors.grey),
                ),
              ),
            ),
            // batas tombol like, favorite, delete
          Row(
            children: [
              IconButton(
                icon: Icon(
                  post.isLiked ? Icons.favorite : Icons.favorite_border,
                  color: post.isLiked ? Colors.red : const Color.fromARGB(221, 255, 255, 255),
                ),
                onPressed: onLike,
              ),
              IconButton(
                icon: Icon(
                  post.isFavorite ? Icons.bookmark : Icons.bookmark_border,
                  color: post.isFavorite ? const Color.fromARGB(255, 255, 255, 255) : const Color.fromARGB(255, 255, 255, 255),
                ),
                onPressed: onFavorite,
              ),
              const Spacer(),
              if (onDelete != null)
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.grey),
                  onPressed: onDelete,
                ),
            ],
          ),
          // batas deskripsi
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Text(
              post.description,
              style: TextStyle(
                color: const Color.fromARGB(255, 255, 255, 255)
                )
              ),
            ),
            // batas jumlah like
        ],
      ),
    );
  }
}