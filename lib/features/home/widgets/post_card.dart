import 'package:flutter/material.dart';
import '../models/post_model.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/color.dart';

class PostCard extends StatelessWidget {
  final Post post;
  final VoidCallback onLike;
  final VoidCallback onFavorite;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit; // tambahkan callback untuk update

  const PostCard({
    super.key,
    required this.post,
    required this.onLike,
    required this.onFavorite,
    this.onDelete,
    this.onEdit,
  });

  // menghimpun fungsi popup untuk delete data / postingan
  Future<void> _showDeleteConfirmation(BuildContext context) async {
    // memberitahu bahwa variable confirm itu harus menunggu aksi user untuk melanjutkan alur code menggunakan await
    // dengan menggunakan boolean user akan di beri 2 pilihan yang akan mengubah value dari confirm (true/false)
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Post?'),
        content: const Text('Post ini akan dihapus permanen.'),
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

// JIKA VALUE CONNFIM adalah true maka jalankan proses delete
    if (confirm == true) {
      onDelete!();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color.fromARGB(255, 0, 0, 0),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(width: 1, color: Colors.grey),
      ),

      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // batas username
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),

            child: Text(
              'username',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Divider(height: 1),
          // image generated
          AspectRatio(
            aspectRatio: 1 / 1, // rasio aspek 1:1
            child: Image.network(
              post.imageUrl,
              fit: BoxFit.contain,
              // untuk mengatur loading screen 
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child; // sudah selesai load
                return Container(
                  color: Colors.grey[200],
                  alignment: Alignment.center,
                  child: CircularProgressIndicator(
                    color: Colors.blue,
                    strokeWidth: 2,
                    value: progress.expectedTotalBytes != null
                        ? progress.cumulativeBytesLoaded /
                              progress.expectedTotalBytes!
                        : null,
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1, color: Colors.grey),
          // batas tombol like, favorite, delete
          Row(
            children: [
              SizedBox(width: 10),
              IconButton(
                padding: const EdgeInsets.all(
                  8,
                ), // <- jarak dari tepi tombol ke icon
                icon: Icon(
                  post.isLiked ? Icons.favorite : Icons.favorite_border,
                  color: post.isLiked
                      ? Colors.red
                      : const Color.fromARGB(221, 255, 255, 255),
                ),
                onPressed: onLike,
              ),

              IconButton(
                icon: Icon(
                  post.isFavorite ? Icons.bookmark : Icons.bookmark_border,
                  color: post.isFavorite
                      ? const Color.fromARGB(255, 255, 255, 255)
                      : const Color.fromARGB(255, 255, 255, 255),
                ),
                onPressed: onFavorite,
              ),
              const Spacer(),
              // ingin adalah indikator true / false yang mana onDelete ini tidak booleh null jadi tombol itu beradi di kondisi true / false jika di pencet akan mengarahkan ke halaman masing masing yang di tuju
              if (onDelete != null)
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.grey),
                  onPressed: () => _showDeleteConfirmation(context),
                ),
              if (onEdit != null)
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.grey),
                  onPressed: () => onEdit!(),
                ),
              SizedBox(width: 10),
            ],
          ),
          const Divider(height: 1, color: Colors.grey),
          SizedBox(height: 1),

          Row(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: Text(
                  style: TextStyle(color: Colors.white),
                  'Liked: ${post.likeCount} | ${post.isFavorite ? 'Tersimpan' : 'Tidak Tersimpan'}\n',
                ),
              ),
            ],
          ),
          // batas judul
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Text(
              post.title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.white,
              ),
            ),
          ),
          // batas deskripsi
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Text(
              post.description,
              style: TextStyle(color: const Color.fromARGB(255, 255, 255, 255)),
            ),
          ),
          // batas jumlah like
        ],
      ),
    );
  }
}
