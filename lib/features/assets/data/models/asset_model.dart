import '../../domain/entities/asset_entity.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AssetModel extends AssetEntity {
  const AssetModel({
    required super.id,
    required super.ownerId,
    required super.title,
    required super.category,
    super.websiteUrl,
    super.usernameOrEmail,
    super.password,
    super.notes,
    super.createdAt,
    super.documents,
  });

  factory AssetModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final ts = data['createdAt'];
    final rawDocs = data['documents'];
    return AssetModel(
      id: doc.id,
      ownerId: (data['ownerId'] ?? '') as String,
      title: (data['title'] ?? '') as String,
      category: (data['category'] ?? 'Password') as String,
      websiteUrl: data['websiteUrl'] as String?,
      usernameOrEmail: data['usernameOrEmail'] as String?,
      password: data['password'] as String?,
      notes: data['notes'] as String?,
      createdAt: ts is Timestamp ? ts.toDate() : null,
      documents: rawDocs is List ? List<Map<String, dynamic>>.from(rawDocs) : null,
    );
  }
}

