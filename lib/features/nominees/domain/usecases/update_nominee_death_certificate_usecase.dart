import '../repositories/nominees_repository.dart';

/// Nominee uploads death cert in portal; required before access if requiresDeathCertificate.
class UpdateNomineeDeathCertificateUseCase {
  final NomineesRepository repository;

  UpdateNomineeDeathCertificateUseCase(this.repository);

  Future<void> call({
    required String nomineeId,
    required String deathCertificateName,
    required String deathCertificateUrl,
    String? deathCertificateNumber,
    DateTime? dateOfDeath,
  }) =>
      repository.updateNomineeDeathCertificate(
        nomineeId: nomineeId,
        deathCertificateName: deathCertificateName,
        deathCertificateUrl: deathCertificateUrl,
        deathCertificateNumber: deathCertificateNumber,
        dateOfDeath: dateOfDeath,
      );
}
