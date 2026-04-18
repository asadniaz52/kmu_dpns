import 'package:equatable/equatable.dart';
import '../../../notebook/domain/entities/notebook_entity.dart';

class ClassroomEntity extends Equatable {
  final String id;
  final String name;
  final NotebookSubject subject;
  final String teacherId;
  final String teacherName;
  final String joinCode;
  final List<String> studentIds;
  final DateTime createdAt;

  const ClassroomEntity({
    required this.id,
    required this.name,
    required this.subject,
    required this.teacherId,
    required this.teacherName,
    required this.joinCode,
    this.studentIds = const [],
    required this.createdAt,
  });

  String get subjectName {
    switch (subject) {
      case NotebookSubject.anatomy: return 'Anatomy';
      case NotebookSubject.physiology: return 'Physiology';
      case NotebookSubject.microbiology: return 'Microbiology';
    }
  }

  int get studentCount => studentIds.length;

  ClassroomEntity copyWith({
    String? id,
    String? name,
    NotebookSubject? subject,
    String? teacherId,
    String? teacherName,
    String? joinCode,
    List<String>? studentIds,
    DateTime? createdAt,
  }) {
    return ClassroomEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      subject: subject ?? this.subject,
      teacherId: teacherId ?? this.teacherId,
      teacherName: teacherName ?? this.teacherName,
      joinCode: joinCode ?? this.joinCode,
      studentIds: studentIds ?? this.studentIds,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'subject': subject.name,
        'teacherId': teacherId,
        'teacherName': teacherName,
        'joinCode': joinCode,
        'studentIds': studentIds,
        'createdAt': createdAt.toIso8601String(),
      };

  factory ClassroomEntity.fromJson(Map<String, dynamic> json) {
    return ClassroomEntity(
      id: json['id'] as String,
      name: json['name'] as String,
      subject: NotebookSubject.values.firstWhere((e) => e.name == json['subject']),
      teacherId: json['teacherId'] as String,
      teacherName: json['teacherName'] as String,
      joinCode: json['joinCode'] as String,
      studentIds: (json['studentIds'] as List?)?.map((e) => e as String).toList() ?? [],
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  @override
  List<Object?> get props => [id, name, subject, teacherId, joinCode, studentIds];
}
