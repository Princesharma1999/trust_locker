import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:trust_locker/features/nominees/data/models/nominee_model.dart';
import '../../domain/entities/nominee_access_request.dart';

/// Handles nominee access flow: lookup, OTP, verification.
class NomineeAccessRemoteDataSource {
  final FirebaseFirestore _firestore;

  NomineeAccessRemoteDataSource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  static const _otpExpiryMinutes = 10;

  /// Find owner uid by email (user collection). Matches exact email (case-sensitive).
  Future<String?> findOwnerUidByEmail(String email) async {
    final normalized = email.trim();
    if (normalized.isEmpty) return null;
    final q = await _firestore
        .collection('user')
        .where('email', isEqualTo: normalized)
        .limit(1)
        .get();
    if (q.docs.isNotEmpty) return q.docs.first.id;
    // Fallback: try lowercase (if user doc stores lowercase)
    final q2 = await _firestore
        .collection('user')
        .where('email', isEqualTo: normalized.toLowerCase())
        .limit(1)
        .get();
    return q2.docs.isNotEmpty ? q2.docs.first.id : null;
  }

  /// Find nominee by ownerId and nominee email. Uses emailLower for new nominees, fallback to email.
  Future<NomineeModel?> findNomineeByOwnerAndEmail(String ownerId, String nomineeEmail) async {
    final email = nomineeEmail.trim();
    if (email.isEmpty) return null;
    final emailLower = email.toLowerCase();
    var q = await _firestore
        .collection('nominees')
        .where('ownerId', isEqualTo: ownerId)
        .where('emailLower', isEqualTo: emailLower)
        .limit(1)
        .get();
    if (q.docs.isEmpty) {
      q = await _firestore
          .collection('nominees')
          .where('ownerId', isEqualTo: ownerId)
          .where('email', isEqualTo: email)
          .limit(1)
          .get();
    }
    if (q.docs.isEmpty) return null;
    return NomineeModel.fromDoc(q.docs.first);
  }

  /// Request access: validate nominee, create OTP, return request id and otp.
  /// Production: OTP should be sent via email (Cloud Function). For dev, return otp for UI display.
  Future<({String requestId, String otp})?> requestNomineeAccess({
    required String deceasedEmail,
    required String nomineeEmail,
  }) async {
    final ownerId = await findOwnerUidByEmail(deceasedEmail);
    if (ownerId == null) return null;
    final nominee = await findNomineeByOwnerAndEmail(ownerId, nomineeEmail);
    if (nominee == null) return null;

    final otp = '${(Random().nextDouble() * 900000 + 100000).floor()}';
    final expiresAt = DateTime.now().add(Duration(minutes: _otpExpiryMinutes));

    final payload = {
      'nomineeId': nominee.id,
      'ownerId': ownerId,
      'deceasedEmail': deceasedEmail.trim().toLowerCase(),
      'nomineeEmail': nomineeEmail.trim().toLowerCase(),
      'otp': otp,
      'otpExpiresAt': Timestamp.fromDate(expiresAt),
      'status': 'REQUESTED',
      'createdAt': FieldValue.serverTimestamp(),
    };
    final ref = await _firestore.collection('nominee_access_requests').add(payload);
    return (requestId: ref.id, otp: otp);
  }

  /// Verify OTP and advance status to OTP_VERIFIED.
  Future<bool> verifyNomineeOtp({required String requestId, required String code}) async {
    final doc = await _firestore.collection('nominee_access_requests').doc(requestId).get();
    if (!doc.exists) return false;
    final data = doc.data() ?? {};
    final storedOtp = data['otp'] as String?;
    final expiresAt = (data['otpExpiresAt'] as Timestamp?)?.toDate();
    if (storedOtp != code.trim()) return false;
    if (expiresAt != null && DateTime.now().isAfter(expiresAt)) return false;

    await _firestore.collection('nominee_access_requests').doc(requestId).update({
      'status': 'OTP_VERIFIED',
      'otpVerifiedAt': FieldValue.serverTimestamp(),
    });
    return true;
  }

  /// Get access request by id.
  Future<NomineeAccessRequest?> getAccessRequest(String requestId) async {
    final doc = await _firestore.collection('nominee_access_requests').doc(requestId).get();
    if (!doc.exists) return null;
    return _requestFromDoc(doc);
  }

  NomineeAccessRequest _requestFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return NomineeAccessRequest(
      id: doc.id,
      deceasedEmail: (d['deceasedEmail'] ?? '') as String,
      nomineeEmail: (d['nomineeEmail'] ?? '') as String,
      nomineeId: (d['nomineeId'] ?? '') as String,
      ownerId: (d['ownerId'] ?? '') as String,
      status: (d['status'] ?? 'REQUESTED') as String,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
      otpExpiresAt: (d['otpExpiresAt'] as Timestamp?)?.toDate(),
    );
  }

  /// Get nominee by id.
  Future<NomineeModel?> getNominee(String nomineeId) async {
    final doc = await _firestore.collection('nominees').doc(nomineeId).get();
    if (!doc.exists) return null;
    return NomineeModel.fromDoc(doc);
  }

  /// Update request status to DOCUMENTS_SUBMITTED (after death cert upload).
  Future<void> markDocumentsSubmitted(String requestId) async {
    await _firestore.collection('nominee_access_requests').doc(requestId).update({
      'status': 'DOCUMENTS_SUBMITTED',
      'documentsSubmittedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Live stream of access request (updates when status changes).
  Stream<NomineeAccessRequest?> watchAccessRequest(String requestId) =>
      _firestore.collection('nominee_access_requests').doc(requestId).snapshots().map(
            (snap) => snap.exists ? _requestFromDoc(snap) : null,
          );

  /// Live stream of nominee (updates when verificationStatus changes).
  Stream<NomineeModel?> watchNominee(String nomineeId) =>
      _firestore.collection('nominees').doc(nomineeId).snapshots().map(
            (snap) => snap.exists ? NomineeModel.fromDoc(snap) : null,
          );
}
