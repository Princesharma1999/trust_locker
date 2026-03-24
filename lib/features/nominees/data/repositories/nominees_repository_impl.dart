import '../../domain/entities/nominee_entity.dart';
import '../../domain/repositories/nominees_repository.dart';
import '../datasources/nominees_remote_datasource.dart';

class NomineesRepositoryImpl implements NomineesRepository {
  final NomineesRemoteDataSource remote;

  NomineesRepositoryImpl(this.remote);

  @override
  Stream<List<NomineeEntity>> watchNominees({required String ownerId}) {
    return remote.watchNominees(ownerId: ownerId);
  }

  @override
  Future<void> addNominee({
    required String ownerId,
    required String fullName,
    required String relationship,
    required String phone,
    required String email,
    String? idProofName,
    String? idProofUrl,
    bool requiresDeathCertificate = false,
  }) {
    return remote.addNominee(
      ownerId: ownerId,
      fullName: fullName,
      relationship: relationship,
      phone: phone,
      email: email,
      idProofName: idProofName,
      idProofUrl: idProofUrl,
      requiresDeathCertificate: requiresDeathCertificate,
    );
  }

  @override
  Future<void> updateNomineeDeathCertificate({
    required String nomineeId,
    required String deathCertificateName,
    required String deathCertificateUrl,
    String? deathCertificateNumber,
    DateTime? dateOfDeath,
  }) =>
      remote.updateNomineeDeathCertificate(
        nomineeId: nomineeId,
        deathCertificateName: deathCertificateName,
        deathCertificateUrl: deathCertificateUrl,
        deathCertificateNumber: deathCertificateNumber,
        dateOfDeath: dateOfDeath,
      );

  @override
  Future<void> deleteNominee({required String nomineeId}) {
    return remote.deleteNominee(nomineeId: nomineeId);
  }

  @override
  Future<void> updateNomineeIdProof({
    required String nomineeId,
    required String? idProofName,
    required String? idProofUrl,
  }) {
    return remote.updateNomineeIdProof(
      nomineeId: nomineeId,
      idProofName: idProofName,
      idProofUrl: idProofUrl,
    );
  }
}

