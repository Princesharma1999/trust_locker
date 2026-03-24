import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:trust_locker/core/common_widget/common_widget.dart';
import 'package:trust_locker/core/constants/app_colors.dart';
import 'package:trust_locker/core/di/service_locator.dart';
import 'package:trust_locker/core/storage/app_preferences.dart';
import '../provider/assets_provider.dart';
import '../../domain/entities/asset_entity.dart';

class AddAssetPage extends StatefulWidget {
  final AssetEntity? initialAsset;

  const AddAssetPage({super.key, this.initialAsset});

  @override
  State<AddAssetPage> createState() => _AddAssetPageState();
}

class _AddAssetPageState extends State<AddAssetPage> {
  final _formKey = GlobalKey<FormState>();
  bool _submitted = false;
  bool _saving = false;

  final _title = TextEditingController();
  final _websiteUrl = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _notes = TextEditingController();

  String _category = 'Password';
  final List<_PendingDocument> _documents = [];

  bool get _isEdit => widget.initialAsset != null;

  @override
  void initState() {
    super.initState();
    final a = widget.initialAsset;
    if (a != null) {
      _title.text = a.title;
      _category = a.category;
      _websiteUrl.text = a.websiteUrl ?? '';
      _username.text = a.usernameOrEmail ?? '';
      _password.text = a.password ?? '';
      _notes.text = a.notes ?? '';
      if (a.category.toLowerCase() == 'document' && a.documents != null) {
        for (final d in a.documents!) {
          final name = (d['name'] ?? '') as String? ?? 'document';
          final data = d['data'] as String?;
          if (data == null) continue;
          try {
            final bytes = base64.decode(data);
            _documents.add(_PendingDocument(name: name, bytes: bytes));
          } catch (_) {
            // ignore malformed
          }
        }
      }
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _websiteUrl.dispose();
    _username.dispose();
    _password.dispose();
    _notes.dispose();
    super.dispose();
  }

  String _ownerId() {
    final data = sl<AppPreferences>().getUserData();
    return (data?['id'] ?? '') as String;
  }

  String _generatePassword() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789!@#\$%&*';
    final rnd = Random.secure();
    return List.generate(14, (_) => chars[rnd.nextInt(chars.length)]).join();
  }

