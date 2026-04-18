import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.name,
    required super.email,
    required super.role,
    super.department,
    super.year,
    super.rollNumber,
    super.profileImageUrl,
    required super.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      id: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] == 'teacher' ? UserRole.teacher : UserRole.student,
      department: map['department'],
      year: map['year'],
      rollNumber: map['rollNumber'],
      profileImageUrl: map['profileImageUrl'],
      createdAt: map['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'role': role == UserRole.teacher ? 'teacher' : 'student',
      'department': department,
      'year': year,
      'rollNumber': rollNumber,
      'profileImageUrl': profileImageUrl,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      id: entity.id,
      name: entity.name,
      email: entity.email,
      role: entity.role,
      department: entity.department,
      year: entity.year,
      rollNumber: entity.rollNumber,
      profileImageUrl: entity.profileImageUrl,
      createdAt: entity.createdAt,
    );
  }
}
