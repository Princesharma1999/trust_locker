import '../../domain/entities/asset_entity.dart';
import '../../domain/repositories/assets_repository.dart';
import '../datasources/assets_remote_datasource.dart';

class AssetsRepositoryImpl implements AssetsRepository {
  final AssetsRemoteDataSource remote;

  AssetsRepositoryImpl(this.remote);

  @override
  Stream<List<AssetEntity>> watchAssets({required String ownerId}) {
    return remote.watchAssets(ownerId: ownerId);
  }

  @override
  Future<void> addAsset({
    required String ownerId,
    required String title,
    required String category,
    String? websiteUrl,
    String? usernameOrEmail,
    String? password,
    String? notes,
    List<Map<String, String>>? documents,
  }) {
    return remote.addAsset(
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

  @override
  Future<void> deleteAsset({required String assetId}) {
    return remote.deleteAsset(assetId: assetId);
  }

  @override
  Future<void> updateAsset({
    required String assetId,
    required String title,
    required String category,
    String? websiteUrl,
    String? usernameOrEmail,
    String? password,
    String? notes,
    List<Map<String, String>>? documents,
  }) {
    return remote.updateAsset(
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

