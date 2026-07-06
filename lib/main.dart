import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:myinsta/core/theme/color.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';

import 'features/home/models/post_model.dart';
import 'features/home/models/post_adapter.dart';
import 'features/home/providers/post_provider.dart';
import 'core/view/main_navigation.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await Hive.initFlutter();
  Hive.registerAdapter(PostAdapter());
  await Hive.openBox<Post>('posts');
  final box = Hive.box<Post>('posts');
  for (var post in box.values) {
    print(
      'ID: ${post.id} | Title: ${post.title} | Type: ${post.type} | Liked: ${post.isLiked}',
    );
  }
  runApp(const MyApp());
}

// main.dart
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

        // >>> TAMBAHAN BARU <
        builder: (context, child) {
          return Container(
            color: const Color.fromARGB(255, 0, 0, 0),
            // biar nggak ada flash putih pas pindah halaman
            child: Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 800),
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(color: const Color.fromARGB(255, 255, 255, 255), width: 1),
                    right: BorderSide(color: const Color.fromARGB(255, 255, 255, 255), width: 1),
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
