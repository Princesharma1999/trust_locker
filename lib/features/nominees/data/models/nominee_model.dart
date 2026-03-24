import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/nominee_entity.dart';

class NomineeModel extends NomineeEntity {
  const NomineeModel({
    required super.id,
    required super.ownerId,
    required super.fullName,
    required super.relationship,
    required super.phone,
    required super.email,
    required super.status,
    super.createdAt,
    super.idProofName,
    super.idProofUrl,
    super.requiresDeathCertificate,
    super.deathCertificateName,
    super.deathCertificateUrl,
    super.verificationStatus,
    super.deathCertificateNumber,
    super.dateOfDeath,
  });

  factory NomineeModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final ts = data['createdAt'];
    return NomineeModel(
      id: doc.id,
      ownerId: (data['ownerId'] ?? '') as String,
      fullName: (data['fullName'] ?? '') as String,
      relationship: (data['relationship'] ?? '') as String,
      phone: (data['phone'] ?? '') as String,
      email: (data['email'] ?? '') as String,
      status: (data['status'] ?? 'PENDING') as String,
      createdAt: ts is Timestamp ? ts.toDate() : null,
      idProofName: data['idProofName'] as String?,
      idProofUrl: data['idProofUrl'] as String?,
      requiresDeathCertificate: data['requiresDeathCertificate'] == true,
      deathCertificateName: data['deathCertificateName'] as String?,
      deathCertificateUrl: data['deathCertificateUrl'] as String?,
      verificationStatus: data['verificationStatus'] as String?,
      deathCertificateNumber: data['deathCertificateNumber'] as String?,
      dateOfDeath: (data['dateOfDeath'] as Timestamp?)?.toDate(),
    );
  }
}

