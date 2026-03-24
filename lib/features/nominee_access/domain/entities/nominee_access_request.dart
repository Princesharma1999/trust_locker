/// Nominee access request - tracks OTP, documents, verification status.
class NomineeAccessRequest {
  final String id;
  final String deceasedEmail;
  final String nomineeEmail;
  final String nomineeId;
  final String ownerId;
  final String status; // REQUESTED, OTP_VERIFIED, DOCUMENTS_SUBMITTED, UNDER_REVIEW, VERIFIED
  final DateTime? createdAt;
  final DateTime? otpExpiresAt;

  const NomineeAccessRequest({
    required this.id,
    required this.deceasedEmail,
    required this.nomineeEmail,
    required this.nomineeId,
    required this.ownerId,
    required this.status,
    this.createdAt,
    this.otpExpiresAt,
  });

  bool get isOtpVerified => status != 'REQUESTED';
  bool get canUploadDocuments => status == 'OTP_VERIFIED';
  bool get isVerified => status == 'VERIFIED';
}
