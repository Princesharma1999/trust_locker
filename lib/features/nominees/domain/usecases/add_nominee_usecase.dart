import '../repositories/nominees_repository.dart';

class AddNomineeUseCase {
  final NomineesRepository repository;

  AddNomineeUseCase(this.repository);

  Future<void> call({
    required String ownerId,
    required String fullName,
    required String relationship,
    required String phone,
    required String email,
    String? idProofName,
    String? idProofUrl,
    bool requiresDeathCertificate = false,
  }) =>
      repository.addNominee(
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

