import 'package:equatable/equatable.dart';
import '../../domain/entities/classroom_entity.dart';
import '../../../notebook/domain/entities/notebook_entity.dart';

abstract class ClassroomEvent extends Equatable {
  const ClassroomEvent();
  @override
  List<Object?> get props => [];
}

/// Teacher loads their classrooms
class LoadTeacherClassrooms extends ClassroomEvent {
  final String teacherId;
  const LoadTeacherClassrooms(this.teacherId);
  @override
  List<Object?> get props => [teacherId];
}

/// Student loads their classrooms
class LoadStudentClassrooms extends ClassroomEvent {
  final String studentId;
  const LoadStudentClassrooms(this.studentId);
  @override
  List<Object?> get props => [studentId];
}

/// Teacher creates a classroom
class CreateClassroom extends ClassroomEvent {
  final String name;
  final NotebookSubject subject;
  final String teacherId;
  final String teacherName;
  const CreateClassroom({
    required this.name,
    required this.subject,
    required this.teacherId,
    required this.teacherName,
  });
  @override
  List<Object?> get props => [name, subject, teacherId];
}

/// Student joins a classroom by code
class JoinClassroom extends ClassroomEvent {
  final String joinCode;
  final String studentId;
  const JoinClassroom({required this.joinCode, required this.studentId});
  @override
  List<Object?> get props => [joinCode, studentId];
}

/// Select a classroom
class SelectClassroom extends ClassroomEvent {
  final ClassroomEntity classroom;
  const SelectClassroom(this.classroom);
  @override
  List<Object?> get props => [classroom];
}

/// Load assignments for a classroom
class LoadAssignments extends ClassroomEvent {
  final String classroomId;
  const LoadAssignments(this.classroomId);
  @override
  List<Object?> get props => [classroomId];
}

/// Teacher creates assignment
class CreateAssignment extends ClassroomEvent {
  final String classroomId;
  final String title;
  final String description;
  final DateTime dueDate;
  final String? templateId;
  const CreateAssignment({
    required this.classroomId,
    required this.title,
    required this.description,
    required this.dueDate,
    this.templateId,
  });
  @override
  List<Object?> get props => [classroomId, title, dueDate];
}

/// Student submits notebook to assignment
class SubmitToAssignment extends ClassroomEvent {
  final String assignmentId;
  final String classroomId;
  final String studentId;
  final String studentName;
  final String? notebookId;
  final String? filePath;
  final String? fileName;
  const SubmitToAssignment({
    required this.assignmentId,
    required this.classroomId,
    required this.studentId,
    required this.studentName,
    this.notebookId,
    this.filePath,
    this.fileName,
  });
  @override
  List<Object?> get props => [assignmentId, studentId, notebookId, filePath];
}

/// Load submissions for an assignment (teacher)
class LoadSubmissions extends ClassroomEvent {
  final String assignmentId;
  const LoadSubmissions(this.assignmentId);
  @override
  List<Object?> get props => [assignmentId];
}

/// Teacher grades a submission
class GradeSubmission extends ClassroomEvent {
  final String submissionId;
  final double grade;
  final String feedback;
  const GradeSubmission({
    required this.submissionId,
    required this.grade,
    required this.feedback,
  });
  @override
  List<Object?> get props => [submissionId, grade, feedback];
}
