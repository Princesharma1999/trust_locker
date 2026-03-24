import '../entities/asset_entity.dart';
import '../repositories/assets_repository.dart';

class WatchAssetsUseCase {
  final AssetsRepository repository;

  WatchAssetsUseCase(this.repository);

  Stream<List<AssetEntity>> call({required String ownerId}) {
    return repository.watchAssets(ownerId: ownerId);
  }
}

