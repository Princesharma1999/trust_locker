import '../repositories/assets_repository.dart';

class AddAssetUseCase {
  final AssetsRepository repository;

  AddAssetUseCase(this.repository);

  Future<void> call({
    required String ownerId,
    required String title,
    required String category,
    String? websiteUrl,
    String? usernameOrEmail,
    String? password,
    String? notes,
    List<Map<String, String>>? documents,
  }) {
    return repository.addAsset(
      ownerId: ownerId,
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

