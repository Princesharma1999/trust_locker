import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/signup_page.dart';
import '../../features/auth/presentation/pages/phone_login_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/onboarding/presentation/pages/splash_page.dart';
import '../../features/home/presentation/vault_gate.dart';
import '../../features/assets/presentation/pages/add_asset_page.dart';
import '../../features/assets/presentation/pages/assets_list_page.dart';
import '../../features/assets/presentation/pages/asset_detail_page.dart';
import '../../features/assets/domain/entities/asset_entity.dart';
import '../../features/nominees/presentation/nominees_page.dart';
import '../../features/nominees/presentation/add_nominee_page.dart';
import '../../features/nominee_access/presentation/pages/nominee_request_access_page.dart';
import '../../features/nominee_access/presentation/pages/nominee_upload_death_cert_page.dart';
import '../../features/nominee_access/presentation/pages/nominee_verification_status_page.dart';

class AppRouter {

  static final router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupPage(),
      ),
      GoRoute(
        path: '/login-phone',
        builder: (context, state) => const PhoneLoginPage(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const VaultGate(),
      ),
      GoRoute(
        path: '/nominees',
        builder: (context, state) => const NomineesPage(),
      ),
      GoRoute(
        path: '/add-nominee',
        builder: (context, state) => const AddNomineePage(),
      ),
      GoRoute(
        path: '/nominee-request-access',
        builder: (context, state) => const NomineeRequestAccessPage(),
      ),
      GoRoute(
        path: '/nominee-upload-death-cert',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return NomineeUploadDeathCertPage(
            requestId: (extra['requestId'] ?? '') as String,
            nomineeId: (extra['nomineeId'] ?? '') as String,
          );
        },
      ),
      GoRoute(
        path: '/nominee-verification-status',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return NomineeVerificationStatusPage(
            requestId: (extra['requestId'] ?? '') as String,
            nomineeId: (extra['nomineeId'] ?? '') as String,
          );
        },
      ),
      GoRoute(
        path: '/add-asset',
        builder: (context, state) => const AddAssetPage(),
      ),
      GoRoute(
        path: '/edit-asset',
        builder: (context, state) {
          final asset = state.extra as AssetEntity;
          return AddAssetPage(initialAsset: asset);
        },
      ),
      GoRoute(
        path: '/assets',
        builder: (context, state) {
          final category = state.uri.queryParameters['category'] ?? 'all';
          return AssetsListPage(initialCategoryKey: category);
        },
      ),
      GoRoute(
        path: '/asset-detail',
        builder: (context, state) {
          final assetId = state.extra as String;
          return AssetDetailPage(assetId: assetId);
        },
      ),
    ],
  );

}
