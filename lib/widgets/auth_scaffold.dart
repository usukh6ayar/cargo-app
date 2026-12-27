import 'package:flutter/material.dart';

import '../theme.dart';

// nevtreh, burtguuleh delgets ijil zagvartai tul neg dor
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.child,
    required this.footerText,
    required this.footerLink,
    required this.onFooterTap,
    this.showLogo = false,
    this.onBack,
  });

  final String title;
  final Widget child;
  final String footerText;
  final String footerLink;
  final VoidCallback onFooterTap;
  final bool showLogo;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              20,
              16,
              20,
              24 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              if (onBack != null)
                Row(
                  children: [
                    GlassIconButton(
                      tooltip: 'Буцах',
                      onPressed: onBack!,
                      icon: Icons.chevron_left,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.w800,
                          color: AppColors.dark,
                        ),
                      ),
                    ),
                  ],
                ),
              if (showLogo) ...[
                const SizedBox(height: 16),
                const Row(
                  children: [
                    Icon(Icons.inventory_2_outlined, size: 34),
                    SizedBox(width: 10),
                    Text(
                      'Cargo',
                      style: TextStyle(
                        fontSize: 29,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                const Text(
                  'Гадаад ачаагаа хялбар,\nнайдвартай хяна.',
                  style: TextStyle(
                    fontSize: 23,
                    height: 1.24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Захиалга, тээвэр, хүргэлт — нэг апп дотор.',
                  style: TextStyle(color: AppColors.muted, fontSize: 14),
                ),
                const SizedBox(height: 20),
              ] else if (onBack == null)
                const SizedBox(height: 32),
              if (onBack == null)
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.w800,
                    color: AppColors.dark,
                  ),
                ),
              const SizedBox(height: 16),
              child,
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    footerText,
                    style: const TextStyle(color: AppColors.muted),
                  ),
                  TextButton(onPressed: onFooterTap, child: Text(footerLink)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 6),
      child: Text(
        text,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
      ),
    );
  }
}
