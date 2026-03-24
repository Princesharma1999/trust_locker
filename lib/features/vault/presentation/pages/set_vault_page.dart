import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:trust_locker/core/common_widget/common_widget.dart';
import 'package:trust_locker/core/constants/app_colors.dart';
import 'package:trust_locker/core/crypto/vault_crypto.dart';
import 'package:trust_locker/core/crypto/vault_key_holder.dart';
import 'package:trust_locker/core/di/service_locator.dart';
import 'package:trust_locker/features/auth/data/datasources/auth_remote_datasource.dart';

/// Set vault PIN for the first time. Key derived from PIN; only user can decrypt assets.
class SetVaultPage extends StatefulWidget {
  final String uid;
  final VoidCallback onSuccess;

  const SetVaultPage({super.key, required this.uid, required this.onSuccess});

  @override
  State<SetVaultPage> createState() => _SetVaultPageState();
}

class _SetVaultPageState extends State<SetVaultPage> {
  final _pinController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _loading = false;
  bool _obscurePin = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _pinController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _onSubmit() async {
    final pin = _pinController.text.trim();
    final confirm = _confirmController.text.trim();
    if (pin.length < 4 || pin.length > 8) {
      AppToast.show(context, message: 'PIN must be 4–8 digits', isError: true);
      return;
    }
    if (pin != confirm) {
      AppToast.show(context, message: 'PINs do not match', isError: true);
      return;
    }
    setState(() => _loading = true);
    try {
      final salt = VaultCrypto.generateSalt();
      final key = VaultCrypto.deriveKey(pin, salt);
      final fingerprint = VaultCrypto.keyFingerprint(key);
      await sl<AuthRemoteDataSource>().saveVaultSetup(
        uid: widget.uid,
        saltBase64: base64Url.encode(salt),
        keyFingerprint: fingerprint,
      );
      VaultKeyHolder.setKey(key);
      if (!mounted) return;
      widget.onSuccess();
    } catch (e) {
      if (mounted) AppToast.show(context, message: 'Failed to set vault', isError: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 48),
              Icon(Icons.lock_outline, size: 56, color: AppColors.primary),
              const SizedBox(height: 16),
              Text(
                'Set Vault PIN',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                'Your assets are encrypted. Only you can see them.\nChoose a 4–8 digit PIN. You’ll need it each time you open the app.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 32),
              TextField(
                controller: _pinController,
                obscureText: _obscurePin,
                keyboardType: TextInputType.number,
                maxLength: 8,
                decoration: InputDecoration(
                  labelText: 'Vault PIN',
                  hintText: '••••',
                  suffixIcon: IconButton(
                    icon: Icon(_obscurePin ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _obscurePin = !_obscurePin),
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _confirmController,
                obscureText: _obscureConfirm,
                keyboardType: TextInputType.number,
                maxLength: 8,
                decoration: InputDecoration(
                  labelText: 'Confirm PIN',
                  hintText: '••••',
                  suffixIcon: IconButton(
                    icon: Icon(_obscureConfirm ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                text: 'Secure my vault',
                isLoading: _loading,
                onPressed: _onSubmit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
