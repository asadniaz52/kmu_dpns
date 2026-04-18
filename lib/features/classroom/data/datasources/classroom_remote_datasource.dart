import 'dart:io';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../domain/entities/classroom_entity.dart';
import '../../domain/entities/assignment_entity.dart';

abstract class ClassroomRemoteDataSource {
  Future<ClassroomEntity> createClassroom(ClassroomEntity classroom);
  Future<ClassroomEntity> joinClassroom(String joinCode, String studentId);
  Future<List<ClassroomEntity>> getTeacherClassrooms(String teacherId);
  Future<List<ClassroomEntity>> getStudentClassrooms(String studentId);
  Future<AssignmentEntity> createAssignment(AssignmentEntity assignment);
  Future<List<AssignmentEntity>> getAssignments(String classroomId);
  Future<SubmissionEntity> submitAssignment(SubmissionEntity submission);
  Future<List<SubmissionEntity>> getSubmissions(String assignmentId);
  Future<List<SubmissionEntity>> getStudentSubmissions(String classroomId, String studentId);
  Future<void> gradeSubmission(String submissionId, double grade, String feedback);
  Future<String> uploadSubmissionFile(String submissionId, File file);
}

class ClassroomRemoteDataSourceImpl implements ClassroomRemoteDataSource {
  final FirebaseFirestore firestore;
  final FirebaseStorage storage;

  ClassroomRemoteDataSourceImpl({required this.firestore, required this.storage});

  CollectionReference get _classrooms => firestore.collection('classrooms');
  CollectionReference get _assignments => firestore.collection('assignments');
  CollectionReference get _submissions => firestore.collection('classroom_submissions');

  /// Generate 6-char uppercase alphanumeric join code
  String _generateJoinCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final rng = Random.secure();
    return List.generate(6, (_) => chars[rng.nextInt(chars.length)]).join();
  }

  @override
  Future<ClassroomEntity> createClassroom(ClassroomEntity classroom) async {
    final code = _generateJoinCode();
    final withCode = classroom.copyWith(joinCode: code);
    await _classrooms.doc(withCode.id).set(withCode.toJson());
    return withCode;
  }

  @override
  Future<ClassroomEntity> joinClassroom(String joinCode, String studentId) async {
    final query = await _classrooms.where('joinCode', isEqualTo: joinCode).limit(1).get();
    if (query.docs.isEmpty) {
      throw Exception('Invalid join code. No classroom found.');
    }
    final doc = query.docs.first;
    final classroom = ClassroomEntity.fromJson(doc.data() as Map<String, dynamic>);
    if (classroom.studentIds.contains(studentId)) {
      return classroom; // already joined
    }
    final updatedIds = [...classroom.studentIds, studentId];
    await _classrooms.doc(classroom.id).update({'studentIds': updatedIds});
    return classroom.copyWith(studentIds: updatedIds);
  }

  @override
  Future<List<ClassroomEntity>> getTeacherClassrooms(String teacherId) async {
    final query = await _classrooms.where('teacherId', isEqualTo: teacherId).get();
    return query.docs
        .map((d) => ClassroomEntity.fromJson(d.data() as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<ClassroomEntity>> getStudentClassrooms(String studentId) async {
    final query = await _classrooms.where('studentIds', arrayContains: studentId).get();
    return query.docs
        .map((d) => ClassroomEntity.fromJson(d.data() as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<AssignmentEntity> createAssignment(AssignmentEntity assignment) async {
    await _assignments.doc(assignment.id).set(assignment.toJson());
    return assignment;
  }

  @override
  Future<List<AssignmentEntity>> getAssignments(String classroomId) async {
    final query = await _assignments
        .where('classroomId', isEqualTo: classroomId)
        .orderBy('createdAt', descending: true)
        .get();
    return query.docs
        .map((d) => AssignmentEntity.fromJson(d.data() as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<SubmissionEntity> submitAssignment(SubmissionEntity submission) async {
    await _submissions.doc(submission.id).set(submission.toJson());
    return submission;
  }

  @override
  Future<List<SubmissionEntity>> getSubmissions(String assignmentId) async {
    final query = await _submissions
        .where('assignmentId', isEqualTo: assignmentId)
        .orderBy('submittedAt', descending: true)
        .get();
    return query.docs
        .map((d) => SubmissionEntity.fromJson(d.data() as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<SubmissionEntity>> getStudentSubmissions(String classroomId, String studentId) async {
    final query = await _submissions
        .where('classroomId', isEqualTo: classroomId)
        .where('studentId', isEqualTo: studentId)
        .get();
    return query.docs
        .map((d) => SubmissionEntity.fromJson(d.data() as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> gradeSubmission(String submissionId, double grade, String feedback) async {
    await _submissions.doc(submissionId).update({
      'grade': grade,
      'feedback': feedback,
    });
  }

  @override
  Future<String> uploadSubmissionFile(String submissionId, File file) async {
    try {
      final fileName = file.path.split('/').last;
      final ref = storage.ref().child('submissions/$submissionId/$fileName');
      final uploadTask = await ref.putFile(file);
      return await uploadTask.ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to upload file: $e');
    }
  }
}
