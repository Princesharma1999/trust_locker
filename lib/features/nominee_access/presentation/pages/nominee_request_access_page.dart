import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:trust_locker/core/common_widget/common_widget.dart';
import 'package:trust_locker/core/constants/app_colors.dart';
import 'package:trust_locker/features/nominee_access/presentation/provider/nominee_access_provider.dart';

/// Nominee access request - deceased email, nominee email, OTP. Entry from login or vault PIN.
class NomineeRequestAccessPage extends StatefulWidget {
  const NomineeRequestAccessPage({super.key});

  @override
  State<NomineeRequestAccessPage> createState() => _NomineeRequestAccessPageState();
}

class _NomineeRequestAccessPageState extends State<NomineeRequestAccessPage> {
  final _formKey = GlobalKey<FormState>();
  final _deceasedEmail = TextEditingController();
  final _nomineeEmail = TextEditingController();
  final _otpControllers = List.generate(6, (_) => TextEditingController());
  final _otpFocusNodes = List.generate(6, (_) => FocusNode());
  bool _submitted = false;
  String? _requestId; // Set when OTP sent

  @override
  void dispose() {
    _deceasedEmail.dispose();
    _nomineeEmail.dispose();
    for (final c in _otpControllers) c.dispose();
    for (final n in _otpFocusNodes) n.dispose();
    super.dispose();
  }

  String get _otpCode => _otpControllers.map((c) => c.text).join();

  Future<void> _onSendOtp() async {
    setState(() => _submitted = true);
    if (_deceasedEmail.text.trim().isEmpty || _nomineeEmail.text.trim().isEmpty) {
      AppToast.show(context, message: 'Enter both emails', isError: true);
      return;
    }
    final provider = context.read<NomineeAccessProvider>();
    final result = await provider.requestAccess(
      deceasedEmail: _deceasedEmail.text.trim(),
      nomineeEmail: _nomineeEmail.text.trim(),
    );
    if (!mounted) return;
    if (result == null) {
      AppToast.show(context, message: 'No matching nominee found. Check emails and try again.', isError: true);
      return;
    }
    AppToast.show(context, message: 'Verification code sent to your email');
    // Dev: show OTP in dialog for testing (production: remove or gate behind kDebugMode)
    if (result.otp.isNotEmpty) {
      setState(() => _requestId = result.requestId);
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Verification Code'),
          content: Text('Use this code: ${result.otp}\n\n(In production, this is sent via email.)'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
    _otpFocusNodes.first.requestFocus();
  }

  Future<void> _onVerify() async {
    final code = _otpCode;
    if (code.length != 6) {
      AppToast.show(context, message: 'Enter the 6-digit code', isError: true);
      return;
    }
    final provider = context.read<NomineeAccessProvider>();
    if (_requestId == null) {
      AppToast.show(context, message: 'Request OTP first', isError: true);
      return;
    }
    final ok = await provider.verifyOtp(requestId: _requestId!, code: code);
    if (!mounted) return;
    if (!ok) {
      AppToast.show(context, message: 'Invalid or expired code', isError: true);
      return;
    }
    final req = await provider.getRequest(_requestId!);
    if (!mounted) return;
    if (req == null) return;
    final nominee = await provider.getNominee(req.nomineeId);
    if (!mounted) return;
    if (nominee == null) return;
    if (nominee.requiresDeathCertificate && !nominee.canAccessInfo) {
      context.push('/nominee-upload-death-cert', extra: {'requestId': req.id, 'nomineeId': req.nomineeId});
    } else {
      context.push('/nominee-verification-status', extra: {'requestId': req.id, 'nomineeId': req.nomineeId});
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NomineeAccessProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => context.pop(),
        ),
        title: Row(
          children: [
            Icon(Icons.shield_outlined, color: AppColors.primary, size: 22),
            const SizedBox(width: 8),
            const Text('TrustLocker', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Nominee: Request Access',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 20),
              Icon(Icons.assignment_outlined, size: 64, color: AppColors.primary),
              const SizedBox(height: 16),
              Text(
                'Nominee Access Request',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                'This is a secure process to request access to a deceased user\'s vault. Please provide the required credentials.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.3),
              ),
              const SizedBox(height: 28),
              CustomTextField(
                controller: _deceasedEmail,
                label: 'Deceased user\'s Email',
                placeholder: 'e.g. user@vault.com',
                leadingIcon: Icons.person_outline,
                keyboardType: TextInputType.emailAddress,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _nomineeEmail,
                label: 'Nominee\'s Email Address',
                placeholder: 'your@email.com',
                leadingIcon: Icons.shield_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              Padding(
                padding: const EdgeInsets.only(top: 4, left: 4),
                child: Text(
                  'Must match the nominee email registered in the vault.',
                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                'Verification Code',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var i = 0; i < 6; i++)
                    SizedBox(
                      width: 42,
                      child: TextField(
                        controller: _otpControllers[i],
                        focusNode: _otpFocusNodes[i],
                        keyboardType: TextInputType.number,
                        maxLength: 1,
                        textAlign: TextAlign.center,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        onChanged: (v) {
                          if (v.isNotEmpty && i < 5) _otpFocusNodes[i + 1].requestFocus();
                          if (v.isEmpty && i > 0) _otpFocusNodes[i - 1].requestFocus();
                        },
                        decoration: InputDecoration(
                          counterText: '',
                          contentPadding: const EdgeInsets.symmetric(vertical: 12),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                  TextButton(
                    onPressed: provider.isLoading ? null : _onSendOtp,
                    child: Text(provider.isLoading ? '…' : 'SEND OTP'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFCD34D)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.warning_amber_rounded, color: const Color(0xFFD97706), size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Accessing a vault is a legal process. All requests are logged and monitored. Misuse may result in permanent lockout.',
                        style: TextStyle(fontSize: 12, color: AppColors.textPrimary, height: 1.3),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                text: 'Verify and Proceed →',
                isLoading: provider.isLoading,
                onPressed: _onVerify,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
