import 'package:flutter/material.dart';
import 'package:myinsta/features/home/providers/post_provider.dart';
import 'package:provider/provider.dart';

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

  // ini adalah fungsi untuk toggle search mode, kalau true muncul textfield, kalau false muncul title
  void _toggleSearch() {
    setState(() {
      // ini mengubah kondisi _isSearching menjadi true/false, kalau true muncul textfield, kalau false muncul title
      _isSearching = !_isSearching;

      // kondisi di bawah ini akan terjadi kalau !_isSearching = true, artinya search mode ditutup, maka keyword search akan dikosongkan
      if (_isSearching == false) {
        // pas ditutup, bersihin keyword biar list balik nampilin semua post
        context.read<PostProvider>().search('');
      }
    });
  }

  // ini adalah fungsi untuk dispose controller search biar ga memory leak dari _searchController agar tidak menggunakan memori yang tidak perlu ketika widget ini dihapus dari widget tree.
  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: mainColor,
      appBar: AppBar(
        backgroundColor: mainColor,
        title: _isSearching
            // kalau _isSearching = true, maka muncul textfield untuk search, kalau false muncul title . ini di sebut ternary operator, kalau true muncul textfield, kalau false muncul title
            ? TextField(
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
                style: TextStyle(
                  color: textPrimary,
                  fontWeight: FontWeight.bold,
                ),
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
            icon: Icon(
              _isSearching ? Icons.close : Icons.search,
              color: textPrimary,
            ),
            onPressed: _toggleSearch,
            // mengubah serach manjadi kondisi true/false, kalau true muncul textfield, kalau false muncul title
          ),
          Divider(color: const Color.fromARGB(255, 255, 255, 255), height: 20),
        ],
        centerTitle: false,
      ),
      body: Column(
        children: [
          //widget ini akan muncul jika !_isSearching = true, ketika itu terjadi maka widget akan ki keluarkan dari list
          if (!_isSearching) ...[
            const StoryList(),
            const Divider(height: 1, color: Colors.grey),
          ],
          Expanded(
            child: Consumer<PostProvider>(
              // membuat builder dengan value connectBuilder yang akan menampung fungsi-fungsi dari PostProvider, sehingga kita bisa memanggil fungsi-fungsi tersebut di dalam builder ini
              builder: (_, connectBuilder, _) {
                // mengambil dan mengubah  nama fungsi menjadi posts yang menghimpun fungsi posts untuk di build menjadi post card di bawah ini
                final posts = connectBuilder.posts;

                // teks jika tidak ada data yang di buat atau di temukan
                if (posts.isEmpty) {
                  return RefreshIndicator(
                    // tetap bisa refresh walau list kosong, karena physics AlwaysScrollable
                    onRefresh: () => connectBuilder.refresh(),
                    color: primary,
                    backgroundColor: Colors.black,
                    child: Stack(
                      children: [
                        ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: const [
                            SizedBox(height: 200),
                            Center(
                              child: Text(
                                'Belum ada postingan.',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }

                return Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 800),
                    child: RefreshIndicator(
                      onRefresh: () => connectBuilder.refresh(),
                      color: primary,
                      backgroundColor: Colors.black,
                      child: ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        // menghitung panjang / jumlah data yang ada di hive melalui variable posts di provider
                        itemCount: posts.length,
                        // membuat builder item dengan context dan value yaitu index
                        itemBuilder: (context, index) {
                          // mendeklarasikan fungsi posts yang di hitung berdasarkan index(lebihtepat nya mengubah data yang tersedia di hive menjadi bentuk list) menjadi fungsi postIndex
                          final postIndex = posts[index];
                          return PostCard(
                            // memasukan fungsi postIndex ke dalam variable post yang mana itu berisi model dari class Post
                            post: postIndex,
                            onLike: () => connectBuilder.toggleLike(postIndex),
                            onFavorite: () =>
                                connectBuilder.toggleFavorite(postIndex),
                            onDelete: () =>
                                connectBuilder.deletePost(postIndex.id),
                            onEdit: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EditPostScreen(post: postIndex),
                              ),
                            ),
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
