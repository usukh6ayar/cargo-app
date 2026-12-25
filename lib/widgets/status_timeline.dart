import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/shipment_status.dart';
import '../models/status_event.dart';
import '../theme.dart';

// 5 shatiig bugdiig haruulna, hureegui shat "—"
class StatusTimeline extends StatelessWidget {
  const StatusTimeline({
    super.key,
    required this.history,
    required this.current,
  });

  final List<StatusEvent> history;
  final ShipmentStatus current;

  static const _off = Color(0xFFC3CCDB);

  @override
  Widget build(BuildContext context) {
    final reachedAt = {for (final e in history) e.status: e.changedAt};
    const steps = ShipmentStatus.values;
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 20,
                  child: Column(
                    children: [
                      _Dot(filled: reachedAt.containsKey(steps[i])),
                      if (i < steps.length - 1)
                        Expanded(
                          child: Container(
                            width: 2,
                            color: reachedAt.containsKey(steps[i + 1])
                                ? AppColors.dark
                                : _off,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            steps[i].label,
                            style: TextStyle(
                              fontWeight: steps[i] == current
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              color: reachedAt.containsKey(steps[i])
                                  ? AppColors.dark
                                  : AppColors.muted,
                            ),
                          ),
                        ),
                        Text(
                          reachedAt[steps[i]] == null
                              ? '—'
                              : formatDateMn(reachedAt[steps[i]]!),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.filled});
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      margin: const EdgeInsets.only(top: 4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? AppColors.dark : Colors.white,
        border: Border.all(
          color: filled ? AppColors.dark : StatusTimeline._off,
          width: 1.5,
        ),
      ),
    );
  }
}
