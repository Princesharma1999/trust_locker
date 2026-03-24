import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:trust_locker/core/constants/app_colors.dart';
import 'package:trust_locker/core/di/service_locator.dart';
import 'package:trust_locker/core/storage/app_preferences.dart';
import 'package:trust_locker/core/common_widget/app_toast.dart';
import 'package:trust_locker/core/storage/cloudinary_uploader.dart';
import 'package:file_picker/file_picker.dart';
import 'package:trust_locker/features/nominees/presentation/provider/nominees_provider.dart';
import 'package:trust_locker/features/nominees/domain/entities/nominee_entity.dart';

class NomineesPage extends StatefulWidget {
  const NomineesPage({super.key});

  @override
  State<NomineesPage> createState() => _NomineesPageState();
}

class _NomineesPageState extends State<NomineesPage> {
  bool _started = false;

  String _ownerId() {
    final data = sl<AppPreferences>().getUserData();
    return (data?['id'] ?? '') as String;
  }

  void _ensureStarted(BuildContext context) {
    if (_started) return;
    final id = _ownerId();
    if (id.isEmpty) return;
    context.read<NomineesProvider>().startWatching(ownerId: id);
    _started = true;
  }

  Future<void> _deleteNominee(NomineeEntity n) async {
    final provider = context.read<NomineesProvider>();
    final ok = await provider.deleteNominee(n.id);
    if (!mounted) return;
    if (!ok) {
      AppToast.show(
        context,
        message: provider.errorMessage ?? 'Failed to delete nominee',
        isError: true,
      );
    } else {
      AppToast.show(context, message: 'Nominee deleted');
    }
  }

  Future<void> _editIdProof(NomineeEntity n) async {
    if (n.status != 'PENDING') {
      AppToast.show(
        context,
        message: 'ID proof can be edited only when status is Pending.',
        isError: true,
      );
      return;
    }

    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;
    final file = result.files.first;
    if (file.bytes == null) return;

    try {
      final uploader = CloudinaryUploader();
      final url = await uploader.uploadBytes(bytes: file.bytes!, fileName: file.name);
      if (!mounted) return;
      final provider = context.read<NomineesProvider>();
      final ok = await provider.updateNomineeIdProof(
        nomineeId: n.id,
        idProofName: file.name,
        idProofUrl: url,
      );
      if (!ok) {
        AppToast.show(
          context,
          message: provider.errorMessage ?? 'Failed to update ID proof',
          isError: true,
        );
      } else {
        AppToast.show(context, message: 'ID proof updated');
      }
    } catch (e) {
      if (!mounted) return;
      AppToast.show(
        context,
        message: 'Failed to upload ID proof: $e',
        isError: true,
      );
    } finally {
      if (!mounted) return;
    }
  }

  @override
  Widget build(BuildContext context) {
    _ensureStarted(context);
    final provider = context.watch<NomineesProvider>();
    final nominees = provider.nominees;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('TrustLocker', style: TextStyle(fontWeight: FontWeight.w700)),
        leading: const Icon(Icons.lock_outline),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.help_outline),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.shield_outlined, color: Colors.white, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'How Nominees Work',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your privacy is our priority. Nominees only gain access to your vault after a verified death certificate is provided and validated.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 13,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Text(
                  'Your Nominees',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => context.push('/add-nominee'),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add New'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (provider.isLoading && nominees.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              )
            else if (nominees.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  'No nominees added yet.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              )
            else ...[
              for (final n in nominees) ...[
                _NomineeTile(
                  nominee: n,
                  onDelete: () => _deleteNominee(n),
                  onEditIdProof: () => _editIdProof(n),
                ),
                const SizedBox(height: 8),
              ],
            ],
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                'You have ${3 - nominees.length} remaining nominee slots available in your current plan.',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NomineeTile extends StatelessWidget {
  final NomineeEntity nominee;
  final VoidCallback onDelete;
  final VoidCallback onEditIdProof;

  const _NomineeTile({
    required this.nominee,
    required this.onDelete,
    required this.onEditIdProof,
  });

  @override
  Widget build(BuildContext context) {
    final isVerified = nominee.status == 'VERIFIED';
    final statusLabel = isVerified ? 'VERIFIED' : 'PENDING INVITATION';
    final statusColor = isVerified ? const Color(0xff16A34A) : const Color(0xffEA580C);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: ListTile(
        leading: const CircleAvatar(
          radius: 20,
          backgroundColor: Color(0xffE5E7EB),
          child: Icon(Icons.person, color: Colors.white),
        ),
        title: Text(
          nominee.fullName,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        onTap: null,
        onLongPress: null,
        horizontalTitleGap: 8,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        dense: false,
        // Actions menu
        selected: false,
        // Use trailing overflow menu
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Relationship: ${nominee.relationship}',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            if (nominee.requiresDeathCertificate)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  nominee.canAccessInfo
                      ? 'Death certificate uploaded ✓'
                      : 'Death certificate required for access',
                  style: TextStyle(
                    fontSize: 11,
                    color: nominee.canAccessInfo ? const Color(0xff16A34A) : AppColors.textSecondary,
                  ),
                ),
              ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.circle, size: 8, color: statusColor),
                const SizedBox(width: 4),
                Text(
                  statusLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
                const Spacer(),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      onEditIdProof();
                    } else if (value == 'delete') {
                      onDelete();
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'edit',
                      enabled: !isVerified,
                      child: const Text('Edit ID Proof'),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete'),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

