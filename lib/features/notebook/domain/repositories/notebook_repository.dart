import '../../domain/entities/notebook_entity.dart';
import '../../../canvas/domain/entities/drawing_entity.dart';

abstract class NotebookRepository {
  Future<List<NotebookEntity>> getNotebooks(String studentId);
  Future<List<NotebookEntity>> getPendingSubmissions();
  Future<void> saveNotebook(NotebookEntity notebook);
  Future<void> saveDrawing(DrawingEntity drawing);
  Future<DrawingEntity?> getDrawing(String notebookId, String pageId);
  Future<void> gradeNotebook(String notebookId, double grade, String feedback);
}
