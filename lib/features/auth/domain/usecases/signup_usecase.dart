import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class SignupUseCase {

  final AuthRepository repository;

  SignupUseCase(this.repository);

  Future<UserEntity> call({
    required String fullName,
    required String phone,
    required String email,
    required String password,
  }) {
    return repository.signup(
      fullName: fullName,
      phone: phone,
      email: email,
      password: password,
    );
  }

}
