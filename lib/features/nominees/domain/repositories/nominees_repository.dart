import '../entities/nominee_entity.dart';

abstract class NomineesRepository {
  Stream<List<NomineeEntity>> watchNominees({required String ownerId});

  Future<void> addNominee({
    required String ownerId,
    required String fullName,
    required String relationship,
    required String phone,
    required String email,
    String? idProofName,
    String? idProofUrl,
    bool requiresDeathCertificate = false,
  });

  Future<void> deleteNominee({required String nomineeId});

  Future<void> updateNomineeIdProof({
    required String nomineeId,
    required String? idProofName,
    required String? idProofUrl,
  });

  Future<void> updateNomineeDeathCertificate({
    required String nomineeId,
    required String deathCertificateName,
    required String deathCertificateUrl,
    String? deathCertificateNumber,
    DateTime? dateOfDeath,
  });
}

