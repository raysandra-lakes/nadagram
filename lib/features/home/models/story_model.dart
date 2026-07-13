import 'package:hive_ce/hive.dart';

class Story extends HiveObject {
  String id;
  String name;
  String imageUrl;
  DateTime createdAt;

  Story({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.createdAt,
  });
}