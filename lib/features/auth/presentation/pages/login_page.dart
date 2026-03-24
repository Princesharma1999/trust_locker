import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:trust_locker/core/common_widget/common_widget.dart';
import 'package:trust_locker/core/constants/app_colors.dart';
import 'package:trust_locker/core/utils/validators.dart';
import 'package:trust_locker/features/auth/presentation/provider/auth_provider.dart';

/// Login screen – centered card, email/password, Sign In, social sign-in, Create Account link.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _submitted = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _onSignIn() async {
    setState(() => _submitted = true);
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final provider = context.read<AuthProvider>();
    await provider.loginWithEmail(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
    if (!mounted) return;
    if (provider.errorMessage != null) {
      AppToast.show(context, message: provider.errorMessage!, isError: true);
      return;
    }
    if (provider.currentUser != null) {
      AppToast.show(context, message: 'Signed in successfully');
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            children: [
              Center(
                child: RoundedContainerCard(
                  child: Form(
                    key: _formKey,
                    autovalidateMode: _submitted ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const AppHeader(
                          icon: Icons.lock_outline,
                          title: 'TrustLocker',
                          tagline: 'Secure access to your legacy assets',
                        ),
                        const SizedBox(height: 28),
                        CustomTextField(
                          controller: _emailController,
                          label: 'Email Address',
                          placeholder: 'name@example.com',
                          leadingIcon: Icons.mail_outline,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          validator: Validators.email,
                        ),
                        const SizedBox(height: 20),
                        CustomTextField(
                          controller: _passwordController,
                          label: 'Password',
                          placeholder: 'Enter your password',
                          leadingIcon: Icons.key_outlined,
                          obscureText: true,
                          showPasswordToggle: true,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.password],
                          validator: Validators.password,
                          onFieldSubmitted: (_) => _onSignIn(),
                          labelTrailing: TextLink(
                            textColor: AppColors.textPrimary,
                            text: 'Forgot Password?',
                            onPressed: () {
                              // TODO: Forgot password flow
                            },
                          ),
                        ),
                        const SizedBox(height: 24),
                        Consumer<AuthProvider>(
                          builder: (_, provider, __) => PrimaryButton(
                            text: 'Sign In',
                            isLoading: provider.isLoading,
                            onPressed: _onSignIn,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: TextLink(
                            text: 'Nominee? Request access to deceased account',
                            textColor: AppColors.textSecondary,
                            onPressed: () => context.push('/nominee-request-access'),
                          ),
                        ),
                        const SizedBox(height: 24),
                        const HorizontalDividerWithText(text: 'OR CONTINUE WITH'),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: SocialSignInButton(
                                icon: googleIcon,
                                label: 'Google',
                                onPressed: () {
                                  // TODO: Google sign-in
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: SocialSignInButton(
                                icon: appleIcon,
                                label: 'Apple',
                                onPressed: () {
                                  // TODO: Apple sign-in
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Don't have an account? ",
                              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                            ),
                            TextLink(
                              text: 'Create Account',
                              textColor: AppColors.textPrimary,
                              onPressed: () => context.push('/signup'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextLink(
                    text: 'Privacy Policy',
                    onPressed: () {},
                    textColor: AppColors.textLight,
                  ),
                  const SizedBox(width: 16),
                  TextLink(
                    text: 'Terms of Service',
                    onPressed: () {},
                    textColor: AppColors.textLight,
                  ),
                  const SizedBox(width: 16),
                  TextLink(
                    text: 'Help Center',
                    onPressed: () {},
                    textColor: AppColors.textLight,
                  ),
                ],
              ),

            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildFooter(),
    );
  }

  Widget _buildFooter() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            const SizedBox(height: 8),
            Text(
              '© 2024 TrustLocker. Military-grade encryption for your digital inheritance.',
              style: TextStyle(fontSize: 11, color: AppColors.textLight),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
