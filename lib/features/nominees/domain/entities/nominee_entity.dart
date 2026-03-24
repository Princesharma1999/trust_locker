class NomineeEntity {
  final String id;
  final String ownerId;
  final String fullName;
  final String relationship;
  final String phone;
  final String email;
  final String status; // e.g. VERIFIED, PENDING
  final DateTime? createdAt;
  final String? idProofName;
  final String? idProofUrl;
  /// If true, nominee must upload death certificate in portal before accessing info.
  final bool requiresDeathCertificate;
  final String? deathCertificateName;
  final String? deathCertificateUrl;
  /// DOCUMENTS_SUBMITTED, UNDER_REVIEW, VERIFIED
  final String? verificationStatus;
  final String? deathCertificateNumber;
  final DateTime? dateOfDeath;

  const NomineeEntity({
    required this.id,
    required this.ownerId,
    required this.fullName,
    required this.relationship,
    required this.phone,
    required this.email,
    required this.status,
    this.createdAt,
    this.idProofName,
    this.idProofUrl,
    this.requiresDeathCertificate = false,
    this.deathCertificateName,
    this.deathCertificateUrl,
    this.verificationStatus,
    this.deathCertificateNumber,
    this.dateOfDeath,
  });

  /// Nominee can access info only if: death cert not required, or death cert already uploaded.
  bool get canAccessInfo =>
      !requiresDeathCertificate ||
      (deathCertificateUrl != null && deathCertificateUrl!.isNotEmpty);
}

