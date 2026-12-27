import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme.dart';

// butsah tovchtoi delgets: form, delgerengui
class PageScaffold extends StatelessWidget {
  const PageScaffold({
    super.key,
    required this.title,
    required this.body,
    this.bottom,
  });

  final String title;
  final Widget body;
  final Widget? bottom; // dood hesgiin tovchnuud

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 15, 20, 18),
                child: Row(
                  children: [
                    GlassIconButton(
                      tooltip: 'Буцах',
                      onPressed: () => context.pop(),
                      icon: Icons.chevron_left,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(child: body),
            ],
          ),
        ),
        bottomNavigationBar: bottom == null
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: bottom,
                ),
              ),
      ),
    );
  }
}

Future<bool> confirmDelete(BuildContext context) async {
  final ok = await showGlassDialog<bool>(
    context,
    (c) => Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Устгах уу?',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFD5DEEC)),
                    ),
                    onPressed: () => Navigator.pop(c, false),
                    child: const Text('Үгүй'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.danger,
                    ),
                    onPressed: () => Navigator.pop(c, true),
                    child: const Text('Тийм'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  // gadna darj haaval null irne -> ustgahgui
  return ok ?? false;
}
