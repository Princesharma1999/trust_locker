import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../storage/app_preferences.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/signup_usecase.dart';
import '../../features/assets/data/datasources/assets_remote_datasource.dart';
import '../../features/assets/data/repositories/assets_repository_impl.dart';
import '../../features/assets/domain/repositories/assets_repository.dart';
import '../../features/assets/domain/usecases/add_asset_usecase.dart';
import '../../features/assets/domain/usecases/watch_assets_usecase.dart';
import '../../features/assets/domain/usecases/delete_asset_usecase.dart';
import '../../features/assets/domain/usecases/update_asset_usecase.dart';
import '../../features/nominees/data/datasources/nominees_remote_datasource.dart';
import '../../features/nominees/data/repositories/nominees_repository_impl.dart';
import '../../features/nominees/domain/repositories/nominees_repository.dart';
import '../../features/nominees/domain/usecases/watch_nominees_usecase.dart';
import '../../features/nominees/domain/usecases/add_nominee_usecase.dart';
import '../../features/nominees/domain/usecases/delete_nominee_usecase.dart';
import '../../features/nominees/domain/usecases/update_nominee_id_proof_usecase.dart';
import '../../features/nominees/domain/usecases/update_nominee_death_certificate_usecase.dart';
import '../../features/nominee_access/data/datasources/nominee_access_remote_datasource.dart';
import '../../features/nominee_access/data/repositories/nominee_access_repository_impl.dart';
import '../../features/nominee_access/domain/repositories/nominee_access_repository.dart';

final sl = GetIt.instance;

Future<void> setupServiceLocator() async {

  final prefs = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => prefs);
  sl.registerLazySingleton(() => AppPreferences(sl<SharedPreferences>()));

  // Firebase
  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseFirestore.instance);

  // Auth data layer
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSource(
      firebaseAuth: sl<FirebaseAuth>(),
      firestore: sl<FirebaseFirestore>(),
    ),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl<AuthRemoteDataSource>()),
  );

  // Use cases
  sl.registerLazySingleton(() => LoginUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => SignupUseCase(sl<AuthRepository>()));

  // Assets data layer
  sl.registerLazySingleton<AssetsRemoteDataSource>(
    () => AssetsRemoteDataSource(firestore: sl<FirebaseFirestore>()),
  );
  sl.registerLazySingleton<AssetsRepository>(
    () => AssetsRepositoryImpl(sl<AssetsRemoteDataSource>()),
  );

  // Assets use cases
  sl.registerLazySingleton(() => WatchAssetsUseCase(sl<AssetsRepository>()));
  sl.registerLazySingleton(() => AddAssetUseCase(sl<AssetsRepository>()));
  sl.registerLazySingleton(() => DeleteAssetUseCase(sl<AssetsRepository>()));
  sl.registerLazySingleton(() => UpdateAssetUseCase(sl<AssetsRepository>()));

  // Nominees data layer
  sl.registerLazySingleton<NomineesRemoteDataSource>(
    () => NomineesRemoteDataSource(firestore: sl<FirebaseFirestore>()),
  );
  sl.registerLazySingleton<NomineesRepository>(
    () => NomineesRepositoryImpl(sl<NomineesRemoteDataSource>()),
  );

  // Nominees use cases
  sl.registerLazySingleton(() => WatchNomineesUseCase(sl<NomineesRepository>()));
  sl.registerLazySingleton(() => AddNomineeUseCase(sl<NomineesRepository>()));
  sl.registerLazySingleton(() => DeleteNomineeUseCase(sl<NomineesRepository>()));
  sl.registerLazySingleton(() => UpdateNomineeIdProofUseCase(sl<NomineesRepository>()));
  sl.registerLazySingleton(() => UpdateNomineeDeathCertificateUseCase(sl<NomineesRepository>()));

  // Nominee access (for nominee verification flow)
  sl.registerLazySingleton<NomineeAccessRemoteDataSource>(
    () => NomineeAccessRemoteDataSource(firestore: sl<FirebaseFirestore>()),
  );
  sl.registerLazySingleton<NomineeAccessRepository>(
    () => NomineeAccessRepositoryImpl(sl<NomineeAccessRemoteDataSource>()),
  );
}
