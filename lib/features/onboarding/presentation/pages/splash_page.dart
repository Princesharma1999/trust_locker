import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trust_locker/core/di/service_locator.dart';
import 'package:trust_locker/core/storage/app_preferences.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _goNext();
  }

  Future<void> _goNext() async {
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;

    final prefs = sl<AppPreferences>();
    final userData = prefs.getUserData();
    if (userData != null) {
      context.go('/home');
      return;
    }
    final hasSeen = prefs.hasSeenOnboarding();
    context.go(hasSeen ? '/login' : '/onboarding');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xff0F2E62), Color(0xff1A3E72)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(),
              Column(
                children: [
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
                    ),
                    child: const Icon(Icons.shield_outlined, color: Colors.white, size: 38),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'TrustLocker',
                    style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Secure Your Digital Life.\nProtect Your Legacy.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.white.withValues(alpha: 0.85),
                      height: 1.3,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Column(
                children: [
                  Text(
                    'SECURE • PRIVATE • ENCRYPTED',
                    style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 1.6,
                      color: Colors.white.withValues(alpha: 0.65),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.lock_outline, size: 14, color: Colors.white.withValues(alpha: 0.7)),
                      const SizedBox(width: 8),
                      Text(
                        'BANK-GRADE 256-BIT ENCRYPTION',
                        style: TextStyle(
                          fontSize: 10.5,
                          letterSpacing: 0.8,
                          color: Colors.white.withValues(alpha: 0.7),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 26),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

