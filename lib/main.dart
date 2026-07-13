import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/services.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'package:myinsta/core/theme/color.dart';
import 'features/home/models/post_model.dart';
import 'features/home/providers/post_provider.dart';
import 'core/view/main_navigation.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Kunci orientasi HANYA portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Setup Hive CE
  await Hive.initFlutter();
  Hive.registerAdapter(PostAdapter());
  Hive.registerAdapter(PostTypeAdapter()); 
  await Hive.openBox<Post>('posts');

  // Debug: cetak isi box HANYA saat mode debug, tidak ikut ke production
  if (kDebugMode) {
    final box = Hive.box<Post>('posts');
    for (var post in box.values) {
      debugPrint(
        'ID: ${post.id} | Title: ${post.title} | Type: ${post.type} | Liked: ${post.isLiked}',
      );
    }
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PostProvider()..loadPosts()),
      ],
      child: MaterialApp(
        title: 'NadaGram',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true),
        home: const MainNavigation(),

        // Bungkus SELURUH halaman: batasi lebar maksimal 800px + border kiri-kanan
        builder: (context, child) {
          return Container(
            color: mainColor, // biar nggak ada flash putih pas pindah halaman
            child: Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 800),
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(color: textPrimary, width: 1),
                    right: BorderSide(color: textPrimary, width: 1),
                  ),
                ),
                child: child, // "child" ini isinya SELURUH halaman (Scaffold + isinya)
              ),
            ),
          );
        },
      ),
    );
  }
}