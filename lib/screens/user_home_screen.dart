import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/format.dart';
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
        floatingActionButton: FloatingActionButton(
          tooltip: 'Ачаа нэмэх',
          onPressed: () => context.push('/user/new'),
          backgroundColor: AppColors.dark,
          foregroundColor: Colors.white,
          shape: const CircleBorder(),
          child: const Icon(Icons.add, size: 30),
        ),
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Сайн байна уу,',
                            style: TextStyle(
                              color: AppColors.muted,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            user?.name ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 29,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const LogoutButton(),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _TotalCard(shipments),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 14),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Миний ачаа',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (shipments.items != null)
                      Text(
                        '${shipments.items!.length} ачаа',
                        style: const TextStyle(color: AppColors.muted),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: AsyncList<Shipment>(
                  items: shipments.items,
                  error: shipments.error,
                  onRetry: shipments.refresh,
                  emptyHint: 'Баруун доод булангийн + товчийг дарж эхний ачаагаа бүртгээрэй.',
                  padding: EdgeInsets.fromLTRB(
                    20,
                    0,
                    20,
                    100 + MediaQuery.paddingOf(context).bottom,
                  ),
                  itemBuilder: (c, s) => ShipmentTile(
                    s,
                    onTap: () => c.push('/user/shipment/${s.id}'),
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
    } else if (p.undeliveredCount == 0) {
      amount = '0 ₮';
      caption = 'Олгогдоогүй ачаа байхгүй';
    } else {
      amount = formatMnt(p.undeliveredTotal);
      caption =
          'Олгогдоогүй ${p.undeliveredCount} ачаа'
          '${p.unpricedUndeliveredCount == 0 ? '' : ' · Үнэ тооцоогүй ${p.unpricedUndeliveredCount}'}';
    }
    return Container(
      height: 184,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(31),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF383A40), Color(0xFF26282C)],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x3334363C),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -32,
            bottom: -90,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0x24FFFFFF), width: 24),
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: 18,
            child: Container(
              width: 65,
              height: 65,
              decoration: BoxDecoration(
                color: const Color(0x28FFFFFF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.inventory_2_outlined,
                color: Colors.white,
                size: 32,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Нийт төлбөр',
                style: TextStyle(color: Color(0xFFCACBD0), fontSize: 15),
              ),
              const SizedBox(height: 10),
              Text(
                amount,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 37,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                caption,
                style: const TextStyle(color: Color(0xFFD7D8DC), fontSize: 13),
              ),
            ],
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: const Color(0xFFF8F7F7),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(Icons.inventory_2_outlined, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.trackCode,
                  style: AppText.track.copyWith(fontSize: 16),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  s.weightKg == null
                      ? s.description
                      : '${s.description} · ${formatKg(s.weightKg!)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              StatusChip(s.status),
              const SizedBox(height: 7),
              Text(
                s.price == null ? '—' : formatMnt(s.price!),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class LogoutButton extends StatelessWidget {
  const LogoutButton({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassIconButton(
      tooltip: 'Гарах',
      onPressed: () => context.read<AuthProvider>().logout(),
      icon: Icons.logout_rounded,
    );
  }
}
