import 'package:equatable/equatable.dart';
import '../../domain/entities/classroom_entity.dart';
import '../../domain/entities/assignment_entity.dart';

abstract class ClassroomState extends Equatable {
  const ClassroomState();
  @override
  List<Object?> get props => [];
}

class ClassroomInitial extends ClassroomState {
  const ClassroomInitial();
}

class ClassroomLoading extends ClassroomState {
  const ClassroomLoading();
}

class ClassroomLoaded extends ClassroomState {
  final List<ClassroomEntity> classrooms;
  final ClassroomEntity? selectedClassroom;
  final List<AssignmentEntity> assignments;
  final List<SubmissionEntity> submissions;
  final String? errorMessage;
  final String? successMessage;

  const ClassroomLoaded({
    required this.classrooms,
    this.selectedClassroom,
    this.assignments = const [],
    this.submissions = const [],
    this.errorMessage,
    this.successMessage,
  });

  ClassroomLoaded copyWith({
    List<ClassroomEntity>? classrooms,
    ClassroomEntity? selectedClassroom,
    List<AssignmentEntity>? assignments,
    List<SubmissionEntity>? submissions,
    String? errorMessage,
    String? successMessage,
    bool clearMessages = false,
  }) {
    return ClassroomLoaded(
      classrooms: classrooms ?? this.classrooms,
      selectedClassroom: selectedClassroom ?? this.selectedClassroom,
      assignments: assignments ?? this.assignments,
      submissions: submissions ?? this.submissions,
      errorMessage: clearMessages ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearMessages ? null : (successMessage ?? this.successMessage),
    );
  }

  @override
  List<Object?> get props =>
      [classrooms, selectedClassroom, assignments, submissions, errorMessage, successMessage];
}

class ClassroomError extends ClassroomState {
  final String message;
  const ClassroomError(this.message);
  @override
  List<Object?> get props => [message];
}
