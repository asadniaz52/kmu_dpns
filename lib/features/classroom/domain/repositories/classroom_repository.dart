import 'dart:io';
import '../entities/classroom_entity.dart';
import '../entities/assignment_entity.dart';

abstract class ClassroomRepository {
  /// Teacher creates a new classroom
  Future<ClassroomEntity> createClassroom(ClassroomEntity classroom);

  /// Student joins a classroom by join code
  Future<ClassroomEntity> joinClassroom(String joinCode, String studentId);

  /// Get all classrooms for a teacher
  Future<List<ClassroomEntity>> getTeacherClassrooms(String teacherId);

  /// Get all classrooms for a student
  Future<List<ClassroomEntity>> getStudentClassrooms(String studentId);

  /// Teacher creates an assignment in a classroom
  Future<AssignmentEntity> createAssignment(AssignmentEntity assignment);

  /// Get all assignments for a classroom
  Future<List<AssignmentEntity>> getAssignments(String classroomId);

  /// Student submits a notebook to an assignment
  Future<SubmissionEntity> submitAssignment(SubmissionEntity submission);

  /// Get all submissions for an assignment
  Future<List<SubmissionEntity>> getSubmissions(String assignmentId);

  /// Get student's submissions for a classroom
  Future<List<SubmissionEntity>> getStudentSubmissions(String classroomId, String studentId);

  /// Teacher grades a submission
  Future<void> gradeSubmission(String submissionId, double grade, String feedback);

  /// Upload a file for a submission
  Future<String> uploadSubmissionFile(String submissionId, File file);
}
