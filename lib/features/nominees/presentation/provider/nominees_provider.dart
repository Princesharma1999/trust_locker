import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../domain/entities/nominee_entity.dart';
import '../../domain/usecases/watch_nominees_usecase.dart';
import '../../domain/usecases/add_nominee_usecase.dart';
import '../../domain/usecases/delete_nominee_usecase.dart';
import '../../domain/usecases/update_nominee_id_proof_usecase.dart';
import '../../domain/usecases/update_nominee_death_certificate_usecase.dart';

class NomineesProvider extends ChangeNotifier {
  final WatchNomineesUseCase watchUseCase;
  final AddNomineeUseCase addUseCase;
  final DeleteNomineeUseCase deleteUseCase;
  final UpdateNomineeIdProofUseCase updateIdProofUseCase;
  final UpdateNomineeDeathCertificateUseCase updateDeathCertUseCase;

  NomineesProvider({
    required this.watchUseCase,
    required this.addUseCase,
    required this.deleteUseCase,
    required this.updateIdProofUseCase,
    required this.updateDeathCertUseCase,
  });

  StreamSubscription<List<NomineeEntity>>? _sub;

  bool isLoading = false;
  String? errorMessage;
  List<NomineeEntity> nominees = const [];

  void startWatching({required String ownerId}) {
    _sub?.cancel();
    _sub = watchUseCase(ownerId: ownerId).listen(
      (list) {
        nominees = list;
        notifyListeners();
      },
      onError: (e) {
        errorMessage = e.toString();
        notifyListeners();
      },
    );
  }

  Future<bool> addNominee({
    required String ownerId,
    required String fullName,
    required String relationship,
    required String phone,
    required String email,
    String? idProofName,
    String? idProofUrl,
    bool requiresDeathCertificate = false,
  }) async {
    try {
      errorMessage = null;
      isLoading = true;
      notifyListeners();
      await addUseCase(
        ownerId: ownerId,
        fullName: fullName,
        relationship: relationship,
        phone: phone,
        email: email,
        idProofName: idProofName,
        idProofUrl: idProofUrl,
        requiresDeathCertificate: requiresDeathCertificate,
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

  Future<bool> deleteNominee(String nomineeId) async {
    try {
      errorMessage = null;
      isLoading = true;
      notifyListeners();
      await deleteUseCase(nomineeId: nomineeId);
      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateNomineeIdProof({
    required String nomineeId,
    required String? idProofName,
    required String? idProofUrl,
  }) async {
    try {
      errorMessage = null;
      isLoading = true;
      notifyListeners();
      await updateIdProofUseCase(
        nomineeId: nomineeId,
        idProofName: idProofName,
        idProofUrl: idProofUrl,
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

  /// Nominee portal: upload death cert before accessing info (when requiresDeathCertificate).
  Future<bool> updateNomineeDeathCertificate({
    required String nomineeId,
    required String deathCertificateName,
    required String deathCertificateUrl,
    String? deathCertificateNumber,
    DateTime? dateOfDeath,
  }) async {
    try {
      errorMessage = null;
      isLoading = true;
      notifyListeners();
      await updateDeathCertUseCase(
        nomineeId: nomineeId,
        deathCertificateName: deathCertificateName,
        deathCertificateUrl: deathCertificateUrl,
        deathCertificateNumber: deathCertificateNumber,
        dateOfDeath: dateOfDeath,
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

