import '../entities/nominee_entity.dart';
import '../repositories/nominees_repository.dart';

class WatchNomineesUseCase {
  final NomineesRepository repository;

  WatchNomineesUseCase(this.repository);

  Stream<List<NomineeEntity>> call({required String ownerId}) {
    return repository.watchNominees(ownerId: ownerId);
  }
}

