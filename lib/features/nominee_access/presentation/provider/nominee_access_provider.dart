import 'package:flutter/foundation.dart';
import 'package:trust_locker/features/nominees/domain/entities/nominee_entity.dart';
import 'package:trust_locker/features/nominees/domain/repositories/nominees_repository.dart';
import '../../domain/entities/nominee_access_request.dart';
import '../../domain/repositories/nominee_access_repository.dart';

export '../../domain/repositories/nominee_access_repository.dart' show VerificationStatusData;

/// Provider for nominee access flow (request, OTP, upload, status).
class NomineeAccessProvider extends ChangeNotifier {
  final NomineeAccessRepository accessRepo;
  final NomineesRepository nomineesRepo;

  NomineeAccessProvider({
    required this.accessRepo,
    required this.nomineesRepo,
  });

  bool isLoading = false;
  String? errorMessage;

  /// Request access: returns (requestId, otp). OTP shown for dev; production sends email.
  Future<({String requestId, String otp})?> requestAccess({
    required String deceasedEmail,
    required String nomineeEmail,
  }) async {
    try {
      errorMessage = null;
      isLoading = true;
      notifyListeners();
      final result = await accessRepo.requestAccess(
        deceasedEmail: deceasedEmail.trim(),
        nomineeEmail: nomineeEmail.trim(),
      );
      return result;
    } catch (e) {
      errorMessage = e.toString();
      return null;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> verifyOtp({required String requestId, required String code}) async {
    try {
      errorMessage = null;
      isLoading = true;
      notifyListeners();
      return await accessRepo.verifyOtp(requestId: requestId, code: code);
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<NomineeAccessRequest?> getRequest(String requestId) async {
    try {
      errorMessage = null;
      return await accessRepo.getRequest(requestId);
    } catch (e) {
      errorMessage = e.toString();
      return null;
    }
  }

  Future<NomineeEntity?> getNominee(String nomineeId) async {
    try {
      errorMessage = null;
      return await accessRepo.getNominee(nomineeId);
    } catch (e) {
      errorMessage = e.toString();
      return null;
    }
  }

  Future<void> markDocumentsSubmitted(String requestId) async {
    try {
      errorMessage = null;
      isLoading = true;
      notifyListeners();
      await accessRepo.markDocumentsSubmitted(requestId);
    } catch (e) {
      errorMessage = e.toString();
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Live stream of verification status (request + nominee). Updates when either changes.
  Stream<VerificationStatusData> watchVerificationStatus({
    required String requestId,
    required String nomineeId,
  }) =>
      accessRepo.watchVerificationStatus(requestId: requestId, nomineeId: nomineeId);
}
