// hapus import: image_picker, path_provider, dart:io
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/color.dart';
import '../models/post_model.dart';
import '../providers/post_provider.dart';

class AddPostScreen extends StatefulWidget {
  const AddPostScreen({super.key});
  @override
  State<AddPostScreen> createState() => _AddPostScreenState();
}

class _AddPostScreenState extends State<AddPostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imageUrlController = TextEditingController();
  // tampilan default dari _selectedType yaitu tampilan post
  PostType _selectedType = PostType.post;

  bool _isSaving = false;
  bool _imageLoadFailed = false; // <- state baru buat tracking gagal render

  bool _isValidImageUrl(String value) {
    final uri = Uri.tryParse(value);
    return uri != null &&
        uri.hasAbsolutePath &&
        (uri.isScheme('HTTP') || uri.isScheme('HTTPS'));
  }

  Future<void> _savePost() async {
    // di gunakan sebagai validator untuk form, jika form terisi dengan benar alia true maka lanjutkan jika tidak maka return / kembalikan. karena menggunakan ? (safe navigation operator) maka current state bisa null, agar terhindar dari crash
    if (_formKey.currentState?.validate() != true) return;
    if (_imageLoadFailed) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gambar tidak bisa dimuat. Periksa kembali URL-nya.')),
        );
        return;
}

    // ini berfungsi untuk setstate _isSaving menjadi true agar
    setState(() => _isSaving = true);

    // for (int i = 0; i < 1000; i++) {
      // di gunakan untuk sebagai blueprint yang nanti nya di render menjadi object
      // jika ada data baru fungsi ini akan membangun postingan sesuai data baru yang di buat
      final newPost = Post(
        id: const Uuid().v4(),
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        imageUrl: _imageUrlController.text.trim(),
        createdAt: DateTime.now(),
        type: _selectedType,
      );

      // menunggu user / sistem menyelesaikan proses, dan mengirim data yang baru di buat ke provider
      await context.read<PostProvider>().addPost(newPost);

      // akan terjadi jika seluruh proses selasai dan akan menavigasi user ke halaman sebelum nya
      if (mounted) Navigator.pop(context);
    }
  // }

  // di gunakan untuk menghapus objeck dan source saat pindah halaman
  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: mainColor,
      appBar: AppBar(
        backgroundColor: mainColor,
        foregroundColor: textPrimary,
        title: const Text(
          'Tambah Postingan',
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 10),

                  // jika textediting tidak kosong / terisi maka akan memunnculkan tampilan / container preview gambar
                  // alur nya dalah jika persyaratan terpenuhi sistem akan mengeluarkan list yang ada di dalam if menjadi list dalam children di atas. karena tidak boleh ada list di dalam list
                  if (_imageUrlController.text.trim().isNotEmpty) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        height: 250,
                        width: double.infinity,
                        color: Colors.grey[200],
                        child: Image.network(
                          _imageUrlController.text.trim(),
                          // preview gambar yang di generate dari link
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (mounted && !_imageLoadFailed) {
                                setState(() => _imageLoadFailed = true);
                              }
                            });
                            // return yang terjadi pada box image preview ketika gagal image load 
                            return Container(
                              color: Colors.red[50],
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.broken_image,
                                color: Colors.red,
                                size: 40,
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    // pesan peringatan eksplisit di bawah image preview box
                    if (_imageLoadFailed)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.warning_amber_rounded,
                              color: Colors.red,
                              size: 18,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Gambar tidak bisa dirender. Pastikan URL benar dan bisa diakses.',
                                style: TextStyle(
                                  color: Colors.red[300],
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],

                  const SizedBox(height: 20),

                  SegmentedButton<PostType>(
                    style: SegmentedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      side: const BorderSide(
                        color: Color.fromARGB(255, 255, 255, 255),
                        width: 1.5,
                      ),
                      selectedBackgroundColor: Colors.white,
                      selectedForegroundColor: Colors.black,
                    ),
                    segments: const [
                      ButtonSegment(
                        value: PostType.post,
                        label: Text('Post'),
                        icon: Icon(Icons.grid_on),
                      ),
                      ButtonSegment(
                        value: PostType.story,
                        label: Text('Story'),
                        icon: Icon(Icons.auto_awesome_motion),
                      ),
                    ],
                    selected: {_selectedType},
                    onSelectionChanged: (newSelection) {
                      setState(() => _selectedType = newSelection.first);
                    },
                  ),
                  const SizedBox(height: 20),

                  TextFormField(
                    controller: _imageUrlController,
                    style: const TextStyle(color: textPrimary),
                    decoration: InputDecoration(
                      labelText: 'Link Gambar (URL)',
                      hintText: 'https://contoh.com/gambar.jpg',
                      labelStyle: const TextStyle(color: textSecondary),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 0, 0, 0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Color.fromARGB(255, 255, 255, 255),
                          width: 1,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Color.fromARGB(255, 255, 255, 255),
                          width: 2,
                        ),
                      ),
                    ),
                    validator: (imgUrl) {
                      // jika form nilai nya null atau kosong maka akan mengembalika teks ini saat di submit
                      if (imgUrl == null || imgUrl.trim().isEmpty)
                        return 'Wajib diisi';
                      // jika ada isi namun value nya tidak valid maka akan mengembalikan teks ini saat di submit
                      if (!_isValidImageUrl(imgUrl.trim()))
                        return 'URL tidak valid';

                      return null;
                    },
                    onChanged: (_) {
                      setState(() {
                        _imageLoadFailed = false; // reset tiap kali URL diganti
                      });
                    },
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: _titleController,
                    style: const TextStyle(color: textPrimary),
                    decoration: InputDecoration(
                      labelText: 'Judul',
                      labelStyle: const TextStyle(color: textSecondary),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 0, 0, 0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Color.fromARGB(255, 255, 255, 255),
                          width: 1,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Color.fromARGB(255, 255, 255, 255),
                          width: 2,
                        ),
                      ),
                    ),
                    // jika title kosong akan mengubah validator menjadi true dan akan menanggapi dengan tenary di bawah menggunakan simbol || (atau) itu adalah dua kondisi . dimana title itu null , atau kosong
                    validator: (title) =>
                        (title == null || title.trim().isEmpty)
                        ? 'Wajib diisi'
                        // arti dari null ini menunjukan bahwa teksfield sudah terpenuhi syarat nya 
                        : null,
                  ),
                  const SizedBox(height: 16),

                  // cara kerja dari dari teks field ini sama seperti title
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 4,
                    style: const TextStyle(color: textPrimary),
                    decoration: InputDecoration(
                      labelText: 'Deskripsi',
                      floatingLabelBehavior: FloatingLabelBehavior.always,
                      labelStyle: const TextStyle(color: textSecondary),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 0, 0, 0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Color.fromARGB(255, 255, 255, 255),
                          width: 1,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Color.fromARGB(255, 255, 255, 255),
                          width: 2,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Colors.red,
                          width: 1,
                        ),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Colors.red,
                          width: 2,
                        ),
                      ),
                    ),
                    // validator 
                    validator: (deskripsi) =>
                        (deskripsi == null || deskripsi.trim().isEmpty) ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 24),

                  // tombol untuk menjalakan fungsi menyimpan ke hive
                  ElevatedButton(
                    onPressed: _isSaving ? null : _savePost,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      side: const BorderSide(
                        color: Color.fromARGB(255, 255, 255, 255),
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text(
                            'Simpan Postingan',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color.fromARGB(255, 255, 255, 255),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
