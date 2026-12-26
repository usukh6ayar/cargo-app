import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/format.dart';
import '../core/pricing.dart';
import '../core/shipment_status.dart';
import '../models/shipment.dart';
import '../providers/admin_shipments_provider.dart';
import '../theme.dart';
import '../widgets/async_list.dart';
import '../widgets/status_chip.dart';
import 'user_home_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AdminShipmentsProvider>();
    return GradientBackground(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Админ'),
          actions: const [LogoutButton(), SizedBox(width: 8)],
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: TextField(
                key: const Key('admin_search'),
                controller: _search,
                onChanged: p.setQuery,
                decoration: const InputDecoration(
                  hintText: 'Трак код эсвэл утас',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: _FilterGrid(p),
            ),
            Expanded(
              child: AsyncList<Shipment>(
                items: p.items,
                error: p.error,
                onRetry: p.load,
                emptyTitle: 'Ачаа олдсонгүй',
                emptyHint: 'Хайлт эсвэл шүүлтээ өөрчилж үзнэ үү.',
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                itemBuilder: (c, s) => _AdminTile(
                  s,
                  onTap: () => c.push('/admin/shipment/${s.id}'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 2 baganatai: Бүгд + 5 tolov, tus bur tootoi
class _FilterGrid extends StatelessWidget {
  const _FilterGrid(this.p);
  final AdminShipmentsProvider p;

  @override
  Widget build(BuildContext context) {
    final pills = [
      _FilterPill(
        label: 'Бүгд',
        count: p.totalCount,
        selected: p.filter == null,
        onTap: () => p.setFilter(null),
      ),
      for (final s in ShipmentStatus.values)
        _FilterPill(
          label: s.label,
          count: p.countOf(s),
          selected: p.filter == s,
          onTap: () => p.setFilter(s),
        ),
    ];
    return LayoutBuilder(
      builder: (context, c) {
        final w = (c.maxWidth - 8) / 2;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [for (final pill in pills) SizedBox(width: w, child: pill)],
        );
      },
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : AppColors.dark;
    return Material(
      color: selected ? AppColors.dark : AppColors.glass,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: fg, fontSize: 13),
                ),
              ),
              Text(
                '$count',
                style: TextStyle(
                  color: fg,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminTile extends StatelessWidget {
  const _AdminTile(this.s, {required this.onTap});
  final Shipment s;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final weightPrice = s.weightKg == null
        ? '—'
        : '${formatKg(s.weightKg!)} / ${formatMnt(s.price!)}';
    return GlassCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  s.trackCode,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              StatusChip(s.status),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${s.ownerName}, ${s.ownerPhone}',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.muted),
                ),
              ),
              Text(
                weightPrice,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
