import '../repositories/assets_repository.dart';

class DeleteAssetUseCase {
  final AssetsRepository repository;

  DeleteAssetUseCase(this.repository);

  Future<void> call({required String assetId}) {
    return repository.deleteAsset(assetId: assetId);
  }
}