  Future<void> _pickDocuments() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      withData: true,
      type: FileType.any,
    );
    if (result == null) return;
    setState(() {
      for (final file in result.files) {
        final bytes = file.bytes;
        if (bytes == null) continue;
        _documents.add(_PendingDocument(name: file.name, bytes: bytes));
      }
    });
  }

  void _removeDocumentAt(int index) {
    setState(() {
      _documents.removeAt(index);
    });
  }

  Future<List<Map<String, String>>> _uploadDocuments(String ownerId) async {
    final uploaded = <Map<String, String>>[];
    for (final doc in _documents) {
      // Store document bytes inline (as base64). The whole payload is
      // encrypted later with VaultCrypto, so this remains private.
      final data = base64.encode(doc.bytes);
      // Debug log for document upload
      // ignore: avoid_print
      print('Uploading inlined document: name=${doc.name}, bytes=${doc.bytes.length}');
      uploaded.add({'name': doc.name, 'data': data});
    }
    return uploaded;
  }

  Future<void> _save() async {
    setState(() => _submitted = true);
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final ownerId = _ownerId();
    if (ownerId.isEmpty) {
      AppToast.show(context, message: 'Please login again.', isError: true);
      return;
    }

    if (_category == 'Document' && _documents.isEmpty) {
      AppToast.show(context,
          message: 'Please add at least one document.', isError: true);
      return;
    }

    setState(() => _saving = true);

    List<Map<String, String>>? docsMeta;
    try {
      if (_category == 'Document') {
        docsMeta = await _uploadDocuments(ownerId);
      }

      String? websiteUrl;
      String? usernameOrEmail;
      String? password;

      if (_category == 'Password') {
        websiteUrl = _websiteUrl.text.trim().isEmpty
            ? null
            : _websiteUrl.text.trim();
        usernameOrEmail = _username.text.trim().isEmpty
            ? null
            : _username.text.trim();
        password = _password.text.trim().isEmpty
            ? null
            : _password.text.trim();
      } else if (_category == 'Asset') {
        websiteUrl = _websiteUrl.text.trim().isEmpty
            ? null
            : _websiteUrl.text.trim();
        usernameOrEmail = _username.text.trim().isEmpty
            ? null
            : _username.text.trim();
        // For assets we treat this as a free text value field (not hidden)
        password = _password.text.trim().isEmpty
            ? null
            : _password.text.trim();
      } else if (_category == 'Message') {
        websiteUrl = _websiteUrl.text.trim().isEmpty
            ? null
            : _websiteUrl.text.trim(); // recipient contact
        usernameOrEmail = _username.text.trim().isEmpty
            ? null
            : _username.text.trim(); // recipient name
        password = null;
      }

      final provider = context.read<AssetsProvider>();
      final title = _title.text.trim();

      final ok = _isEdit
          ? await provider.updateAsset(
              assetId: widget.initialAsset!.id,
              title: title,
              category: _category,
              websiteUrl: websiteUrl,
              usernameOrEmail: usernameOrEmail,
              password: password,
              notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
              documents: docsMeta,
            )
          : await provider.addAsset(
              ownerId: ownerId,
              title: title,
              category: _category,
              websiteUrl: websiteUrl,
              usernameOrEmail: usernameOrEmail,
              password: password,
              notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
              documents: docsMeta,
            );

      if (!mounted) return;
      if (!ok) {
        AppToast.show(
          context,
          message: provider.errorMessage ?? 'Failed to save asset',
          isError: true,
        );
        return;
      }
      AppToast.show(context, message: _isEdit ? 'Asset updated' : 'Asset secured');
      context.pop();
    } catch (e) {
      if (mounted) {
        AppToast.show(context,
            message: 'Failed to upload documents. Please try again.',
            isError: true);
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final assetsProvider = context.watch<AssetsProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => context.pop(),
        ),
        title: Text(
          _isEdit ? 'Edit Asset' : 'Add New Asset',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        // Single action at the bottom; no AppBar save button.
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        child: Form(
          key: _formKey,
          autovalidateMode: _submitted ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: AppColors.iconCircle,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.lock_outline, color: AppColors.primary, size: 18),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('End-to-End Encrypted',
                              style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                          const SizedBox(height: 2),
                          Text('This information is only visible to you.',
                              style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Icon(Icons.info_outline, size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 8),
                  Text('General Information',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                ],
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: _title,
                label: 'Asset Title',
                placeholder: 'e.g. Personal Gmail, Chase Bank, Ledger Wallet',
                leadingIcon: Icons.title,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Asset title is required' : null,
              ),
              const SizedBox(height: 14),
              Text('Category', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _category,
                items: const [
                  DropdownMenuItem(value: 'Password', child: Text('Password')),
                  DropdownMenuItem(value: 'Document', child: Text('Document')),
                  DropdownMenuItem(value: 'Asset', child: Text('Asset')),
                  DropdownMenuItem(value: 'Message', child: Text('Message')),
                ],
                onChanged: _isEdit ? null : (v) => setState(() => _category = v ?? 'Password'),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: AppColors.border),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Icon(Icons.key_outlined,
                      size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 8),
                  Text('Asset Details',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary)),
                  const Spacer(),
                  Text(
                    _category == 'Password'
                        ? 'PASSWORD TYPE'
                        : _category == 'Document'
                            ? 'DOCUMENTS'
                            : _category == 'Asset'
                                ? 'ASSET DETAILS'
                                : 'MESSAGE DETAILS',
                    style: TextStyle(
                        fontSize: 10.5,
                        color: AppColors.textLight,
                        letterSpacing: 0.7),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_category == 'Password') ...[
                CustomTextField(
                  controller: _websiteUrl,
                  label: 'Website URL',
                  placeholder: 'https://example.com',
                  leadingIcon: Icons.language_outlined,
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  controller: _username,
                  label: 'Username / Email',
                  placeholder: 'username@email.com',
                  leadingIcon: Icons.person_outline,
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: _password,
                        label: 'Password',
                        placeholder: '••••••••',
                        leadingIcon: Icons.lock_outline,
                        obscureText: true,
                        showPasswordToggle: true,
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: () => setState(
                            () => _password.text = _generatePassword()),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: Icon(Icons.auto_fix_high_outlined,
                            size: 18, color: AppColors.primary),
                        label: Text('Generate',
                            style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ],
                ),
              ] else if (_category == 'Document') ...[
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.description_outlined,
                              size: 18, color: AppColors.primary),
                          const SizedBox(width: 8),
                          Text('Attached documents',
                              style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary)),
                          const Spacer(),
                          TextButton.icon(
                            onPressed: _pickDocuments,
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('Add'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (_documents.isEmpty)
                        Text(
                          'No documents added yet.',
                          style: TextStyle(
                              fontSize: 12, color: AppColors.textSecondary),
                        )
                      else
                        Column(
                          children: List.generate(_documents.length, (index) {
                            final doc = _documents[index];
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.insert_drive_file,
                                  size: 20),
                              title: Text(
                                doc.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.close, size: 18),
                                onPressed: () => _removeDocumentAt(index),
                              ),
                            );
                          }),
                        ),
                    ],
                  ),
                ),
              ] else if (_category == 'Asset') ...[
                CustomTextField(
                  controller: _websiteUrl,
                  label: 'Institution / Platform',
                  placeholder: 'e.g. HDFC Bank, Zerodha, LIC',
                  leadingIcon: Icons.account_balance_outlined,
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  controller: _username,
                  label: 'Account / Policy Number',
                  placeholder: 'e.g. ****1234',
                  leadingIcon: Icons.confirmation_number_outlined,
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  controller: _password,
                  label: 'Holding / Value (optional)',
                  placeholder: 'e.g. ₹ 5,00,000 or 2 BTC',
                  leadingIcon: Icons.currency_rupee_outlined,
                ),
              ] else if (_category == 'Message') ...[
                CustomTextField(
                  controller: _username,
                  label: 'Recipient Name (optional)',
                  placeholder: 'e.g. Spouse, Son, Lawyer',
                  leadingIcon: Icons.person_outline,
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  controller: _websiteUrl,
                  label: 'Recipient Contact',
                  placeholder: 'Email or phone number',
                  leadingIcon: Icons.mail_outline,
                ),
              ],
              const SizedBox(height: 14),
              CustomTextField(
                controller: _notes,
                label: 'Additional Notes',
                placeholder: 'Any recovery codes or hints...',
                leadingIcon: Icons.note_outlined,
              ),
              const SizedBox(height: 22),
              PrimaryButton(
                text: _isEdit ? 'Update Asset' : 'Secure Asset',
                isLoading: assetsProvider.isLoading || _saving,
                onPressed: _save,
              ),
              const SizedBox(height: 14),
              Center(
                child: TextLink(
                  text: 'Cancel',
                  textColor: AppColors.textSecondary,
                  onPressed: () => context.pop(),
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: Text(
                  '© AES-256 BIT ENCRYPTION',
                  style: TextStyle(fontSize: 11, color: AppColors.textLight),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}

class _PendingDocument {
  final String name;
  final Uint8List bytes;

  _PendingDocument({required this.name, required this.bytes});
}

