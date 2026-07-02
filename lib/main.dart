import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'features/home/models/post_model.dart';
import 'features/home/models/post_adapter.dart';
import 'features/home/providers/post_provider.dart';
import 'core/view/main_navigation.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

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

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PostProvider()..loadPosts()),
        // nanti kalau ada provider fitur lain (auth, profile), tambahin di sini
      ],
      child: MaterialApp(
        title: 'Instagram Clone',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true),
        home: const MainNavigation(),
      ),
    );
  }
}
