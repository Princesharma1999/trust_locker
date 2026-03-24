import '../repositories/assets_repository.dart';

class UpdateAssetUseCase {
  final AssetsRepository repository;

  UpdateAssetUseCase(this.repository);

  Future<void> call({
    required String assetId,
    required String title,
    required String category,
    String? websiteUrl,
    String? usernameOrEmail,
    String? password,
    String? notes,
    List<Map<String, String>>? documents,
  }) {
    return repository.updateAsset(
      assetId: assetId,
      title: title,
      category: category,
      websiteUrl: websiteUrl,
      usernameOrEmail: usernameOrEmail,
      password: password,
      notes: notes,
      documents: documents,
    );
  }
}

