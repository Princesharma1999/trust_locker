import '../entities/user_entity.dart';

abstract class AuthRepository {

  Future<UserEntity> login(String email, String password);

  Future<UserEntity> signup({
    required String fullName,
    required String phone,
    required String email,
    required String password,
  });

  Future<String> sendPhoneCode(String phoneNumber);

  Future<UserEntity> verifyPhoneCode({
    required String verificationId,
    required String smsCode,
  });

}
