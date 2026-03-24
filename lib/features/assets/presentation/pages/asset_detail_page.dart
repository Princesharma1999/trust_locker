import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:trust_locker/core/common_widget/app_toast.dart';
import 'package:trust_locker/features/assets/presentation/provider/assets_provider.dart';
import 'package:trust_locker/core/constants/app_colors.dart';
import 'package:trust_locker/features/assets/domain/entities/asset_entity.dart';

class AssetDetailPage extends StatelessWidget {
  final String assetId;

  const AssetDetailPage({super.key, required this.assetId});

  AssetEntity? _findAsset(BuildContext context) {
    final assets = context.watch<AssetsProvider>().assets;
    try {
      return assets.firstWhere((a) => a.id == assetId);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final asset = _findAsset(context);
    if (asset == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
            onPressed: () => context.pop(),
          ),
        ),
        body: const Center(child: Text('Loading asset...')),
      );
    }
    final category = asset.category.toLowerCase();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => context.pop(),
        ),
        title: Text(
          asset.title,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, size: 20),
            onPressed: () => context.push('/edit-asset', extra: asset),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _HeaderCard(asset: asset),
            const SizedBox(height: 16),
            if (category == 'password') _PasswordSection(asset: asset),
            if (category == 'document') _DocumentSection(asset: asset),
            if (category == 'asset') _AssetSection(asset: asset),
            if (category == 'message') _MessageSection(asset: asset),
            if (!['password', 'document', 'asset', 'message'].contains(category))
              _GenericSection(asset: asset),
          ],
        ),
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  final AssetEntity asset;

  const _HeaderCard({required this.asset});

  IconData _iconFor(String category) {
    final c = category.toLowerCase();
    if (c == 'password') return Icons.vpn_key_outlined;
    if (c == 'document') return Icons.description_outlined;
    if (c == 'asset') return Icons.account_balance_wallet_outlined;
    if (c == 'message') return Icons.mail_outline;
    return Icons.lock_outline;
  }

  Color _iconColor(String category) {
    final c = category.toLowerCase();
    if (c == 'password') return const Color(0xff2563EB);
    if (c == 'document') return const Color(0xffF97316);
    if (c == 'asset') return const Color(0xff22C55E);
    if (c == 'message') return const Color(0xffA855F7);
    return AppColors.primary;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _iconColor(asset.category).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              _iconFor(asset.category),
              color: _iconColor(asset.category),
              size: 26,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  asset.title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  asset.usernameOrEmail?.isNotEmpty == true
                      ? asset.usernameOrEmail!
                      : (asset.websiteUrl?.isNotEmpty == true
                          ? asset.websiteUrl!
                          : asset.category),
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PasswordSection extends StatefulWidget {
  final AssetEntity asset;

  const _PasswordSection({required this.asset});

  @override
  State<_PasswordSection> createState() => _PasswordSectionState();
}

class _PasswordSectionState extends State<_PasswordSection> {
  bool _obscure = true;

  Future<void> _confirmDelete(BuildContext context, AssetEntity asset) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Asset'),
        content: const Text('Are you sure you want to delete this asset? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final provider = context.read<AssetsProvider>();
    final ok = await provider.deleteAsset(asset.id);
    if (!mounted) return;
    if (!ok) {
      AppToast.show(
        context,
        message: provider.errorMessage ?? 'Failed to delete asset',
        isError: true,
      );
      return;
    }
    AppToast.show(context, message: 'Asset deleted');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.asset;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _LabelCard(
          title: 'Password',
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      a.password?.isNotEmpty == true
                          ? (_obscure ? '••••••••••' : a.password!)
                          : 'Not set',
                      style: TextStyle(
                        fontSize: 16,
                        letterSpacing: _obscure ? 2 : 0.2,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      _obscure ? Icons.visibility_off : Icons.visibility,
                      size: 18,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy, size: 18),
                    onPressed: a.password?.isNotEmpty == true
                        ? () async {
                            await Clipboard.setData(
                              ClipboardData(text: a.password!),
                            );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Password copied')),
                              );
                            }
                          }
                        : null,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xffDCFCE7),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const Icon(Icons.check_circle, color: Color(0xff16A34A), size: 18),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Password Strength: Strong',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xff166534),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Updated recently',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _LabelCard(
          title: 'Website',
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    a.websiteUrl?.isNotEmpty == true ? a.websiteUrl! : 'Not set',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: null, // hook up to launch URL later
                  icon: const Icon(Icons.open_in_new, size: 16),
                  label: const Text('Launch'),
                ),
              ],
            ),
          ],
        ),
        if (a.notes?.isNotEmpty == true) ...[
          const SizedBox(height: 16),
          _LabelCard(
            title: 'Notes',
            children: [
              Text(
                a.notes!,
                style: TextStyle(fontSize: 13, color: AppColors.textPrimary),
              ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xffFEF2F2),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xffFCA5A5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Danger Zone',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xffB91C1C),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Deleting this asset is permanent and cannot be undone.',
                style: TextStyle(fontSize: 11.5, color: Color(0xff7F1D1D)),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 42,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xffDC2626),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () => _confirmDelete(context, a),
                  child: const Text(
                    'Delete Asset',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DocumentSection extends StatelessWidget {
  final AssetEntity asset;

  const _DocumentSection({required this.asset});

  Future<void> _downloadDocument(BuildContext context, Map<String, dynamic> doc) async {
    try {
      final rawData = doc['data'];
      if (rawData is! String || rawData.isEmpty) {
        // ignore: avoid_print
        print('Download failed: no data field on document $doc');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Download not available for this document.')),
        );
        return;
      }

      // Decode base64 bytes
      final bytes = base64.decode(rawData);
      // ignore: avoid_print
      print('Decoded document bytes: ${bytes.length}');

      // Use an app-specific folder under system temp. This folder is created
      // once and reused, so files stay available across app runs unless the
      // OS cleans temp storage.
      final dir = Directory('${Directory.systemTemp.path}/trust_locker_docs');
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }

      // Sanitize file name
      var name = (doc['name'] as String?)?.trim();
      if (name == null || name.isEmpty) {
        name = 'document_${DateTime.now().millisecondsSinceEpoch}.bin';
      }
      name = name.replaceAll(RegExp(r'[\\\\/:*?\"<>|]'), '_');

      final file = File('${dir.path}/$name');
      await file.writeAsBytes(bytes);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Document saved to ${file.path}')),
        );
      }
    } catch (e) {
      // ignore: avoid_print
      print('Download exception: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to download document: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final docs = asset.documents ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _LabelCard(
          title: 'Document',
          children: [
            _KeyValueRow('Type', 'Secure document'),
            const SizedBox(height: 8),
            _KeyValueRow('Files attached', docs.isEmpty ? '0' : '${docs.length} file(s)'),
          ],
        ),
        if (docs.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Attached files',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                ...docs.map((d) {
                  final map = Map<String, dynamic>.from(d);
                  final name = (map['name'] ?? '') as String? ?? '';
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    leading: const Icon(Icons.insert_drive_file, size: 18),
                    title: Text(
                      name.isEmpty ? 'Document' : name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.download_rounded, size: 18),
                    onTap: () => _downloadDocument(context, map),
                  );
                }),
              ],
            ),
          ),
        ],
        if (asset.notes?.isNotEmpty == true) ...[
          const SizedBox(height: 16),
          _LabelCard(
            title: 'Notes',
            children: [
              Text(
                asset.notes!,
                style: TextStyle(fontSize: 13, color: AppColors.textPrimary),
              ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xffFEF2F2),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xffFCA5A5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Danger Zone',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xffB91C1C),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Deleting this asset is permanent and cannot be undone.',
                style: TextStyle(fontSize: 11.5, color: Color(0xff7F1D1D)),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 42,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xffDC2626),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Delete Asset'),
                        content: const Text(
                            'Are you sure you want to delete this asset? This cannot be undone.'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(false),
                            child: const Text('Cancel'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.of(ctx).pop(true),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    );
                    if (confirmed != true) return;

                    final provider = context.read<AssetsProvider>();
                    final ok = await provider.deleteAsset(this.asset.id);
                    if (!context.mounted) return;
                    if (!ok) {
                      AppToast.show(
                        context,
                        message: provider.errorMessage ?? 'Failed to delete asset',
                        isError: true,
                      );
                      return;
                    }
                    AppToast.show(context, message: 'Asset deleted');
                    context.pop();
                  },
                  child: const Text(
                    'Delete Asset',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AssetSection extends StatelessWidget {
  final AssetEntity asset;

  const _AssetSection({required this.asset});

  @override
  Widget build(BuildContext context) {
    final institution = asset.websiteUrl?.isNotEmpty == true ? asset.websiteUrl! : 'Asset Account';
    final accountNumber = asset.usernameOrEmail ?? '';
    final last4 = accountNumber.length >= 4 ? accountNumber.substring(accountNumber.length - 4) : accountNumber;
    final masked =
        accountNumber.isNotEmpty ? '•••• ${last4.isNotEmpty ? last4 : '----'}' : 'Not set';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xff0F172A),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.account_balance, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      institution,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Checking / Asset Account',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xffDCFCE7),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'ACTIVE',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Color(0xff166534),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _LabelCard(
          title: 'Account information',
          children: [
            _KeyValueRow('Account number', masked),
            const SizedBox(height: 8),
            _KeyValueRow('Holding / Value', asset.password ?? '—'),
          ],
        ),
        if (asset.notes?.isNotEmpty == true) ...[
          const SizedBox(height: 16),
          _LabelCard(
            title: 'Notes',
            children: [
              Text(
                asset.notes!,
                style: TextStyle(fontSize: 13, color: AppColors.textPrimary),
              ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xffFEF2F2),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xffFCA5A5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Danger Zone',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xffB91C1C),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Deleting this asset is permanent and cannot be undone.',
                style: TextStyle(fontSize: 11.5, color: Color(0xff7F1D1D)),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 42,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xffDC2626),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Delete Asset'),
                        content: const Text(
                            'Are you sure you want to delete this asset? This cannot be undone.'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(false),
                            child: const Text('Cancel'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.of(ctx).pop(true),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    );
                    if (confirmed != true) return;

                    final provider = context.read<AssetsProvider>();
                    final ok = await provider.deleteAsset(this.asset.id);
                    if (!context.mounted) return;
                    if (!ok) {
                      AppToast.show(
                        context,
                        message: provider.errorMessage ?? 'Failed to delete asset',
                        isError: true,
                      );
                      return;
                    }
                    AppToast.show(context, message: 'Asset deleted');
                    context.pop();
                  },
                  child: const Text(
                    'Delete Asset',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MessageSection extends StatelessWidget {
  final AssetEntity asset;

  const _MessageSection({required this.asset});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _LabelCard(
          title: 'Recipient',
          children: [
            _KeyValueRow('Name', asset.usernameOrEmail ?? '—'),
            const SizedBox(height: 8),
            _KeyValueRow('Contact', asset.websiteUrl ?? '—'),
          ],
        ),
        if (asset.notes?.isNotEmpty == true) ...[
          const SizedBox(height: 16),
          _LabelCard(
            title: 'Message',
            children: [
              Text(
                asset.notes!,
                style: TextStyle(fontSize: 13, color: AppColors.textPrimary),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _GenericSection extends StatelessWidget {
  final AssetEntity asset;

  const _GenericSection({required this.asset});

  @override
  Widget build(BuildContext context) {
    return _LabelCard(
      title: 'Details',
      children: [
        _KeyValueRow('Category', asset.category),
        if (asset.websiteUrl?.isNotEmpty == true) ...[
          const SizedBox(height: 8),
          _KeyValueRow('Field 1', asset.websiteUrl!),
        ],
        if (asset.usernameOrEmail?.isNotEmpty == true) ...[
          const SizedBox(height: 8),
          _KeyValueRow('Field 2', asset.usernameOrEmail!),
        ],
        if (asset.password?.isNotEmpty == true) ...[
          const SizedBox(height: 8),
          _KeyValueRow('Field 3', asset.password!),
        ],
        if (asset.notes?.isNotEmpty == true) ...[
          const SizedBox(height: 12),
          Text(
            asset.notes!,
            style: TextStyle(fontSize: 13, color: AppColors.textPrimary),
          ),
        ],
      ],
    );
  }
}

class _LabelCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _LabelCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }
}

class _KeyValueRow extends StatelessWidget {
  final String label;
  final String value;

  const _KeyValueRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 140,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: TextStyle(fontSize: 13, color: AppColors.textPrimary),
          ),
        ),
      ],
    );
  }
}

