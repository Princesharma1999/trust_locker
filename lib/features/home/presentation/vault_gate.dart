import 'package:flutter/material.dart';
import 'package:trust_locker/core/crypto/vault_key_holder.dart';
import 'package:trust_locker/core/di/service_locator.dart';
import 'package:trust_locker/core/storage/app_preferences.dart';
import 'package:trust_locker/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:trust_locker/features/home/presentation/home_shell_page.dart';
import 'package:trust_locker/features/vault/presentation/pages/enter_vault_page.dart';
import 'package:trust_locker/features/vault/presentation/pages/set_vault_page.dart';

/// After login: if no vault → set PIN; if vault → enter PIN; if unlocked → dashboard.
class VaultGate extends StatefulWidget {
  const VaultGate({super.key});

  @override
  State<VaultGate> createState() => _VaultGateState();
}

class _VaultGateState extends State<VaultGate> {
  bool _loading = true;
  Map<String, String>? _vaultInfo;
  String _uid = '';

  @override
  void initState() {
    super.initState();
    _checkVault();
  }

  Future<void> _checkVault() async {
    final data = sl<AppPreferences>().getUserData();
    final uid = (data?['id'] ?? '') as String;
    if (uid.isEmpty) {
      setState(() => _loading = false);
      return;
    }
    try {
      final info = await sl<AuthRemoteDataSource>().getVaultInfo(uid);
      if (!mounted) return;
      setState(() {
        _uid = uid;
        _vaultInfo = info;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _onUnlocked() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_uid.isEmpty) {
      return const SizedBox.shrink();
    }
    if (VaultKeyHolder.isUnlocked) {
      return const HomeShellPage();
    }
    if (_vaultInfo == null) {
      return SetVaultPage(uid: _uid, onSuccess: _onUnlocked);
    }
    return EnterVaultPage(
      vaultSaltBase64: _vaultInfo!['vaultSalt']!,
      vaultKeyFingerprint: _vaultInfo!['vaultKeyFingerprint'] ?? '',
      onSuccess: _onUnlocked,
    );
  }
}
