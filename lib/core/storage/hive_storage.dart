import 'package:hive_flutter/hive_flutter.dart';

class HiveStorage {
  static const String notebooksBox = 'notebooks_box';
  static const String drawingsBox = 'drawings_box';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox<String>(notebooksBox);
    await Hive.openBox<String>(drawingsBox);
  }

  static Box<String> get notebooks => Hive.box<String>(notebooksBox);
  static Box<String> get drawings => Hive.box<String>(drawingsBox);
}
