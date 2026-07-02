import 'package:hive/hive.dart';
import 'post_model.dart';

class PostAdapter extends TypeAdapter<Post> {
  @override
  final int typeId = 0;

  @override
  Post read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Post(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String,
      imageUrl: fields[3] as String,
      isLiked: fields[4] as bool,
      isFavorite: fields[5] as bool,
      createdAt: fields[6] as DateTime,
      // field lama (yang udah kesave sebelum update ini) belum punya index 7,
      // makanya perlu fallback default kalau null
      type: fields.containsKey(7)
          ? PostType.values[fields[7] as int]
          : PostType.post,
      likeCount: fields.containsKey(8) ? fields[8] as int : 0, // <- WAJIB ada containsKey ini

    );
  }

  @override
  void write(BinaryWriter writer, Post obj) {
    writer
      ..writeByte(9) // <- naik dari 7 jadi 8
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.imageUrl)
      ..writeByte(4)
      ..write(obj.isLiked)
      ..writeByte(5)
      ..write(obj.isFavorite)
      ..writeByte(6)
      ..write(obj.createdAt)
      ..writeByte(7)
      ..write(obj.type.index) // simpan sebagai angka
      ..writeByte(8)
      ..write(obj.likeCount); // simpan sebagai angka
  }
}
