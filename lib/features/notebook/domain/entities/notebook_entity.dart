import 'package:equatable/equatable.dart';

enum NotebookSubject { anatomy, physiology, microbiology }
enum NotebookStatus { draft, submitted, graded }

class NotebookEntity extends Equatable {
  final String id;
  final String ownerId;
  final String title;
  final NotebookSubject subject;
  final NotebookStatus status;
  final String? description;
  final String? coverImageUrl;
  final List<String> pageIds;
  final DateTime createdAt;
  final DateTime updatedAt;
  final double? grade;
  final String? feedback;
  final String? teacherId;

  const NotebookEntity({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.subject,
    this.status = NotebookStatus.draft,
    this.description,
    this.coverImageUrl,
    this.pageIds = const [],
    required this.createdAt,
    required this.updatedAt,
    this.grade,
    this.feedback,
    this.teacherId,
  });

  bool get isDraft => status == NotebookStatus.draft;
  bool get isSubmitted => status == NotebookStatus.submitted;
  bool get isGraded => status == NotebookStatus.graded;

  String get subjectName {
    switch (subject) {
      case NotebookSubject.anatomy: return 'Anatomy';
      case NotebookSubject.physiology: return 'Physiology';
      case NotebookSubject.microbiology: return 'Microbiology';
    }
  }

  String get statusLabel {
    switch (status) {
      case NotebookStatus.draft: return 'Draft';
      case NotebookStatus.submitted: return 'Submitted';
      case NotebookStatus.graded: return 'Graded';
    }
  }

  NotebookEntity copyWith({
    String? id,
    String? ownerId,
    String? title,
    NotebookSubject? subject,
    NotebookStatus? status,
    String? description,
    String? coverImageUrl,
    List<String>? pageIds,
    DateTime? createdAt,
    DateTime? updatedAt,
    double? grade,
    String? feedback,
    String? teacherId,
  }) {
    return NotebookEntity(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      title: title ?? this.title,
      subject: subject ?? this.subject,
      status: status ?? this.status,
      description: description ?? this.description,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
      pageIds: pageIds ?? this.pageIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      grade: grade ?? this.grade,
      feedback: feedback ?? this.feedback,
      teacherId: teacherId ?? this.teacherId,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'ownerId': ownerId,
        'title': title,
        'subject': subject.name,
        'status': status.name,
        if (description != null) 'description': description,
        if (coverImageUrl != null) 'coverImageUrl': coverImageUrl,
        'pageIds': pageIds,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        if (grade != null) 'grade': grade,
        if (feedback != null) 'feedback': feedback,
        if (teacherId != null) 'teacherId': teacherId,
      };

  factory NotebookEntity.fromJson(Map<String, dynamic> json) {
    return NotebookEntity(
      id: json['id'] as String,
      ownerId: json['ownerId'] as String,
      title: json['title'] as String,
      subject: NotebookSubject.values.firstWhere((e) => e.name == json['subject']),
      status: NotebookStatus.values.firstWhere((e) => e.name == json['status'], orElse: () => NotebookStatus.draft),
      description: json['description'] as String?,
      coverImageUrl: json['coverImageUrl'] as String?,
      pageIds: (json['pageIds'] as List?)?.map((e) => e as String).toList() ?? [],
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      grade: (json['grade'] as num?)?.toDouble(),
      feedback: json['feedback'] as String?,
      teacherId: json['teacherId'] as String?,
    );
  }

  @override
  List<Object?> get props => [id, ownerId, title, subject, status, updatedAt];
}
