class AssetEntity {
  final String id;
  final String ownerId;
  final String title;
  final String category;
  final String? websiteUrl;
  final String? usernameOrEmail;
  final String? password;
  final String? notes;
  final DateTime? createdAt;
  final List<Map<String, dynamic>>? documents;

  const AssetEntity({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.category,
    this.websiteUrl,
    this.usernameOrEmail,
    this.password,
    this.notes,
    this.createdAt,
    this.documents,
  });
}

