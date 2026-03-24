import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import '../../domain/entities/user_entity.dart';

class PhoneAuthProvider extends ChangeNotifier {
  final fb.FirebaseAuth _auth;

  PhoneAuthProvider({fb.FirebaseAuth? auth}) : _auth = auth ?? fb.FirebaseAuth.instance;

  bool isSendingCode = false;
  bool isVerifying = false;
  String? verificationId;
  UserEntity? user;
  String? error;

  Future<void> sendCode(String phoneNumber) async {
    try {
      error = null;
      isSendingCode = true;
      notifyListeners();

      late String vId;

      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (_) {},
        verificationFailed: (e) => throw e,
        codeSent: (id, _) => vId = id,
        codeAutoRetrievalTimeout: (id) => vId = id,
      );

      verificationId = vId;
    } catch (e) {
      error = e.toString();
    } finally {
      isSendingCode = false;
      notifyListeners();
    }
  }

  Future<void> verifyCode(String smsCode) async {
    if (verificationId == null) return;
    try {
      error = null;
      isVerifying = true;
      notifyListeners();

      final credential = fb.PhoneAuthProvider.credential(
        verificationId: verificationId!,
        smsCode: smsCode,
      );
      final result = await _auth.signInWithCredential(credential);
      final u = result.user;
      if (u != null) {
        user = UserEntity(id: u.uid, email: u.phoneNumber ?? '');
      }
    } catch (e) {
      error = e.toString();
    } finally {
      isVerifying = false;
      notifyListeners();
    }
  }
}

