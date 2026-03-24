import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:trust_locker/core/common_widget/common_widget.dart';
import 'package:trust_locker/core/constants/app_colors.dart';
import 'package:trust_locker/core/storage/cloudinary_uploader.dart';
import 'package:trust_locker/features/nominee_access/presentation/provider/nominee_access_provider.dart';
import 'package:trust_locker/features/nominees/presentation/provider/nominees_provider.dart';

/// Step 2: Upload death certificate (if required). Step 3 of 5 in verification flow.
class NomineeUploadDeathCertPage extends StatefulWidget {
  final String requestId;
  final String nomineeId;

  const NomineeUploadDeathCertPage({
    super.key,
    required this.requestId,
    required this.nomineeId,
  });

  @override
  State<NomineeUploadDeathCertPage> createState() => _NomineeUploadDeathCertPageState();
}

class _NomineeUploadDeathCertPageState extends State<NomineeUploadDeathCertPage> {
  final _certNumberController = TextEditingController();
  DateTime? _dateOfDeath;
  bool _uploading = false;
  String? _fileName;
  String? _fileUrl;

  @override
  void dispose() {
    _certNumberController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;
    final file = result.files.first;
    if (file.bytes == null) return;
    setState(() {
      _uploading = true;
      _fileName = file.name;
      _fileUrl = null;
    });
    try {
      final uploader = CloudinaryUploader();
      final url = await uploader.uploadBytes(bytes: file.bytes!, fileName: file.name);
      if (!mounted) return;
      setState(() {
        _fileUrl = url;
        _uploading = false;
      });
      AppToast.show(context, message: 'Document uploaded');
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _fileUrl = null;
        _uploading = false;
      });
      AppToast.show(context, message: 'Upload failed: $e', isError: true);
    }
  }

  Future<void> _submit() async {
    if (_fileName == null || _fileUrl == null || _fileUrl!.isEmpty) {
      AppToast.show(context, message: 'Please upload the death certificate', isError: true);
      return;
    }
    if (_dateOfDeath == null) {
      AppToast.show(context, message: 'Please enter date of death', isError: true);
      return;
    }
    final provider = context.read<NomineesProvider>();
    final ok = await provider.updateNomineeDeathCertificate(
      nomineeId: widget.nomineeId,
      deathCertificateName: _fileName!,
      deathCertificateUrl: _fileUrl!,
      deathCertificateNumber: _certNumberController.text.trim().isNotEmpty
          ? _certNumberController.text.trim()
          : null,
      dateOfDeath: _dateOfDeath,
    );
    if (!mounted) return;
    if (!ok) {
      AppToast.show(context, message: provider.errorMessage ?? 'Failed to submit', isError: true);
      return;
    }
    await context.read<NomineeAccessProvider>().markDocumentsSubmitted(widget.requestId);
    if (!mounted) return;
    AppToast.show(context, message: 'Submitted for verification');
    context.go('/nominee-verification-status', extra: {'requestId': widget.requestId, 'nomineeId': widget.nomineeId});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => context.pop(),
        ),
        title: const Text('TrustLocker', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Nominee Verification',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                    ),
                    Text(
                      'Step 3 of 5',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: 3 / 5,
                  backgroundColor: AppColors.border,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Nominee: Upload Documents',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            Text(
              'Upload Death Certificate',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 8),
            Text(
              'As a designated nominee, please provide the official death certificate. '
              'This information is required to initiate the secure transfer of assets.',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Icon(Icons.verified_user_outlined, size: 20, color: AppColors.textSecondary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'All submitted documents will be manually verified by our legal compliance team. '
                      'Verification typically takes 2-3 business days.',
                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.3),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: _uploading ? null : _pickFile,
              child: DottedBorder(
                borderType: BorderType.RRect,
                radius: const Radius.circular(14),
                strokeWidth: 2,
                dashPattern: const [8, 4],
                color: AppColors.border,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.cloud_upload_outlined, size: 48, color: AppColors.primary),
                      const SizedBox(height: 12),
                      Text(
                        _uploading ? 'Uploading…' : 'Tap to upload document',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Accepted: PDF, JPEG, or PNG (Max 10MB)',
                        style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                      if (_fileName != null) ...[
                        const SizedBox(height: 8),
                        Text(_fileName!, style: TextStyle(fontSize: 12, color: AppColors.primary)),
                      ],
                      const SizedBox(height: 16),
                      Material(
                        color: AppColors.iconCircle,
                        borderRadius: BorderRadius.circular(10),
                        child: InkWell(
                          onTap: _uploading ? null : _pickFile,
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            child: Text(
                              'Select File',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            CustomTextField(
              controller: _certNumberController,
              label: 'Certificate Number',
              placeholder: 'Enter registration number',
              leadingIcon: Icons.badge_outlined,
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(1900),
                  lastDate: DateTime.now(),
                );
                if (date != null) setState(() => _dateOfDeath = date);
              },
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today_outlined, color: AppColors.textSecondary, size: 20),
                    const SizedBox(width: 12),
                    Text(
                      _dateOfDeath != null
                          ? '${_dateOfDeath!.day}/${_dateOfDeath!.month}/${_dateOfDeath!.year}'
                          : 'mm/dd/yyyy',
                      style: TextStyle(
                        fontSize: 14,
                        color: _dateOfDeath != null ? AppColors.textPrimary : AppColors.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    Icon(Icons.arrow_drop_down, color: AppColors.textSecondary),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            PrimaryButton(
              text: 'Submit for Verification →',
              onPressed: _submit,
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => context.pop(),
              child: Text('Save Draft and Exit', style: TextStyle(color: AppColors.textSecondary)),
            ),
          ],
        ),
      ),
    );
  }
}
