import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:trust_locker/core/common_widget/common_widget.dart';
import 'package:trust_locker/core/constants/app_colors.dart';
import 'package:trust_locker/core/utils/validators.dart';
import 'package:trust_locker/features/auth/presentation/provider/auth_provider.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _formKey = GlobalKey<FormState>();

  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _submitted = false;
  bool _acceptedTerms = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _onCreateAccount() async {
    setState(() => _submitted = true);
    FocusScope.of(context).unfocus();

    final isFormValid = _formKey.currentState?.validate() ?? false;
    final isTermsValid = _acceptedTerms;
    if (!isFormValid || !isTermsValid) return;

    final provider = context.read<AuthProvider>();
    await provider.signupWithEmail(
          fullName: _fullNameController.text.trim(),
          phone: _phoneController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
    if (!mounted) return;
    if (provider.errorMessage != null) {
      AppToast.show(context, message: provider.errorMessage!, isError: true);
      return;
    }
    if (provider.currentUser != null) {
      AppToast.show(context, message: 'Account created successfully');
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            children: [
              TopBackTitleBar(
                title: 'Sign Up',
                onBack: () => context.pop(),
              ),
              Center(
                child: RoundedContainerCard(
                  child: Form(
                    key: _formKey,
                    autovalidateMode: _submitted ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const AppHeader(
                          icon: Icons.shield_outlined,
                          title: 'Join TrustLocker',
                          tagline:
                              'Secure your digital legacy and protect your family’s future with encrypted vaults.',
                        ),
                        const SizedBox(height: 22),
                        CustomTextField(
                          controller: _fullNameController,
                          label: 'Full Name',
                          placeholder: 'John Doe',
                          leadingIcon: Icons.person_outline,
                          textInputAction: TextInputAction.next,
                          validator: (v) => Validators.required(v, fieldName: 'Full name'),
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          controller: _emailController,
                          label: 'Email Address',
                          placeholder: 'email@example.com',
                          leadingIcon: Icons.mail_outline,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          validator: Validators.email,
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          controller: _phoneController,
                          label: 'Phone Number',
                          placeholder: '+1 (555) 000-0000',
                          leadingIcon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.telephoneNumber],
                          validator: Validators.phone,
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          controller: _passwordController,
                          label: 'Password',
                          placeholder: '••••••••',
                          leadingIcon: Icons.lock_outline,
                          obscureText: true,
                          showPasswordToggle: true,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.newPassword],
                          validator: Validators.password,
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          controller: _confirmPasswordController,
                          label: 'Confirm Password',
                          placeholder: '••••••••',
                          leadingIcon: Icons.lock_outline,
                          obscureText: true,
                          showPasswordToggle: true,
                          textInputAction: TextInputAction.done,
                          validator: (v) => Validators.confirmPassword(v, _passwordController.text),
                          onFieldSubmitted: (_) => _onCreateAccount(),
                        ),
                        const SizedBox(height: 14),
                        TermsCheckbox(
                          value: _acceptedTerms,
                          showError: _submitted && !_acceptedTerms,
                          onChanged: (v) => setState(() => _acceptedTerms = v ?? false),
                          onTermsTap: () {
                            // TODO: open Terms
                          },
                          onPrivacyTap: () {
                            // TODO: open Privacy Policy
                          },
                        ),
                        const SizedBox(height: 18),
                        Consumer<AuthProvider>(
                          builder: (_, provider, __) => PrimaryButton(
                            text: 'Create Account →',
                            isLoading: provider.isLoading,
                            onPressed: _onCreateAccount,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Already have a TrustLocker account? ',
                              style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                            ),
                            TextLink(
                              text: 'Log In',
                              textColor: AppColors.textPrimary,
                              onPressed: () => context.pop(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        const SecurityInfoBanner(
                          icon: Icons.shield_outlined,
                          title: 'Bank-Grade Encryption',
                          subtitle:
                              'Your data is encrypted with AES-256 before it ever leaves your device.',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
