import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/color.dart';
import '../models/post_model.dart';
import '../providers/post_provider.dart';

class EditPostScreen extends StatefulWidget {
  final Post post;
  const EditPostScreen({super.key, required this.post});

  @override
  State<EditPostScreen> createState() => _EditPostScreenState();
}

// mendeklarasikan bahwa widget textfield di isi ke controller
class _EditPostScreenState extends State<EditPostScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _imageUrlController;
  late PostType _selectedType;

  bool _isSaving = false;
  bool _imageLoadFailed = false;

  @override

  // initstate berfungsi untuk memanggil kembali data yang sudah di isi dalam suatu post
  void initState() {
    super.initState();
    // isi field dengan data yang SUDAH ADA dari post yang mau diedit
    _titleController = TextEditingController(text: widget.post.title);
    _descriptionController = TextEditingController(text: widget.post.description);
    _imageUrlController = TextEditingController(text: widget.post.imageUrl);
    _selectedType = widget.post.type;
  }

  bool _isValidImageUrl(String value) {
    final uri = Uri.tryParse(value);
    return uri != null && uri.hasAbsolutePath && (uri.isScheme('HTTP') || uri.isScheme('HTTPS'));
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    if (_imageLoadFailed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gambar tidak bisa dimuat. Periksa kembali URL-nya.')),
      );
      return;
    }

    setState(() => _isSaving = true);

    // ubah langsung properti pada objek Post yang sama (bukan bikin objek baru)
    widget.post.title = _titleController.text.trim();
    widget.post.description = _descriptionController.text.trim();
    widget.post.imageUrl = _imageUrlController.text.trim();
    widget.post.type = _selectedType;

    await context.read<PostProvider>().editPost(widget.post);

    if (mounted) Navigator.popUntil(context, (route) => route.isFirst);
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
        title: const Text('Edit Postingan', style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold)),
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

                  if (_imageUrlController.text.trim().isNotEmpty) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        height: 250,
                        width: double.infinity,
                        color: Colors.grey[200],
                        child: Image.network(
                          _imageUrlController.text.trim(),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (mounted && !_imageLoadFailed) {
                                setState(() => _imageLoadFailed = true);
                              }
                            });
                            return Container(
                              color: Colors.red[50],
                              alignment: Alignment.center,
                              child: const Icon(Icons.broken_image, color: Colors.red, size: 40),
                            );
                          },
                        ),
                      ),
                    ),
                    if (_imageLoadFailed)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Row(
                          children: [
                            const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 18),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Gambar tidak bisa dirender. Pastikan URL benar.',
                                style: TextStyle(color: Colors.red[300], fontSize: 13),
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
                      side: const BorderSide(color: Colors.white, width: 1.5),
                      selectedBackgroundColor: Colors.white,
                      selectedForegroundColor: Colors.black,
                    ),
                    segments: const [
                      ButtonSegment(value: PostType.post, label: Text('Post'), icon: Icon(Icons.grid_on)),
                      ButtonSegment(value: PostType.story, label: Text('Story'), icon: Icon(Icons.auto_awesome_motion)),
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
                      labelStyle: const TextStyle(color: textSecondary),
                      filled: true,
                      fillColor: Colors.black,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Colors.white, width: 1),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Colors.white, width: 2),
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Wajib diisi';
                      if (!_isValidImageUrl(v.trim())) return 'URL tidak valid';
                      return null;
                    },
                    onChanged: (_) => setState(() => _imageLoadFailed = false),
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: _titleController,
                    style: const TextStyle(color: textPrimary),
                    decoration: InputDecoration(
                      labelText: 'Judul',
                      labelStyle: const TextStyle(color: textSecondary),
                      filled: true,
                      fillColor: Colors.black,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Colors.white, width: 1),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Colors.white, width: 2),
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
                      fillColor: Colors.black,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Colors.white, width: 1),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Colors.white, width: 2),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Colors.red, width: 1),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Colors.red, width: 2),
                      ),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 24),

                  ElevatedButton(
                    onPressed: _isSaving ? null : _saveChanges,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white, width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _isSaving
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Simpan Perubahan', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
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