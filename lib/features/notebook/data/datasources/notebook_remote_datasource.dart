import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/notebook_entity.dart';
import '../../../canvas/domain/entities/drawing_entity.dart';

abstract class NotebookRemoteDataSource {
  Future<List<NotebookEntity>> getNotebooks(String studentId);
  Future<List<NotebookEntity>> getPendingSubmissions();
  Future<void> saveNotebook(NotebookEntity notebook);
  Future<void> saveDrawing(DrawingEntity drawing);
  Future<DrawingEntity?> getDrawing(String notebookId, String pageId);
  Future<void> updateNotebookGrade(String notebookId, double grade, String feedback);
}

class NotebookRemoteDataSourceImpl implements NotebookRemoteDataSource {
  final FirebaseFirestore firestore;

  NotebookRemoteDataSourceImpl({required this.firestore});

  @override
  Future<List<NotebookEntity>> getNotebooks(String studentId) async {
    final snap = await firestore
        .collection('notebooks')
        .where('ownerId', isEqualTo: studentId)
        .get();
    return snap.docs.map((doc) => NotebookEntity.fromJson(doc.data())).toList();
  }

  @override
  Future<List<NotebookEntity>> getPendingSubmissions() async {
    final snap = await firestore
        .collection('notebooks')
        .where('status', isEqualTo: NotebookStatus.submitted.name)
        .get();
    return snap.docs.map((doc) => NotebookEntity.fromJson(doc.data())).toList();
  }

  @override
  Future<void> saveNotebook(NotebookEntity notebook) async {
    await firestore
        .collection('notebooks')
        .doc(notebook.id)
        .set(notebook.toJson(), SetOptions(merge: true));
  }

  @override
  Future<void> saveDrawing(DrawingEntity drawing) async {
    await firestore
        .collection('notebooks')
        .doc(drawing.notebookId)
        .collection('drawings')
        .doc(drawing.pageId)
        .set(drawing.toJson(), SetOptions(merge: true));
  }

  @override
  Future<DrawingEntity?> getDrawing(String notebookId, String pageId) async {
    final doc = await firestore
        .collection('notebooks')
        .doc(notebookId)
        .collection('drawings')
        .doc(pageId)
        .get();
    if (!doc.exists || doc.data() == null) return null;
    return DrawingEntity.fromJson(doc.data()!);
  }

  @override
  Future<void> updateNotebookGrade(String notebookId, double grade, String feedback) async {
    await firestore.collection('notebooks').doc(notebookId).update({
      'status': NotebookStatus.graded.name,
      'grade': grade,
      'feedback': feedback,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }
}
