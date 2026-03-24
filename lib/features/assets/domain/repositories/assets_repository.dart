import '../entities/asset_entity.dart';

abstract class AssetsRepository {
  Stream<List<AssetEntity>> watchAssets({required String ownerId});

  Future<void> addAsset({
    required String ownerId,
    required String title,
    required String category,
    String? websiteUrl,
    String? usernameOrEmail,
    String? password,
    String? notes,
    List<Map<String, String>>? documents,
  });

  Future<void> deleteAsset({required String assetId});

  Future<void> updateAsset({
    required String assetId,
    required String title,
    required String category,
    String? websiteUrl,
    String? usernameOrEmail,
    String? password,
    String? notes,
    List<Map<String, String>>? documents,
  });
}

