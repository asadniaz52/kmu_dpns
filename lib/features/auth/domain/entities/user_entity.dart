import 'package:equatable/equatable.dart';

enum UserRole { student, teacher }

class UserEntity extends Equatable {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String? department;
  final int? year;
  final String? rollNumber;
  final String? profileImageUrl;
  final DateTime createdAt;

  const UserEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.department,
    this.year,
    this.rollNumber,
    this.profileImageUrl,
    required this.createdAt,
  });

  bool get isStudent => role == UserRole.student;
  bool get isTeacher => role == UserRole.teacher;

  UserEntity copyWith({
    String? id,
    String? name,
    String? email,
    UserRole? role,
    String? department,
    int? year,
    String? rollNumber,
    String? profileImageUrl,
    DateTime? createdAt,
  }) {
    return UserEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      department: department ?? this.department,
      year: year ?? this.year,
      rollNumber: rollNumber ?? this.rollNumber,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, name, email, role, department, year, rollNumber];
}
