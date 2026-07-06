import 'package:flutter/material.dart';

import '../../features/home/views/home_screen.dart';
import '../../features/home/views/search_screen.dart';
import '../../features/home/views/add_post_screen.dart';
import '../../features/home/views/video_screen.dart';
import '../../features/home/views/profile_screen.dart';
import '../theme/color.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  // Cuma 4 halaman beneran yang jadi tab (Add Post bukan tab konten)
  final List<Widget> _pages = const [
    HomeScreen(),
    SearchScreen(),
    VideoScreen(),
    ProfileScreen(),
  ];

  void _onTap(int index) {
    // index 2 di posisi tombol Bottom Nav = tombol Add Post (posisi tengah)
    if (index == 2) {
      Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => const AddPostScreen(),
          transitionDuration: Duration.zero,       // durasi transisi masuk = 0
          reverseTransitionDuration: Duration.zero, // dur
      )
      );
      return; // JANGAN ubah _currentIndex, biar tab aktif tetap yang lama
    }

    // Konversi index tombol -> index _pages (karena Add Post "menyelip" di tengah)
    final pageIndex = index < 2 ? index : index - 1;
    setState(() => _currentIndex = pageIndex);
  }

  // Konversi kebalikannya: index _pages -> index tombol yang perlu di-highlight
  int get _selectedNavIndex =>
      _currentIndex < 2 ? _currentIndex : _currentIndex + 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: mainColor,
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: mainColor,
        currentIndex: _selectedNavIndex,
        onTap: _onTap,
        type: BottomNavigationBarType.fixed, // wajib utk 5 item, biar semua ada label
        selectedItemColor: const Color.fromARGB(255, 255, 255, 255),
        unselectedItemColor: const Color.fromARGB(255, 0, 0, 0),
        showUnselectedLabels: false,
        showSelectedLabels: true,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined,color: Colors.white), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.search,color: Colors.white), label: ''),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_box_outlined, size: 30,color: Colors.white),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.play_circle_outline,color: Colors.white),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline,color: Colors.white),
            label: '',
          ),
        ],
      ),
    );
  }
}
