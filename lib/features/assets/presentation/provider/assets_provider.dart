import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../domain/entities/asset_entity.dart';
import '../../domain/usecases/add_asset_usecase.dart';
import '../../domain/usecases/watch_assets_usecase.dart';
import '../../domain/usecases/delete_asset_usecase.dart';
import '../../domain/usecases/update_asset_usecase.dart';

class AssetsProvider extends ChangeNotifier {
  final WatchAssetsUseCase watchAssetsUseCase;
  final AddAssetUseCase addAssetUseCase;
  final DeleteAssetUseCase deleteAssetUseCase;
  final UpdateAssetUseCase updateAssetUseCase;

  AssetsProvider({
    required this.watchAssetsUseCase,
    required this.addAssetUseCase,
    required this.deleteAssetUseCase,
    required this.updateAssetUseCase,
  });

  StreamSubscription<List<AssetEntity>>? _sub;

  bool isLoading = false;
  String? errorMessage;
  List<AssetEntity> assets = const [];

  void startWatching({required String ownerId}) {
    _sub?.cancel();
    _sub = watchAssetsUseCase(ownerId: ownerId).listen(
      (list) {
        assets = list;
        notifyListeners();
      },
      onError: (e) {
        errorMessage = e.toString();
        notifyListeners();
      },
    );
  }

  Map<String, List<AssetEntity>> get assetsByCategory {
    final map = <String, List<AssetEntity>>{};
    for (final a in assets) {
      final key = (a.category).toLowerCase();
      (map[key] ??= []).add(a);
    }
    return map;
  }

  int countFor(String categoryKey) =>
      assetsByCategory[categoryKey.toLowerCase()]?.length ?? 0;

  Future<bool> addAsset({
    required String ownerId,
    required String title,
    required String category,
    String? websiteUrl,
    String? usernameOrEmail,
    String? password,
    String? notes,
    List<Map<String, String>>? documents,
  }) async {
    try {
      errorMessage = null;
      isLoading = true;
      notifyListeners();

      await addAssetUseCase(
        ownerId: ownerId,
        title: title,
        category: category,
        websiteUrl: websiteUrl,
        usernameOrEmail: usernameOrEmail,
        password: password,
        notes: notes,
        documents: documents,
      );
      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteAsset(String assetId) async {
    try {
      errorMessage = null;
      isLoading = true;
      notifyListeners();
      await deleteAssetUseCase(assetId: assetId);
      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateAsset({
    required String assetId,
    required String title,
    required String category,
    String? websiteUrl,
    String? usernameOrEmail,
    String? password,
    String? notes,
    List<Map<String, String>>? documents,
  }) async {
    try {
      errorMessage = null;
      isLoading = true;
      notifyListeners();
      await updateAssetUseCase(
        assetId: assetId,
        title: title,
        category: category,
        websiteUrl: websiteUrl,
        usernameOrEmail: usernameOrEmail,
        password: password,
        notes: notes,
        documents: documents,
      );
      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

