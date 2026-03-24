import 'dart:async';
import 'package:trust_locker/features/nominees/domain/entities/nominee_entity.dart';
import '../../domain/entities/nominee_access_request.dart';
import '../../domain/repositories/nominee_access_repository.dart';
import '../datasources/nominee_access_remote_datasource.dart';

class NomineeAccessRepositoryImpl implements NomineeAccessRepository {
  final NomineeAccessRemoteDataSource remote;

  NomineeAccessRepositoryImpl(this.remote);

  @override
  Future<({String requestId, String otp})?> requestAccess({
    required String deceasedEmail,
    required String nomineeEmail,
  }) =>
      remote.requestNomineeAccess(
        deceasedEmail: deceasedEmail,
        nomineeEmail: nomineeEmail,
      );

  @override
  Future<bool> verifyOtp({required String requestId, required String code}) =>
      remote.verifyNomineeOtp(requestId: requestId, code: code);

  @override
  Future<NomineeAccessRequest?> getRequest(String requestId) =>
      remote.getAccessRequest(requestId);

  @override
  Future<NomineeEntity?> getNominee(String nomineeId) async =>
      remote.getNominee(nomineeId);

  @override
  Future<void> markDocumentsSubmitted(String requestId) =>
      remote.markDocumentsSubmitted(requestId);

  @override
  Stream<VerificationStatusData> watchVerificationStatus({
    required String requestId,
    required String nomineeId,
  }) {
    NomineeAccessRequest? lastRequest;
    NomineeEntity? lastNominee;
    final controller = StreamController<VerificationStatusData>.broadcast();
    void emit() => controller.add((request: lastRequest, nominee: lastNominee));

    final sub1 = remote.watchAccessRequest(requestId).listen((r) {
      lastRequest = r;
      emit();
    });
    final sub2 = remote.watchNominee(nomineeId).listen((n) {
      lastNominee = n;
      emit();
    });
    controller.onCancel = () {
      sub1.cancel();
      sub2.cancel();
    };
    return controller.stream;
  }
}
