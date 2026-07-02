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
  // tambah state baru
  PostType _selectedType = PostType.post;

  bool _isSaving = false;

  bool _isValidImageUrl(String value) {
    final uri = Uri.tryParse(value);
    return uri != null && uri.hasAbsolutePath && (uri.isScheme('HTTP') || uri.isScheme('HTTPS'));
  }

  Future<void> _savePost() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

final newPost = Post(
  id: const Uuid().v4(),
  title: _titleController.text.trim(),
  description: _descriptionController.text.trim(),
  imageUrl: _imageUrlController.text.trim(),
  createdAt: DateTime.now(),
  type: _selectedType, // <- ini yang bikin cuma 1 type ke-upload
);

    await context.read<PostProvider>().addPost(newPost);

    if (mounted) Navigator.pop(context);
  }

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
        title: const Text('Tambah Postingan', style: TextStyle(color: textPrimary,fontWeight: FontWeight.bold)),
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

                  if (_imageUrlController.text.trim().isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        height: 250,
                        width: double.infinity,
                        color: Colors.grey[200],
                        child: Image.network(
                          _imageUrlController.text.trim(),
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Center(
                            child: Icon(Icons.broken_image, color: Colors.grey),
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 20),
                  SegmentedButton<PostType>(
                    style: SegmentedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Color.fromARGB(255, 255, 255, 255), width: 1.5),

                      selectedBackgroundColor: Colors.white,
                      selectedForegroundColor: Colors.black ,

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
                        borderSide: const BorderSide(color: Color.fromARGB(255, 255, 255, 255), width: 1),
                      ),

                      // border kondisi FOKUS (lagi diketik/di-tap)
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color.fromARGB(255, 255, 255, 255), width: 2),
                      ),

                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Wajib diisi';
                      if (!_isValidImageUrl(v.trim())) return 'URL tidak valid';
                      return null;
                    },
                    onChanged: (_) => setState(() {}), // trigger preview refresh
                  ),
                  const SizedBox(height: 12),

                  // preview live
                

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
                        borderSide: const BorderSide(color: Color.fromARGB(255, 255, 255, 255), width: 1),
                      ),

                      // border kondisi FOKUS (lagi diketik/di-tap)
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color.fromARGB(255, 255, 255, 255), width: 2),
                      ),
                      ),
                      
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 4,
                    style: const TextStyle(color: textPrimary),
                    decoration: InputDecoration(
                      labelText: 'Deskripsi',
                      floatingLabelBehavior: FloatingLabelBehavior.always,
                      labelStyle: const TextStyle(color: textSecondary),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 0, 0, 0), // fix: balikin ke gelap, konsisten sama field lain

                      // border kondisi NORMAL (belum difokus)
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color.fromARGB(255, 255, 255, 255), width: 1),
                      ),

                      // border kondisi FOKUS (lagi diketik/di-tap)
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color.fromARGB(255, 255, 255, 255), width: 2),
                      ),

                      // border kondisi ERROR (validasi gagal)
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Colors.red, width: 1),
                      ),

                      // border kondisi ERROR + lagi difokus bersamaan
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Colors.red, width: 2),
                      ),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _isSaving ? null : _savePost,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      side: const BorderSide(
                        color: Color.fromARGB(255, 255, 255, 255),
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _isSaving
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Simpan Postingan', style: TextStyle(fontWeight: FontWeight.bold,color: Color.fromARGB(255, 255, 255, 255))),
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