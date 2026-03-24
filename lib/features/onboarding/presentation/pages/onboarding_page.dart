import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trust_locker/core/common_widget/common_widget.dart';
import 'package:trust_locker/core/constants/app_colors.dart';
import 'package:trust_locker/core/di/service_locator.dart';
import 'package:trust_locker/core/storage/app_preferences.dart';
import '../models/onboarding_step.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _pageController = PageController();
  int _index = 0;

  final _steps = const [
    OnboardingStep(
      title: 'Secure Digital Vault',
      description: 'Store passwords, documents, and digital assets with bank-grade encryption.',
      art: OnboardingArt.lock,
    ),
    OnboardingStep(
      title: 'Trusted Access',
      description: 'Assign trusted contacts and control when and how access is shared.',
      art: OnboardingArt.key,
    ),
    OnboardingStep(
      title: 'Legacy Protection',
      description: 'Keep your family protected with encrypted inheritance and recovery options.',
      art: OnboardingArt.shield,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await sl<AppPreferences>().setHasSeenOnboarding(true);
    if (!mounted) return;
    context.go('/login');
  }

  void _next() {
    if (_index >= _steps.length - 1) {
      _finish();
      return;
    }
    _pageController.nextPage(duration: const Duration(milliseconds: 280), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    final step = _steps[_index];

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            children: [
              Row(
                children: [
                  const Text(
                    'LegacyVault',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.black),
                  ),
                  const Spacer(),
                  TextLink(
                    text: 'Skip',
                    textColor: AppColors.textSecondary,
                    onPressed: _finish,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xffEEF2F6),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Stack(
                    children: [
                      PageView.builder(
                        controller: _pageController,
                        itemCount: _steps.length,
                        onPageChanged: (i) => setState(() => _index = i),
                        itemBuilder: (_, i) => _OnboardingArt(art: _steps[i].art),
                      ),
                      Positioned(
                        bottom: 14,
                        left: 0,
                        right: 0,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            _steps.length,
                            (i) => AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: i == _index ? 16 : 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: i == _index ? AppColors.primary : AppColors.border,
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                step.title,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                step.description,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.4),
              ),
              const SizedBox(height: 22),
              PrimaryButton(
                text: _index == _steps.length - 1 ? 'Get Started' : 'Next →',
                onPressed: _next,
              ),
              const SizedBox(height: 10),
              Text(
                'Step ${_index + 1} of ${_steps.length}',
                style: TextStyle(fontSize: 12, color: AppColors.textLight),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingArt extends StatelessWidget {
  final OnboardingArt art;

  const _OnboardingArt({required this.art});

  @override
  Widget build(BuildContext context) {
    final icon = switch (art) {
      OnboardingArt.lock => Icons.lock_outline,
      OnboardingArt.key => Icons.key_outlined,
      OnboardingArt.shield => Icons.shield_outlined,
    };

    return Center(
      child: Icon(icon, size: 92, color: AppColors.primary.withValues(alpha: 0.85)),
    );
  }
}

