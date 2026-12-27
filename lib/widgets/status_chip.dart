import 'package:flutter/material.dart';

import '../core/shipment_status.dart';
import '../theme.dart';

Color statusColor(ShipmentStatus s) => switch (s) {
  ShipmentStatus.registered => const Color(0xFF9A9CA2),
  ShipmentStatus.inWarehouse => const Color(0xFFF1993E),
  ShipmentStatus.inTransit => const Color(0xFF4A8DE0),
  ShipmentStatus.arrivedUb => const Color(0xFF9C77CE),
  ShipmentStatus.delivered => const Color(0xFF4DA56E),
};

class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});
  final ShipmentStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: statusColor(status).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(radius: 3.5, backgroundColor: statusColor(status)),
          const SizedBox(width: 6),
          Text(
            status.label,
            style: const TextStyle(fontSize: 12, color: AppColors.dark),
          ),
        ],
      ),
    );
  }
}

// 5 heseg: hed dehi shatandaa baigaag haruulna
class StatusProgress extends StatelessWidget {
  const StatusProgress(this.status, {super.key});
  final ShipmentStatus status;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '${status.index + 1}/${ShipmentStatus.values.length} үе шат',
              style: const TextStyle(fontSize: 11, color: AppColors.muted),
            ),
            const Spacer(),
            Text(
              status.label,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            for (var i = 0; i < ShipmentStatus.values.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: Container(
                  height: 3,
                  decoration: BoxDecoration(
                    color: i <= status.index
                        ? AppColors.dark
                        : const Color(0xFFD5DEEC),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
