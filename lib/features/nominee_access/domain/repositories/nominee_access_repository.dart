import 'package:trust_locker/features/nominees/domain/entities/nominee_entity.dart';
import '../entities/nominee_access_request.dart';

/// Emitted when request or nominee doc changes (live status updates).
typedef VerificationStatusData = ({NomineeAccessRequest? request, NomineeEntity? nominee});

abstract class NomineeAccessRepository {
  Future<({String requestId, String otp})?> requestAccess({
    required String deceasedEmail,
    required String nomineeEmail,
  });
  Future<bool> verifyOtp({required String requestId, required String code});
  Future<NomineeAccessRequest?> getRequest(String requestId);
  Future<NomineeEntity?> getNominee(String nomineeId);
  Future<void> markDocumentsSubmitted(String requestId);
  /// Live stream: emits whenever request or nominee status changes.
  Stream<VerificationStatusData> watchVerificationStatus({required String requestId, required String nomineeId});
}
