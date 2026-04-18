import '../../../../core/network/network_info.dart';
import '../../domain/entities/notebook_entity.dart';
import '../../domain/repositories/notebook_repository.dart';
import '../datasources/notebook_local_datasource.dart';
import '../datasources/notebook_remote_datasource.dart';
import '../../../canvas/domain/entities/drawing_entity.dart';

class NotebookRepositoryImpl implements NotebookRepository {
  final NotebookRemoteDataSource remoteDataSource;
  final NotebookLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  NotebookRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<List<NotebookEntity>> getNotebooks(String studentId) async {
    if (await networkInfo.isConnected) {
      try {
        final remoteNotebooks = await remoteDataSource.getNotebooks(studentId);
        await localDataSource.cacheNotebooks(remoteNotebooks);
        return remoteNotebooks;
      } catch (e) {
        return await localDataSource.getCachedNotebooks();
      }
    } else {
      return await localDataSource.getCachedNotebooks();
    }
  }

  @override
  Future<List<NotebookEntity>> getPendingSubmissions() async {
    if (await networkInfo.isConnected) {
      return await remoteDataSource.getPendingSubmissions();
    } else {
      // Offline fallback for teachers (could implement local caching for teachers too)
      return [];
    }
  }

  @override
  Future<void> saveNotebook(NotebookEntity notebook) async {
    // Save locally first for robust offline support
    final list = await localDataSource.getCachedNotebooks();
    final idx = list.indexWhere((n) => n.id == notebook.id);
    if (idx != -1) {
      list[idx] = notebook;
    } else {
      list.add(notebook);
    }
    await localDataSource.cacheNotebooks(list);

    // Sync to remote if online
    if (await networkInfo.isConnected) {
      await remoteDataSource.saveNotebook(notebook);
    }
    // Note: A true background sync manager would handle retries, 
    // but this achieves the MVP offline-first state.
  }

  @override
  Future<void> saveDrawing(DrawingEntity drawing) async {
    await localDataSource.cacheDrawing(drawing);
    if (await networkInfo.isConnected) {
      await remoteDataSource.saveDrawing(drawing);
    }
  }

  @override
  Future<DrawingEntity?> getDrawing(String notebookId, String pageId) async {
    if (await networkInfo.isConnected) {
      try {
        final remoteDrawing = await remoteDataSource.getDrawing(notebookId, pageId);
        if (remoteDrawing != null) {
          await localDataSource.cacheDrawing(remoteDrawing);
        }
        return remoteDrawing;
      } catch (e) {
        return await localDataSource.getCachedDrawing(notebookId, pageId);
      }
    } else {
      return await localDataSource.getCachedDrawing(notebookId, pageId);
    }
  }

  @override
  Future<void> gradeNotebook(String notebookId, double grade, String feedback) async {
    if (await networkInfo.isConnected) {
      await remoteDataSource.updateNotebookGrade(notebookId, grade, feedback);
    } else {
      throw Exception('Connect to internet to grade submissions.');
    }
  }
}
