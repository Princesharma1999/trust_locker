import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:trust_locker/core/common_widget/common_widget.dart';
import 'package:trust_locker/core/constants/app_assets.dart';
import 'package:trust_locker/core/constants/app_colors.dart';
import 'package:trust_locker/core/di/service_locator.dart';
import 'package:trust_locker/core/storage/app_preferences.dart';
import 'package:trust_locker/features/assets/presentation/provider/assets_provider.dart';
import 'package:trust_locker/features/auth/presentation/provider/auth_provider.dart';
import 'package:trust_locker/features/nominees/presentation/provider/nominees_provider.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  String _ownerId() {
    final data = sl<AppPreferences>().getUserData();
    return (data?['id'] ?? '') as String;
  }

  String _name() {
    final data = sl<AppPreferences>().getUserData();
    return (data?['fullName'] ?? '') as String;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ownerId = _ownerId();
      if (ownerId.isNotEmpty) {
        context.read<AssetsProvider>().startWatching(ownerId: ownerId);
        context.read<NomineesProvider>().startWatching(ownerId: ownerId);
      }
    });
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Logout')),
        ],
      ),
    );
    if (shouldLogout != true) return;

    final auth = context.read<AuthProvider>();
    await auth.logout();
    if (!context.mounted) return;
    if (auth.errorMessage != null) {
      AppToast.show(context, message: auth.errorMessage!, isError: true);
      return;
    }
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final assets = context.watch<AssetsProvider>();
    final nominees = context.watch<NomineesProvider>().nominees;
    final name = _name().isEmpty ? 'there' : _name();

    final total = assets.assets.length;
    final documents = assets.countFor('document');
    final nomineeCount = nominees.length;

    return Scaffold(
      floatingActionButton:FloatingActionButton.extended(icon: Icon(Icons.add,color: Colors.white,),label: Text("Add Asset",style: TextStyle(color: Colors.white),),backgroundColor: AppColors.primary,
          
          onPressed: (){
        context.push('/add-asset');
      },shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),),
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.iconCircle,
                    child: Icon(Icons.person_outline, color: AppColors.primary),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Welcome back,', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      Text('Hello, $name',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                    ],
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.search),
                    color: AppColors.textSecondary,
                  ),
                  IconButton(
                    onPressed: () => _confirmLogout(context),
                    icon: const Icon(Icons.notifications_none_rounded),
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primary, AppColors.primary.withValues(alpha: 0.85)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.shield_outlined, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Vault Protected',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.lock_outline, size: 14, color: Colors.greenAccent.shade100),
                              const SizedBox(width: 6),
                              Text('Encryption Active ',
                                  style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 12)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(color: Colors.white.withValues(alpha: 0.5)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text('View Details'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _StatCard(value: '$total', label: 'TOTAL ASSETS')),
                  const SizedBox(width: 10),
                  Expanded(child: _StatCard(value: '$documents', label: 'DOCUMENTS')),
                  const SizedBox(width: 10),
                  Expanded(child: _StatCard(value: '$nomineeCount', label: 'NOMINEE')),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Text('Categories', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                  const Spacer(),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.45,
                  children: [
                    _CategoryCard(
                      title: 'Passwords',
                      subtitle: '${assets.countFor('password')} saved',
                      icon: AppAssets.imgPassword,
                      gradient:  [Colors.black.withOpacity(0.5), Colors.black.withOpacity(0.2),Colors.black.withOpacity(0.0)],
                      categoryKey: 'password',
                    ),
                    _CategoryCard(
                      title: 'Documents',
                      subtitle: '${assets.countFor('document')} items',
                      icon: AppAssets.imgDocument,
                      gradient:  [Colors.black.withOpacity(0.5), Colors.black.withOpacity(0.2),Colors.black.withOpacity(0.0)],
                      categoryKey: 'document',
                    ),
                    _CategoryCard(
                      title: 'Assets',
                      subtitle: '${assets.countFor('asset')} portfolios',
                      icon: AppAssets.imgAssets,
                      gradient:  [Colors.black.withOpacity(0.5), Colors.black.withOpacity(0.2),Colors.black.withOpacity(0.0)],
                      categoryKey: 'asset',
                    ),
                    _CategoryCard(
                      title: 'Messages',
                      subtitle: '${assets.countFor('message')} scheduled',
                      icon: AppAssets.imgMessage,
                      gradient:  [Colors.black.withOpacity(0.5), Colors.black.withOpacity(0.2),Colors.black.withOpacity(0.0)],
                      categoryKey: 'message',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;

  const _StatCard({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(value, style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.primary, fontSize: 16)),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 10.5, color: AppColors.textLight, letterSpacing: 0.4)),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String icon;
  final List<Color> gradient;
  final String categoryKey;

  const _CategoryCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.categoryKey,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => context.push('/assets?category=$categoryKey'),
      child: Container(
        child: Stack(
          children: [
            Positioned.fill(
              child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.asset(icon,fit: BoxFit.fitWidth,)),
            ),
            Positioned.fill(child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),

                gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: gradient),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
            )),
            Positioned(
              left: 12,
              bottom: 12,
              right: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 11.5)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

