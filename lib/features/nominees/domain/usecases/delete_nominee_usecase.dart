import '../repositories/nominees_repository.dart';

class DeleteNomineeUseCase {
  final NomineesRepository repository;

  DeleteNomineeUseCase(this.repository);

  Future<void> call({required String nomineeId}) {
    return repository.deleteNominee(nomineeId: nomineeId);
  }
}

