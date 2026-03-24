import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/nominee_model.dart';

class NomineesRemoteDataSource {
  final FirebaseFirestore _firestore;

  NomineesRemoteDataSource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<List<NomineeModel>> watchNominees({required String ownerId}) {
    return _firestore
        .collection('nominees')
        .where('ownerId', isEqualTo: ownerId)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(NomineeModel.fromDoc).toList();
      list.sort(
        (a, b) => (b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0))
            .compareTo(a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0)),
      );
      return list;
    });
  }

  Future<void> addNominee({
    required String ownerId,
    required String fullName,
    required String relationship,
    required String phone,
    required String email,
    String? idProofName,
    String? idProofUrl,
    bool requiresDeathCertificate = false,
  }) async {
    final payload = {
      'ownerId': ownerId,
      'fullName': fullName,
      'relationship': relationship,
      'phone': phone,
      'email': email,
      'emailLower': email.trim().toLowerCase(),
      'status': 'PENDING',
      'createdAt': FieldValue.serverTimestamp(),
      'idProofName': idProofName,
      'idProofUrl': idProofUrl,
      'requiresDeathCertificate': requiresDeathCertificate,
    };
    // ignore: avoid_print
    print('Firestore nominees.add payload=$payload');
    await _firestore.collection('nominees').add(payload);
  }

  Future<void> deleteNominee({required String nomineeId}) async {
    await _firestore.collection('nominees').doc(nomineeId).delete();
  }

  Future<void> updateNomineeIdProof({
    required String nomineeId,
    required String? idProofName,
    required String? idProofUrl,
  }) async {
    final payload = <String, dynamic>{
      'idProofName': idProofName,
      'idProofUrl': idProofUrl,
    };
    // ignore: avoid_print
    print('Firestore nominees.updateIdProof id=$nomineeId payload=$payload');
    await _firestore.collection('nominees').doc(nomineeId).update(payload);
  }

  /// Nominee uploads death cert in portal; required before access if requiresDeathCertificate.
  Future<void> updateNomineeDeathCertificate({
    required String nomineeId,
    required String deathCertificateName,
    required String deathCertificateUrl,
    String? deathCertificateNumber,
    DateTime? dateOfDeath,
  }) async {
    final payload = <String, dynamic>{
      'deathCertificateName': deathCertificateName,
      'deathCertificateUrl': deathCertificateUrl,
      'verificationStatus': 'DOCUMENTS_SUBMITTED',
    };
    if (deathCertificateNumber != null) payload['deathCertificateNumber'] = deathCertificateNumber;
    if (dateOfDeath != null) payload['dateOfDeath'] = Timestamp.fromDate(dateOfDeath);
    await _firestore.collection('nominees').doc(nomineeId).update(payload);
  }
}

