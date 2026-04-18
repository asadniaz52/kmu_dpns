import 'dart:convert';
import '../../../../core/storage/hive_storage.dart';
import '../../domain/entities/notebook_entity.dart';
import '../../../canvas/domain/entities/drawing_entity.dart';

abstract class NotebookLocalDataSource {
  Future<void> cacheNotebooks(List<NotebookEntity> notebooks);
  Future<List<NotebookEntity>> getCachedNotebooks();
  Future<void> cacheDrawing(DrawingEntity drawing);
  Future<DrawingEntity?> getCachedDrawing(String notebookId, String pageId);
}

class NotebookLocalDataSourceImpl implements NotebookLocalDataSource {
  @override
  Future<void> cacheNotebooks(List<NotebookEntity> notebooks) async {
    final box = HiveStorage.notebooks;
    await box.clear();
    final Map<String, String> data = {
      for (var n in notebooks) n.id: jsonEncode(n.toJson())
    };
    await box.putAll(data);
  }

  @override
  Future<List<NotebookEntity>> getCachedNotebooks() async {
    final box = HiveStorage.notebooks;
    if (box.isEmpty) return [];
    return box.values
        .map((jsonStr) => NotebookEntity.fromJson(jsonDecode(jsonStr)))
        .toList();
  }

  @override
  Future<void> cacheDrawing(DrawingEntity drawing) async {
    final box = HiveStorage.drawings;
    final key = '${drawing.notebookId}_${drawing.pageId}';
    await box.put(key, jsonEncode(drawing.toJson()));
  }

  @override
  Future<DrawingEntity?> getCachedDrawing(String notebookId, String pageId) async {
    final box = HiveStorage.drawings;
    final key = '${notebookId}_${pageId}';
    final jsonStr = box.get(key);
    if (jsonStr == null) return null;
    return DrawingEntity.fromJson(jsonDecode(jsonStr));
  }
}
