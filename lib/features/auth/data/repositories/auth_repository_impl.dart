import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {

  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl(this.remoteDataSource);

  @override
  Future<UserEntity> login(String email, String password) {
    return remoteDataSource.login(email, password);
  }

  @override
  Future<UserEntity> signup({
    required String fullName,
    required String phone,
    required String email,
    required String password,
  }) async {
    final user = await remoteDataSource.signup(email, password);
    await remoteDataSource.saveUserProfile(
      uid: user.id,
      fullName: fullName,
      email: user.email,
      phone: phone,
    );
    return UserModel(
      id: user.id,
      email: user.email,
      fullName: fullName,
      phone: phone,
    );
  }

  @override
  Future<String> sendPhoneCode(String phoneNumber) {
    return remoteDataSource.sendPhoneCode(phoneNumber);
  }

  @override
  Future<UserEntity> verifyPhoneCode({
    required String verificationId,
    required String smsCode,
  }) {
    return remoteDataSource.verifyPhoneCode(
      verificationId: verificationId,
      smsCode: smsCode,
    );
  }

}
