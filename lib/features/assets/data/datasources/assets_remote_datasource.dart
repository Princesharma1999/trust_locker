import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/crypto/vault_crypto.dart';
import '../../../../core/crypto/vault_key_holder.dart';
import '../models/asset_model.dart';

class AssetsRemoteDataSource {
  final FirebaseFirestore _firestore;

  AssetsRemoteDataSource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<List<AssetModel>> watchAssets({required String ownerId}) {
    final key = VaultKeyHolder.key;
    return _firestore
        .collection('assets')
        .where('ownerId', isEqualTo: ownerId)
        .snapshots()
        .map((snap) {
          final list = <AssetModel>[];
          for (final doc in snap.docs) {
            final data = doc.data();
            if (data['encryptedPayload'] != null && key != null) {
              try {
                final decrypted = VaultCrypto.decryptString(
                  data['encryptedPayload'] as String,
                  key,
                );
                final map = jsonDecode(decrypted) as Map<String, dynamic>;
                list.add(_modelFromDecrypted(doc, data, map));
              } catch (_) {
                // Skip corrupted or wrong-key docs
              }
            } else if (data['encryptedPayload'] == null) {
              list.add(AssetModel.fromDoc(doc));
            }
          }
          list.sort(
            (a, b) => (b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0))
                .compareTo(a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0)),
          );
          return list;
        });
  }

  static AssetModel _modelFromDecrypted(
    DocumentSnapshot<Map<String, dynamic>> doc,
    Map<String, dynamic> data,
    Map<String, dynamic> map,
  ) {
    final ts = data['createdAt'];
    final rawDocs = map['documents'];
    return AssetModel(
      id: doc.id,
      ownerId: (data['ownerId'] ?? '') as String,
      title: (map['title'] ?? '') as String,
      category: (map['category'] ?? 'Password') as String,
      websiteUrl: map['websiteUrl'] as String?,
      usernameOrEmail: map['usernameOrEmail'] as String?,
      password: map['password'] as String?,
      notes: map['notes'] as String?,
      createdAt: ts is Timestamp ? ts.toDate() : null,
      documents: rawDocs is List ? List<Map<String, dynamic>>.from(rawDocs) : null,
    );
  }

  Future<void> addAsset({
    required String ownerId,
    required String title,
    required String category,
    String? websiteUrl,
    String? usernameOrEmail,
    String? password,
    String? notes,
    List<Map<String, String>>? documents,
  }) async {
    final key = VaultKeyHolder.key;
    if (key == null) throw StateError('Vault not unlocked');
    final payload = <String, dynamic>{
      'title': title,
      'category': category,
      'websiteUrl': websiteUrl,
      'usernameOrEmail': usernameOrEmail,
      'password': password,
      'notes': notes,
      'documents': documents,
    };
    final encrypted = VaultCrypto.encryptString(jsonEncode(payload), key);
    await _firestore.collection('assets').add({
      'ownerId': ownerId,
      'encryptedPayload': encrypted,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteAsset({required String assetId}) async {
    await _firestore.collection('assets').doc(assetId).delete();
  }

  Future<void> updateAsset({
    required String assetId,
    required String title,
    required String category,
    String? websiteUrl,
    String? usernameOrEmail,
    String? password,
    String? notes,
    List<Map<String, String>>? documents,
  }) async {
    final key = VaultKeyHolder.key;
    if (key == null) throw StateError('Vault not unlocked');
    final payload = <String, dynamic>{
      'title': title,
      'category': category,
      'websiteUrl': websiteUrl,
      'usernameOrEmail': usernameOrEmail,
      'password': password,
      'notes': notes,
      'documents': documents,
    };
    final encrypted = VaultCrypto.encryptString(jsonEncode(payload), key);
    await _firestore.collection('assets').doc(assetId).update({
      'encryptedPayload': encrypted,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}

