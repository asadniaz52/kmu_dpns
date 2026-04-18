import 'package:equatable/equatable.dart';

class AssignmentEntity extends Equatable {
  final String id;
  final String classroomId;
  final String title;
  final String description;
  final String? templateId;
  final DateTime dueDate;
  final DateTime createdAt;

  const AssignmentEntity({
    required this.id,
    required this.classroomId,
    required this.title,
    required this.description,
    this.templateId,
    required this.dueDate,
    required this.createdAt,
  });

  bool get isOverdue => DateTime.now().isAfter(dueDate);

  String get dueDateLabel {
    final diff = dueDate.difference(DateTime.now());
    if (diff.isNegative) return 'Overdue';
    if (diff.inDays == 0) return 'Due today';
    if (diff.inDays == 1) return 'Due tomorrow';
    return 'Due in ${diff.inDays} days';
  }

  AssignmentEntity copyWith({
    String? id,
    String? classroomId,
    String? title,
    String? description,
    String? templateId,
    DateTime? dueDate,
    DateTime? createdAt,
  }) {
    return AssignmentEntity(
      id: id ?? this.id,
      classroomId: classroomId ?? this.classroomId,
      title: title ?? this.title,
      description: description ?? this.description,
      templateId: templateId ?? this.templateId,
      dueDate: dueDate ?? this.dueDate,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'classroomId': classroomId,
        'title': title,
        'description': description,
        if (templateId != null) 'templateId': templateId,
        'dueDate': dueDate.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory AssignmentEntity.fromJson(Map<String, dynamic> json) {
    return AssignmentEntity(
      id: json['id'] as String,
      classroomId: json['classroomId'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      templateId: json['templateId'] as String?,
      dueDate: DateTime.parse(json['dueDate'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  @override
  List<Object?> get props => [id, classroomId, title, dueDate];
}

/// Represents a student's submission to an assignment
class SubmissionEntity extends Equatable {
  final String id;
  final String assignmentId;
  final String classroomId;
  final String studentId;
  final String studentName;
  final String notebookId;
  final String? fileUrl;
  final String? fileName;
  final DateTime submittedAt;
  final double? grade;
  final String? feedback;

  const SubmissionEntity({
    required this.id,
    required this.assignmentId,
    required this.classroomId,
    required this.studentId,
    required this.studentName,
    required this.notebookId,
    this.fileUrl,
    this.fileName,
    required this.submittedAt,
    this.grade,
    this.feedback,
  });

  bool get isGraded => grade != null;

  Map<String, dynamic> toJson() => {
        'id': id,
        'assignmentId': assignmentId,
        'classroomId': classroomId,
        'studentId': studentId,
        'studentName': studentName,
        'notebookId': notebookId,
        if (fileUrl != null) 'fileUrl': fileUrl,
        if (fileName != null) 'fileName': fileName,
        'submittedAt': submittedAt.toIso8601String(),
        if (grade != null) 'grade': grade,
        if (feedback != null) 'feedback': feedback,
      };

  factory SubmissionEntity.fromJson(Map<String, dynamic> json) {
    return SubmissionEntity(
      id: json['id'] as String,
      assignmentId: json['assignmentId'] as String,
      classroomId: json['classroomId'] as String,
      studentId: json['studentId'] as String,
      studentName: json['studentName'] as String,
      notebookId: json['notebookId'] as String,
      fileUrl: json['fileUrl'] as String?,
      fileName: json['fileName'] as String?,
      submittedAt: DateTime.parse(json['submittedAt'] as String),
      grade: (json['grade'] as num?)?.toDouble(),
      feedback: json['feedback'] as String?,
    );
  }

  @override
  List<Object?> get props => [id, assignmentId, studentId, notebookId, fileUrl, fileName];
}
