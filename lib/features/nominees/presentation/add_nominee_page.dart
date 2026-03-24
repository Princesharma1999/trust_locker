import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:trust_locker/core/common_widget/common_widget.dart';
import 'package:trust_locker/core/constants/app_colors.dart';
import 'package:trust_locker/core/di/service_locator.dart';
import 'package:trust_locker/core/storage/app_preferences.dart';
import 'package:trust_locker/core/storage/cloudinary_uploader.dart';
import 'package:trust_locker/features/nominees/presentation/provider/nominees_provider.dart';

class AddNomineePage extends StatefulWidget {
  const AddNomineePage({super.key});

  @override
  State<AddNomineePage> createState() => _AddNomineePageState();
}

class _AddNomineePageState extends State<AddNomineePage> {
  final _formKey = GlobalKey<FormState>();
  bool _submitted = false;
  bool _uploadingProof = false;

  final _name = TextEditingController();
  String? _relationship;
  final _phone = TextEditingController();
  final _email = TextEditingController();
  String? _idProofName;
  String? _idProofUrl;
  bool _requiresDeathCertificate = false; // If yes, nominee must upload death cert in portal

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  String _ownerId() {
    final data = sl<AppPreferences>().getUserData();
    return (data?['id'] ?? '') as String;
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

    if (_uploadingProof) {
      AppToast.show(context, message: 'Please wait, uploading ID proof…', isError: true);
      return;
    }
    if (_idProofName != null && (_idProofUrl == null || _idProofUrl!.isEmpty)) {
      AppToast.show(context, message: 'ID proof upload failed. Please upload again.', isError: true);
      return;
    }

    final provider = context.read<NomineesProvider>();
    final ok = await provider.addNominee(
      ownerId: ownerId,
      fullName: _name.text.trim(),
      relationship: _relationship!,
      phone: _phone.text.trim(),
      email: _email.text.trim(),
      idProofName: _idProofName,
      idProofUrl: _idProofUrl,
      requiresDeathCertificate: _requiresDeathCertificate,
    );

    if (!mounted) return;
    if (!ok) {
      AppToast.show(
        context,
        message: provider.errorMessage ?? 'Failed to save nominee',
        isError: true,
      );
      return;
    }
    AppToast.show(context, message: 'Nominee added');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final nomineesProvider = context.watch<NomineesProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => context.pop(),
        ),
        title: const Text('Add Nominee', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.help_outline),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Form(
          key: _formKey,
          autovalidateMode:
              _submitted ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.iconCircle,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.verified_user, color: AppColors.primary, size: 18),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Secure Nomination',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Ensure your assets are passed to your loved ones securely. You can add up to 3 nominees.',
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
              ),
              const SizedBox(height: 18),
              Text(
                'Personal Details',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              CustomTextField(
                controller: _name,
                label: 'Nominee Full Name',
                placeholder: 'John Doe',
                leadingIcon: Icons.person_outline,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Full name is required' : null,
              ),
              const SizedBox(height: 14),
              Text(
                'Relationship',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                value: _relationship,
                items: const [
                  DropdownMenuItem(value: 'Spouse', child: Text('Spouse')),
                  DropdownMenuItem(value: 'Child', child: Text('Child')),
                  DropdownMenuItem(value: 'Parent', child: Text('Parent')),
                  DropdownMenuItem(value: 'Sibling', child: Text('Sibling')),
                  DropdownMenuItem(value: 'Professional', child: Text('Professional')),
                  DropdownMenuItem(value: 'Other', child: Text('Other')),
                ],
                onChanged: (v) => setState(() => _relationship = v),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Please select relationship' : null,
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
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                ),
              ),
              const SizedBox(height: 14),
              CustomTextField(
                controller: _phone,
                label: 'Phone Number',
                placeholder: '+1 (555) 000-0000',
                leadingIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Phone number is required' : null,
              ),
              const SizedBox(height: 14),
              CustomTextField(
                controller: _email,
                label: 'Email Address',
                placeholder: 'nominee@example.com',
                leadingIcon: Icons.mail_outline,
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  final value = v?.trim() ?? '';
                  if (value.isEmpty) return 'Email is required';
                  if (!value.contains('@')) return 'Enter a valid email';
                  return null;
                },
              ),
              const SizedBox(height: 22),
              // Toggle: require nominee to upload death certificate in portal
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Icon(Icons.badge_outlined, color: AppColors.primary, size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Require death certificate for access',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            'If enabled, nominee must upload death certificate in portal before accessing information',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                              height: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _requiresDeathCertificate,
                      onChanged: (v) => setState(() => _requiresDeathCertificate = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Text(
                'Identification (optional)',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: () async {
                  final result = await FilePicker.platform.pickFiles(
                    type: FileType.custom,
                    allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
                    withData: true,
                  );
                  if (result == null || result.files.isEmpty) return;
                  final file = result.files.first;
                  if (file.bytes == null) return;
                  setState(() {
                    _uploadingProof = true;
                    _idProofName = file.name;
                    _idProofUrl = null;
                  });
                  try {
                    final uploader = CloudinaryUploader();
                    final url = await uploader.uploadBytes(bytes: file.bytes!, fileName: file.name);
                    if (!mounted) return;
                    setState(() {
                      _idProofUrl = url;
                    });
                    AppToast.show(context, message: 'ID proof uploaded');
                  } catch (e) {
                    if (!mounted) return;
                    setState(() {
                      _idProofUrl = null;
                    });
                    AppToast.show(
                      context,
                      message: 'Failed to upload ID proof: $e',
                      isError: true,
                    );
                  } finally {
                    if (!mounted) return;
                    setState(() => _uploadingProof = false);
                  }
                },
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border, style: BorderStyle.solid),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.iconCircle,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.cloud_upload_outlined,
                            color: AppColors.primary, size: 22),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _uploadingProof
                            ? 'Uploading…'
                            : (_idProofName == null ? 'Upload ID Proof' : _idProofName!),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'PDF, JPG or PNG (Max 5MB)',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline,
                        size: 18, color: AppColors.textSecondary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'By adding a nominee, you authorize TrustLocker to share account '
                        'information with the designated person in accordance with our legal '
                        'policies and local banking regulations.',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              PrimaryButton(
                text: 'Save Nominee',
                isLoading: nomineesProvider.isLoading,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

