import 'package:flutter/material.dart';

import '../theme.dart';

// jagsaalt bolgon loading / error / empty / data 4 tolovtei
class AsyncList<T> extends StatelessWidget {
  const AsyncList({
    super.key,
    required this.items,
    required this.error,
    required this.onRetry,
    required this.itemBuilder,
    this.emptyTitle = 'Ачаа алга',
    this.emptyHint = '«+» товчийг дарж эхний ачаагаа нэмээрэй.',
    this.padding = const EdgeInsets.fromLTRB(20, 0, 20, 100),
  });

  final List<T>? items;
  final String? error;
  final Future<void> Function() onRetry;
  final Widget Function(BuildContext, T) itemBuilder;
  final String emptyTitle;
  final String emptyHint;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final list = items;
    if (error != null) {
      return StateView(
        icon: Icons.wifi_off,
        title: 'Алдаа гарлаа',
        hint: 'Интернэт холболтоо шалгаад дахин оролдоно уу.',
        action: OutlinedButton(
          style: OutlinedButton.styleFrom(minimumSize: const Size(160, 44)),
          onPressed: onRetry,
          child: const Text('Дахин оролдох'),
        ),
      );
    }
    // dahin achaalj baihad huuchin jagsaalt haragdsaar baina
    if (list == null) {
      return const StateView(icon: null, title: 'Ачаалж байна...');
    }
    if (list.isEmpty) {
      return StateView(
        icon: Icons.inventory_2_outlined,
        title: emptyTitle,
        hint: emptyHint,
        // hooson jagsaaltiig dooshoo tatah bolomjgui tul tovchoor shinechilne
        action: OutlinedButton(
          style: OutlinedButton.styleFrom(minimumSize: const Size(160, 44)),
          onPressed: onRetry,
          child: const Text('Шинэчлэх'),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: onRetry,
      child: ListView.separated(
        padding: padding,
        itemCount: list.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (c, i) => itemBuilder(c, list[i]),
      ),
    );
  }
}

// achaalj baina, aldaa, hooson gesen tolviin neg zagvar
class StateView extends StatelessWidget {
  const StateView({
    super.key,
    required this.icon,
    required this.title,
    this.hint,
    this.action,
  });

  final IconData? icon; // null = spinner
  final String title;
  final String? hint;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: Colors.white,
                child: icon == null
                    ? const SizedBox.square(
                        dimension: 26,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: AppColors.dark,
                        ),
                      )
                    : Icon(icon, color: AppColors.dark),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (hint != null) ...[
                const SizedBox(height: 6),
                Text(
                  hint!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.muted),
                ),
              ],
              if (action != null) ...[const SizedBox(height: 16), action!],
            ],
          ),
        ),
      ),
    );
  }
}
