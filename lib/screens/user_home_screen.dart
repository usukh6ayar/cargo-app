import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/pricing.dart';
import '../models/shipment.dart';
import '../providers/auth_provider.dart';
import '../providers/user_shipments_provider.dart';
import '../theme.dart';
import '../widgets/async_list.dart';
import '../widgets/status_chip.dart';

class UserHomeScreen extends StatelessWidget {
  const UserHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final shipments = context.watch<UserShipmentsProvider>();
    return GradientBackground(
      child: Scaffold(
        appBar: AppBar(
          title: Text(user?.name ?? ''),
          actions: const [LogoutButton(), SizedBox(width: 8)],
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: _TotalCard(shipments),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                'Миний ачаа',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            Expanded(
              child: AsyncList<Shipment>(
                items: shipments.items,
                error: shipments.error,
                onRetry: shipments.load,
                itemBuilder: (c, s) => ShipmentTile(
                  s,
                  onTap: () => c.push('/user/shipment/${s.id}'),
                ),
              ),
            ),
          ],
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButton: FloatingActionButton(
          tooltip: 'Ачаа нэмэх',
          backgroundColor: AppColors.dark,
          foregroundColor: Colors.white,
          shape: const CircleBorder(),
          onPressed: () => context.push('/user/new'),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard(this.p);
  final UserShipmentsProvider p;

  @override
  Widget build(BuildContext context) {
    var amount = '—';
    String caption;
    if (p.error != null) {
      caption = 'Мэдээлэл аваагүй';
    } else if (p.items == null) {
      caption = 'Тооцоолж байна';
    } else if (p.unpaidCount == 0) {
      amount = '0 ₮';
      caption = 'Олгогдоогүй ачаа байхгүй';
    } else {
      amount = formatMnt(p.unpaidTotal);
      caption = 'Олгогдоогүй ${p.unpaidCount} ачаа';
    }
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Нийт төлбөр', style: TextStyle(color: AppColors.muted)),
          const SizedBox(height: 4),
          Text(
            amount,
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            caption,
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class ShipmentTile extends StatelessWidget {
  const ShipmentTile(this.s, {super.key, required this.onTap});
  final Shipment s;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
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
                  s.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.muted),
                ),
              ),
              Text(
                s.price == null ? '—' : formatMnt(s.price!),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 12),
          StatusProgress(s.status),
        ],
      ),
    );
  }
}

class LogoutButton extends StatelessWidget {
  const LogoutButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      tooltip: 'Гарах',
      onPressed: () => context.read<AuthProvider>().logout(),
      icon: const Icon(Icons.logout),
    );
  }
}
