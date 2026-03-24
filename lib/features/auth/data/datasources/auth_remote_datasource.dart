import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';

class AuthRemoteDataSource {

  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  AuthRemoteDataSource({FirebaseAuth? firebaseAuth, FirebaseFirestore? firestore})
      : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  Future<UserModel> login(String email, String password) async {

    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user!;

    String? fullName;
    String? phone;
    final doc = await _firestore.collection('user').doc(user.uid).get();
    if (doc.exists) {
      final data = doc.data();
      fullName = data?['fullName'] as String?;
      phone = data?['phone'] as String?;
    }

    return UserModel(
      id: user.uid,
      email: user.email ?? '',
      fullName: fullName,
      phone: phone,
    );

  }

  Future<UserModel> signup(String email, String password) async {

    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user!;
    return UserModel.fromFirebaseUser(user);

  }

  Future<void> saveUserProfile({
    required String uid,
    required String fullName,
    required String email,
    required String phone,
  }) async {
    try {
      // Extra logging to debug Firestore writes in development
      // (remove or adjust for production).
      // Project/app sanity check:
      // ignore: avoid_print
      print('Saving user in Firestore to project: ${_firestore.app.options.projectId}, uid: $uid');

      await _firestore.collection('user').doc(uid).set({
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      // ignore: avoid_print
      print('User document written to collection \"user\" with id: $uid');
    } catch (e, st) {
      // Log the full error so we can see if rules/config are blocking the write.
      // ignore: avoid_print
      print('Error saving user profile: $e');
      // ignore: avoid_print
      print(st);
      rethrow;
    }
  }

  /// Returns vaultSalt (base64) and vaultKeyFingerprint if vault is set; null otherwise.
  Future<Map<String, String>?> getVaultInfo(String uid) async {
    final doc = await _firestore.collection('user').doc(uid).get();
    final data = doc.data();
    if (data == null) return null;
    final salt = data['vaultSalt'] as String?;
    final fingerprint = data['vaultKeyFingerprint'] as String?;
    if (salt == null || salt.isEmpty) return null;
    return {'vaultSalt': salt, 'vaultKeyFingerprint': fingerprint ?? ''};
  }

  Future<void> saveVaultSetup({
    required String uid,
    required String saltBase64,
    required String keyFingerprint,
  }) async {
    await _firestore.collection('user').doc(uid).set({
      'vaultSalt': saltBase64,
      'vaultKeyFingerprint': keyFingerprint,
    }, SetOptions(merge: true));
  }

  Future<String> sendPhoneCode(String phoneNumber) async {
    late String verificationId;

    await _firebaseAuth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (_) {},
      verificationFailed: (e) => throw e,
      codeSent: (id, _) {
        verificationId = id;
      },
      codeAutoRetrievalTimeout: (id) {
        verificationId = id;
      },
    );

    return verificationId;
  }

  Future<UserModel> verifyPhoneCode({
    required String verificationId,
    required String smsCode,
  }) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    final result = await _firebaseAuth.signInWithCredential(credential);
    final user = result.user!;
    return UserModel.fromFirebaseUser(user);
  }

}
