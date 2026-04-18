import 'dart:io';
import '../../domain/entities/classroom_entity.dart';
import '../../domain/entities/assignment_entity.dart';
import '../../domain/repositories/classroom_repository.dart';
import '../datasources/classroom_remote_datasource.dart';

class ClassroomRepositoryImpl implements ClassroomRepository {
  final ClassroomRemoteDataSource remoteDataSource;

  ClassroomRepositoryImpl({required this.remoteDataSource});

  @override
  Future<ClassroomEntity> createClassroom(ClassroomEntity classroom) =>
      remoteDataSource.createClassroom(classroom);

  @override
  Future<ClassroomEntity> joinClassroom(String joinCode, String studentId) =>
      remoteDataSource.joinClassroom(joinCode, studentId);

  @override
  Future<List<ClassroomEntity>> getTeacherClassrooms(String teacherId) =>
      remoteDataSource.getTeacherClassrooms(teacherId);

  @override
  Future<List<ClassroomEntity>> getStudentClassrooms(String studentId) =>
      remoteDataSource.getStudentClassrooms(studentId);

  @override
  Future<AssignmentEntity> createAssignment(AssignmentEntity assignment) =>
      remoteDataSource.createAssignment(assignment);

  @override
  Future<List<AssignmentEntity>> getAssignments(String classroomId) =>
      remoteDataSource.getAssignments(classroomId);

  @override
  Future<SubmissionEntity> submitAssignment(SubmissionEntity submission) =>
      remoteDataSource.submitAssignment(submission);

  @override
  Future<List<SubmissionEntity>> getSubmissions(String assignmentId) =>
      remoteDataSource.getSubmissions(assignmentId);

  @override
  Future<List<SubmissionEntity>> getStudentSubmissions(String classroomId, String studentId) =>
      remoteDataSource.getStudentSubmissions(classroomId, studentId);

  @override
  Future<void> gradeSubmission(String submissionId, double grade, String feedback) =>
      remoteDataSource.gradeSubmission(submissionId, grade, feedback);

  @override
  Future<String> uploadSubmissionFile(String submissionId, File file) =>
      remoteDataSource.uploadSubmissionFile(submissionId, file);
}
