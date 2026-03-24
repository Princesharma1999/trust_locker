import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/router/app_router.dart';
import 'core/di/service_locator.dart';
import 'features/auth/presentation/provider/auth_provider.dart';
import 'features/auth/presentation/provider/phone_auth_provider.dart';
import 'features/auth/domain/usecases/login_usecase.dart';
import 'features/auth/domain/usecases/signup_usecase.dart';
import 'core/storage/app_preferences.dart';
import 'features/assets/presentation/provider/assets_provider.dart';
import 'features/assets/domain/usecases/add_asset_usecase.dart';
import 'features/assets/domain/usecases/watch_assets_usecase.dart';
import 'features/assets/domain/usecases/delete_asset_usecase.dart';
import 'features/assets/domain/usecases/update_asset_usecase.dart';
import 'features/nominees/presentation/provider/nominees_provider.dart';
import 'features/nominees/domain/usecases/watch_nominees_usecase.dart';
import 'features/nominees/domain/usecases/add_nominee_usecase.dart';
import 'features/nominees/domain/usecases/delete_nominee_usecase.dart';
import 'features/nominees/domain/usecases/update_nominee_id_proof_usecase.dart';
import 'features/nominees/domain/usecases/update_nominee_death_certificate_usecase.dart';
import 'features/nominee_access/presentation/provider/nominee_access_provider.dart';
import 'features/nominee_access/domain/repositories/nominee_access_repository.dart';
import 'features/nominees/domain/repositories/nominees_repository.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(
            loginUseCase: sl<LoginUseCase>(),
            signupUseCase: sl<SignupUseCase>(),
            appPreferences: sl<AppPreferences>(),
          ),
        ),
        ChangeNotifierProvider(create: (_) => PhoneAuthProvider()),
        ChangeNotifierProvider(
          create: (_) => AssetsProvider(
            watchAssetsUseCase: sl<WatchAssetsUseCase>(),
            addAssetUseCase: sl<AddAssetUseCase>(),
            deleteAssetUseCase: sl<DeleteAssetUseCase>(),
            updateAssetUseCase: sl<UpdateAssetUseCase>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => NomineesProvider(
            watchUseCase: sl<WatchNomineesUseCase>(),
            addUseCase: sl<AddNomineeUseCase>(),
            deleteUseCase: sl<DeleteNomineeUseCase>(),
            updateIdProofUseCase: sl<UpdateNomineeIdProofUseCase>(),
            updateDeathCertUseCase: sl<UpdateNomineeDeathCertificateUseCase>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => NomineeAccessProvider(
            accessRepo: sl<NomineeAccessRepository>(),
            nomineesRepo: sl<NomineesRepository>(),
          ),
        ),
      ],
      child: MaterialApp.router(
        routerConfig: AppRouter.router,
      ),
    );
  }
}
