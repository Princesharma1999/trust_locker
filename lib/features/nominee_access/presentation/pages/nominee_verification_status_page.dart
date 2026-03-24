import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:trust_locker/core/constants/app_colors.dart';
import 'package:trust_locker/features/nominee_access/domain/entities/nominee_access_request.dart';
import 'package:trust_locker/features/nominee_access/presentation/provider/nominee_access_provider.dart';
import 'package:trust_locker/features/nominees/domain/entities/nominee_entity.dart';

/// Step 3/4: Verification status timeline (Document Submitted → Under Review → Verified).
/// Live stream: updates when request or nominee status changes.
class NomineeVerificationStatusPage extends StatelessWidget {
  final String requestId;
  final String nomineeId;

  const NomineeVerificationStatusPage({super.key, required this.requestId, required this.nomineeId});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<NomineeAccessProvider>();
    final stream = provider.watchVerificationStatus(requestId: requestId, nomineeId: nomineeId);
    return StreamBuilder(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.pop())),
            body: Center(child: Text('Error: ${snapshot.error}')),
          );
        }
        if (!snapshot.hasData) {
          return Scaffold(
            backgroundColor: AppColors.background,
            body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
          );
        }
        final data = snapshot.data!;
        if (data.request == null) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.pop())),
            body: Center(child: Text('Request not found')),
          );
        }
        return _NomineeVerificationStatusContent(request: data.request!, nominee: data.nominee);
      },
    );
  }
}

class _NomineeVerificationStatusContent extends StatelessWidget {
  final NomineeAccessRequest request;
  final NomineeEntity? nominee;

  const _NomineeVerificationStatusContent({required this.request, this.nominee});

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
        title: Row(
          children: [
            Icon(Icons.shield, color: AppColors.primary, size: 24),
            const SizedBox(width: 8),
            const Text('TrustLocker', style: TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Nominee: Verification Status',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            Text(
              'Verification Status',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              'Nominee identity authentication',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            _StatusTimeline(
              request: request,
              nominee: nominee,
            ),
            const SizedBox(height: 20),
            _NoteCard(),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () {
                // TODO: Contact support
              },
              child: Text(
                'Need help? Contact Support',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.link,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusTimeline extends StatelessWidget {
  final NomineeAccessRequest request;
  final dynamic nominee;

  const _StatusTimeline({required this.request, this.nominee});

  @override
  Widget build(BuildContext context) {
    // Step 1: OTP done (we're past REQUESTED)
    final requestVerified = request.status != 'REQUESTED';
    // Step 2: Docs submitted (or skipped if not required)
    final docSubmitted = request.status == 'DOCUMENTS_SUBMITTED' ||
        (requestVerified && (nominee?.requiresDeathCertificate != true));
    final underReview = docSubmitted &&
        (nominee?.verificationStatus == 'DOCUMENTS_SUBMITTED' ||
            nominee?.verificationStatus == 'UNDER_REVIEW');
    final verified = nominee?.verificationStatus == 'VERIFIED';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _TimelineStep(
            completed: requestVerified,
            active: !requestVerified,
            icon: Icons.check_circle,
            title: 'Request Verified',
            subtitle: requestVerified ? 'Completed' : 'Pending',
          ),
          _TimelineConnector(completed: requestVerified),
          _TimelineStep(
            completed: docSubmitted,
            active: requestVerified && !docSubmitted,
            icon: docSubmitted ? Icons.check_circle : Icons.description_outlined,
            title: nominee?.requiresDeathCertificate == true ? 'Document Submitted' : 'Eligibility',
            subtitle: docSubmitted
                ? (nominee?.requiresDeathCertificate == true ? 'Completed' : 'Confirmed')
                : 'Pending',
          ),
          _TimelineConnector(completed: docSubmitted),
          _TimelineStep(
            completed: underReview && !verified,
            active: docSubmitted && !underReview,
            icon: Icons.schedule,
            title: 'Under Review',
            subtitle: underReview ? 'Processing by legal team' : 'Pending',
          ),
          _TimelineConnector(completed: underReview),
          _TimelineStep(
            completed: verified,
            active: underReview && !verified,
            icon: Icons.verified,
            title: 'Verified',
            subtitle: verified ? 'Approved' : 'Pending approval',
          ),
        ],
      ),
    );
  }
}

class _TimelineStep extends StatelessWidget {
  final bool completed;
  final bool active;
  final IconData icon;
  final String title;
  final String subtitle;

  const _TimelineStep({
    required this.completed,
    required this.active,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final color = completed
        ? const Color(0xff16A34A)
        : (active ? AppColors.primary : AppColors.textLight);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TimelineConnector extends StatelessWidget {
  final bool completed;

  const _TimelineConnector({required this.completed});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 13, top: 4, bottom: 4),
      child: Container(
        width: 2,
        height: 24,
        color: completed ? const Color(0xff16A34A) : AppColors.border,
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xffFEF3C7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xffF59E0B)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: const Color(0xffF59E0B), size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'NOTE',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Our legal team is currently reviewing the documents. This usually takes 24-48 hours.',
                  style: TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
