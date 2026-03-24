import '../repositories/nominees_repository.dart';

class UpdateNomineeIdProofUseCase {
  final NomineesRepository repository;

  UpdateNomineeIdProofUseCase(this.repository);

  Future<void> call({
    required String nomineeId,
    required String? idProofName,
    required String? idProofUrl,
  }) {
    return repository.updateNomineeIdProof(
      nomineeId: nomineeId,
      idProofName: idProofName,
      idProofUrl: idProofUrl,
    );
  }
}

