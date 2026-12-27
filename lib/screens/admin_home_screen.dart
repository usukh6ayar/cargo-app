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
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(24, 24, 24, 22),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Админ',
                        style: TextStyle(
                          fontSize: 29,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    LogoutButton(),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    _SummaryCard(
                      'Агуулахад',
                      p.countOf(ShipmentStatus.inWarehouse),
                      Icons.inventory_2_outlined,
                      selected: p.filter == ShipmentStatus.inWarehouse,
                      onTap: () => p.setFilter(
                        p.filter == ShipmentStatus.inWarehouse
                            ? null
                            : ShipmentStatus.inWarehouse,
                      ),
                    ),
                    const SizedBox(width: 9),
                    _SummaryCard(
                      'Тээвэрт',
                      p.countOf(ShipmentStatus.inTransit),
                      Icons.local_shipping_outlined,
                      selected: p.filter == ShipmentStatus.inTransit,
                      onTap: () => p.setFilter(
                        p.filter == ShipmentStatus.inTransit
                            ? null
                            : ShipmentStatus.inTransit,
                      ),
                    ),
                    const SizedBox(width: 9),
                    _SummaryCard(
                      'Олгосон',
                      p.countOf(ShipmentStatus.delivered),
                      Icons.check_circle_outline,
                      selected: p.filter == ShipmentStatus.delivered,
                      onTap: () => p.setFilter(
                        p.filter == ShipmentStatus.delivered
                            ? null
                            : ShipmentStatus.delivered,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 9),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    _StatusCountChip(
                      'Бүртгүүлсэн',
                      p.countOf(ShipmentStatus.registered),
                      selected: p.filter == ShipmentStatus.registered,
                      onTap: () => p.setFilter(
                        p.filter == ShipmentStatus.registered
                            ? null
                            : ShipmentStatus.registered,
                      ),
                    ),
                    const SizedBox(width: 9),
                    _StatusCountChip(
                      'УБ-д ирсэн',
                      p.countOf(ShipmentStatus.arrivedUb),
                      selected: p.filter == ShipmentStatus.arrivedUb,
                      onTap: () => p.setFilter(
                        p.filter == ShipmentStatus.arrivedUb
                            ? null
                            : ShipmentStatus.arrivedUb,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  key: const Key('admin_search'),
                  controller: _search,
                  onChanged: p.setQuery,
                  decoration: const InputDecoration(
                    hintText: 'Трак код эсвэл утас хайх',
                    prefixIcon: Icon(Icons.search),
                    contentPadding: EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 25, 24, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        p.filter == null ? 'Бүх ачаа' : p.filter!.label,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (p.filter != null || p.query.isNotEmpty)
                      TextButton(
                        onPressed: () {
                          _search.clear();
                          p.clearFilters();
                        },
                        child: const Text('Бүгдийг харах'),
                      )
                    else
                      Text(
                        '${p.totalCount}',
                        style: const TextStyle(color: AppColors.muted),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: AsyncList<Shipment>(
                  items: p.items,
                  error: p.error,
                  onRetry: p.refresh,
                  emptyTitle: 'Ачаа олдсонгүй',
                  emptyHint: p.query.isEmpty && p.filter == null
                      ? 'Одоогоор ачаа бүртгэгдээгүй байна.'
                      : 'Хайлт эсвэл шүүлтээ өөрчилж үзнэ үү.',
                  padding: EdgeInsets.fromLTRB(
                    20,
                    0,
                    20,
                    24 + MediaQuery.paddingOf(context).bottom,
                  ),
                  itemBuilder: (c, s) => _AdminTile(
                    s,
                    onTap: () => c.push('/admin/shipment/${s.id}'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard(
    this.label,
    this.count,
    this.icon, {
    required this.selected,
    required this.onTap,
  });
  final String label;
  final int count;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: selected ? AppColors.dark : AppColors.glass,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: SizedBox(
            height: 112,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 23,
                  color: selected ? Colors.white : AppColors.dark,
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: selected ? Colors.white : AppColors.muted,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    color: selected ? Colors.white : AppColors.dark,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusCountChip extends StatelessWidget {
  const _StatusCountChip(
    this.label,
    this.count, {
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: selected ? AppColors.dark : AppColors.glass,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: selected ? Colors.white : AppColors.dark,
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: selected ? Colors.white : AppColors.dark,
                  ),
                ),
              ],
            ),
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
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.inventory_2_outlined, size: 23),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  s.trackCode,
                  style: AppText.track.copyWith(fontSize: 16),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              StatusChip(s.status),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${s.ownerName ?? '—'} · ${s.ownerPhone ?? '—'}',
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.muted, fontSize: 13),
          ),
          const Divider(height: 22, color: Color(0xFFE8E5E6)),
          Row(
            children: [
              Expanded(
                child: Text(
                  s.weightKg == null ? 'Жин тооцоогүй' : formatKg(s.weightKg!),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
              Text(
                s.price == null ? '—' : formatMnt(s.price!),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right, color: AppColors.muted, size: 19),
            ],
          ),
        ],
      ),
    );
  }
}
