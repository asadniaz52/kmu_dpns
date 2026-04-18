import 'package:equatable/equatable.dart';

enum PageType { text, drawing, mixed }

class NotebookPageEntity extends Equatable {
  final String id;
  final String notebookId;
  final int pageNumber;
  final PageType type;
  final String? sectionTitle;    // e.g. "Aim", "Procedure", "Diagram"
  final String? richTextJson;    // flutter_quill delta JSON
  final String? drawingDataUrl;  // base64 or Firebase Storage URL
  final List<String> imageUrls;
  final DateTime createdAt;
  final DateTime updatedAt;

  const NotebookPageEntity({
    required this.id,
    required this.notebookId,
    required this.pageNumber,
    required this.type,
    this.sectionTitle,
    this.richTextJson,
    this.drawingDataUrl,
    this.imageUrls = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [id, notebookId, pageNumber, type];
}
