import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:trust_locker/core/common_widget/common_widget.dart';
import 'package:trust_locker/core/constants/app_colors.dart';
import 'package:trust_locker/core/utils/validators.dart';
import '../provider/phone_auth_provider.dart';

class PhoneLoginPage extends StatefulWidget {
  const PhoneLoginPage({super.key});

  @override
  State<PhoneLoginPage> createState() => _PhoneLoginPageState();
}

class _PhoneLoginPageState extends State<PhoneLoginPage> {
  final _phoneController = TextEditingController();
  final _codeController = TextEditingController();

  final _phoneKey = GlobalKey<FormState>();
  final _codeKey = GlobalKey<FormState>();

  bool _submittedPhone = false;
  bool _submittedCode = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    setState(() => _submittedPhone = true);
    if (!(_phoneKey.currentState?.validate() ?? false)) return;
    await context.read<PhoneAuthProvider>().sendCode(_phoneController.text.trim());
  }

  Future<void> _verifyCode() async {
    setState(() => _submittedCode = true);
    if (!(_codeKey.currentState?.validate() ?? false)) return;
    await context.read<PhoneAuthProvider>().verifyCode(_codeController.text.trim());
    if (!mounted) return;
    if (context.read<PhoneAuthProvider>().user != null) {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PhoneAuthProvider>();

    return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            elevation: 0,
            backgroundColor: Colors.transparent,
            foregroundColor: AppColors.textPrimary,
            title: const Text('Sign in with Phone'),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: RoundedContainerCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppHeader(
                    icon: Icons.phone_iphone_outlined,
                    title: 'Phone Sign In',
                    tagline: 'Use a one-time code to access your vault.',
                  ),
                  const SizedBox(height: 24),
                  Form(
                    key: _phoneKey,
                    autovalidateMode: _submittedPhone
                        ? AutovalidateMode.onUserInteraction
                        : AutovalidateMode.disabled,
                    child: CustomTextField(
                      controller: _phoneController,
                      label: 'Phone Number',
                      placeholder: '+1 555 000 0000',
                      leadingIcon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.done,
                      validator: Validators.phone,
                    ),
                  ),
                  const SizedBox(height: 18),
                  PrimaryButton(
                    text: 'Send Code',
                    isLoading: p.isSendingCode,
                    onPressed: _sendCode,
                  ),
                  const SizedBox(height: 24),
                  if (p.verificationId != null) ...[
                    const HorizontalDividerWithText(text: 'ENTER CODE'),
                    const SizedBox(height: 16),
                    Form(
                      key: _codeKey,
                      autovalidateMode: _submittedCode
                          ? AutovalidateMode.onUserInteraction
                          : AutovalidateMode.disabled,
                      child: CustomTextField(
                        controller: _codeController,
                        label: 'Verification Code',
                        placeholder: '6-digit code',
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        validator: (v) => (v == null || v.trim().length < 6)
                            ? 'Enter the 6-digit code'
                            : null,
                      ),
                    ),
                    const SizedBox(height: 18),
                    PrimaryButton(
                      text: 'Verify & Continue',
                      isLoading: p.isVerifying,
                      onPressed: _verifyCode,
                    ),
                  ],
                  if (p.error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      p.error!,
                      style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
  }
}

