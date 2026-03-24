import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/signup_usecase.dart';
import '../../../../core/storage/app_preferences.dart';
import '../../../../core/crypto/vault_key_holder.dart';
import '../../../../core/utils/auth_error_mapper.dart';

class AuthProvider extends ChangeNotifier {
  final LoginUseCase loginUseCase;
  final SignupUseCase signupUseCase;
  final AppPreferences appPreferences;

  AuthProvider({
    required this.loginUseCase,
    required this.signupUseCase,
    required this.appPreferences,
  });

  bool isLoading = false;
  UserEntity? currentUser;
  String? errorMessage;

  Future<void> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      errorMessage = null;
      isLoading = true;
      notifyListeners();

      currentUser = await loginUseCase(email, password);
      if (currentUser != null) {
        await appPreferences.saveUserData(
          id: currentUser!.id,
          email: currentUser!.email,
          fullName: currentUser!.fullName,
          phone: currentUser!.phone,
        );
      }
    } catch (e) {
      errorMessage = AuthErrorMapper.messageFrom(e);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signupWithEmail({
    required String fullName,
    required String phone,
    required String email,
    required String password,
  }) async {
    try {
      errorMessage = null;
      isLoading = true;
      notifyListeners();

      currentUser = await signupUseCase(
        fullName: fullName,
        phone: phone,
        email: email,
        password: password,
      );
      if (currentUser != null) {
        await appPreferences.saveUserData(
          id: currentUser!.id,
          email: currentUser!.email,
          fullName: currentUser!.fullName,
          phone: currentUser!.phone,
        );
      }
    } catch (e) {
      errorMessage = AuthErrorMapper.messageFrom(e);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    try {
      errorMessage = null;
      isLoading = true;
      notifyListeners();

      await FirebaseAuth.instance.signOut();
      await appPreferences.clearUserData();
      VaultKeyHolder.clearKey();
      currentUser = null;
    } catch (e) {
      errorMessage = 'Logout failed. Please try again.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
