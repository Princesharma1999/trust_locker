import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trust_locker/core/common_widget/common_widget.dart';
import 'package:trust_locker/core/constants/app_colors.dart';
import 'package:trust_locker/core/crypto/vault_crypto.dart';
import 'package:trust_locker/core/crypto/vault_key_holder.dart';

/// Enter vault PIN to unlock. Key derived client-side; only user can decrypt.
class EnterVaultPage extends StatefulWidget {
  final String vaultSaltBase64;
  final String vaultKeyFingerprint;
  final VoidCallback onSuccess;

  const EnterVaultPage({
    super.key,
    required this.vaultSaltBase64,
    required this.vaultKeyFingerprint,
    required this.onSuccess,
  });

  @override
  State<EnterVaultPage> createState() => _EnterVaultPageState();
}

class _EnterVaultPageState extends State<EnterVaultPage> {
  final _pinController = TextEditingController();
  bool _loading = false;
  bool _obscurePin = true;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _onSubmit() async {
    final pin = _pinController.text.trim();
    if (pin.length < 4) {
      AppToast.show(context, message: 'Enter your vault PIN', isError: true);
      return;
    }
    setState(() => _loading = true);
    try {
      final salt = Uint8List.fromList(base64Url.decode(widget.vaultSaltBase64));
      final key = VaultCrypto.deriveKey(pin, salt);
      final fingerprint = VaultCrypto.keyFingerprint(key);
      if (fingerprint != widget.vaultKeyFingerprint) {
        if (mounted) AppToast.show(context, message: 'Wrong PIN', isError: true);
        setState(() => _loading = false);
        return;
      }
      VaultKeyHolder.setKey(key);
      if (!mounted) return;
      widget.onSuccess();
    } catch (e) {
      if (mounted) AppToast.show(context, message: 'Wrong PIN', isError: true);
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
                'Enter Vault PIN',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                'Your data is encrypted. Enter your PIN to unlock.',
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
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => context.push('/nominee-request-access'),
                child: Text(
                  'Accessing as nominee? Request access',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.link,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                text: 'Unlock',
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
