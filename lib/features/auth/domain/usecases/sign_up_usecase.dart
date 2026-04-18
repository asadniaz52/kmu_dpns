import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class SignUpParams {
  final String name;
  final String email;
  final String password;
  final UserRole role;
  final String? department;
  final int? year;
  final String? rollNumber;

  const SignUpParams({
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    this.department,
    this.year,
    this.rollNumber,
  });
}

class SignUpUseCase implements UseCase<UserEntity, SignUpParams> {
  final AuthRepository repository;
  const SignUpUseCase(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(SignUpParams params) async {
    return await repository.signUp(
      name: params.name,
      email: params.email,
      password: params.password,
      role: params.role,
      department: params.department,
      year: params.year,
      rollNumber: params.rollNumber,
    );
  }
}
