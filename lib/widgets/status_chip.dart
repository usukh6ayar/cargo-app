import 'package:flutter/material.dart';

import '../core/shipment_status.dart';
import '../theme.dart';

Color statusColor(ShipmentStatus s) => switch (s) {
  ShipmentStatus.registered => const Color(0xFF9AA3AF),
  ShipmentStatus.inWarehouse => const Color(0xFFF2A516),
  ShipmentStatus.inTransit => const Color(0xFF2F6FE4),
  ShipmentStatus.arrivedUb => const Color(0xFF8B4FD8),
  ShipmentStatus.delivered => const Color(0xFF22A55B),
};

class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});
  final ShipmentStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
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
    return Row(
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
    );
  }
}
