import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:trust_locker/core/constants/app_colors.dart';
import 'package:trust_locker/features/assets/domain/entities/asset_entity.dart';
import 'package:trust_locker/features/assets/presentation/provider/assets_provider.dart';

class AssetsListPage extends StatefulWidget {
  final String initialCategoryKey;

  const AssetsListPage({super.key, required this.initialCategoryKey});

  @override
  State<AssetsListPage> createState() => _AssetsListPageState();
}

class _AssetsListPageState extends State<AssetsListPage> {
  String _selectedCategory = 'all';
  String _search = '';

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategoryKey.isEmpty ? 'all' : widget.initialCategoryKey;
  }

  List<AssetEntity> _filtered(AssetsProvider provider) {
    Iterable<AssetEntity> list = provider.assets;
    if (_selectedCategory != 'all') {
      list = list.where((a) => a.category.toLowerCase() == _selectedCategory.toLowerCase());
    }
    if (_search.isNotEmpty) {
      final q = _search.toLowerCase();
      list = list.where((a) {
        return a.title.toLowerCase().contains(q) ||
            (a.usernameOrEmail?.toLowerCase().contains(q) ?? false) ||
            (a.websiteUrl?.toLowerCase().contains(q) ?? false);
      });
    }
    return list.toList();
  }

  @override
  Widget build(BuildContext context) {
    final assets = context.watch<AssetsProvider>();
    final items = _filtered(assets);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => context.pop(),
        ),
        title: const Text('Vault', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            onPressed: () => context.push('/add-asset'),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: TextField(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Search your vault',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              onChanged: (v) => setState(() => _search = v.trim()),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              children: [
                _FilterChip(label: 'All', keyValue: 'all', selected: _selectedCategory == 'all', onTap: () {
                  setState(() => _selectedCategory = 'all');
                }),
                _FilterChip(label: 'Passwords', keyValue: 'password', selected: _selectedCategory == 'password', onTap: () {
                  setState(() => _selectedCategory = 'password');
                }),
                _FilterChip(label: 'Documents', keyValue: 'document', selected: _selectedCategory == 'document', onTap: () {
                  setState(() => _selectedCategory = 'document');
                }),
                _FilterChip(label: 'Assets', keyValue: 'asset', selected: _selectedCategory == 'asset', onTap: () {
                  setState(() => _selectedCategory = 'asset');
                }),
                _FilterChip(label: 'Messages', keyValue: 'message', selected: _selectedCategory == 'message', onTap: () {
                  setState(() => _selectedCategory = 'message');
                }),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text('Recent Assets',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                const Spacer(),
                TextButton(
                  onPressed: () => setState(() => _selectedCategory = 'all'),
                  child: const Text('View All'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Text(
                      'No assets found.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final a = items[index];
                      return _AssetTile(asset: a);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final String keyValue;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.keyValue,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: selected ? Colors.white : AppColors.textSecondary,
        ),
        selectedColor: AppColors.primary,
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: selected ? AppColors.primary : AppColors.border),
        ),
      ),
    );
  }
}

class _AssetTile extends StatelessWidget {
  final AssetEntity asset;

  const _AssetTile({required this.asset});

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
    final subtitle = asset.usernameOrEmail?.isNotEmpty == true
        ? asset.usernameOrEmail!
        : (asset.websiteUrl?.isNotEmpty == true ? asset.websiteUrl! : asset.category);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: ListTile(
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: _iconColor(asset.category).withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(_iconFor(asset.category), color: _iconColor(asset.category), size: 20),
        ),
        title: Text(asset.title, style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
        onTap: () => context.push('/asset-detail', extra: asset.id),
      ),
    );
  }
}
