import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

class AppColors {
  static const bgTop = Color(0xFFF7F5F6);
  static const bgBottom = Color(0xFFE7E5E8);
  static const dark = Color(0xFF2D2F33);
  static const danger = Color(0xFFC62828);
  static const muted = Color(0xFF74777E);
  static const glass = Color(0xD9FFFFFF);
  static const glassEdge = Color(0xEFFFFFFF);
  static const tint = Color(0xFFF8ECE5);
  static const shadow = Color(0x1F59515C);
}

class AppText {
  // trak kod: tsifr bolgon ijil orgontei, unshihad amar
  static const track = TextStyle(
    fontWeight: FontWeight.w700,
    color: AppColors.dark,
  );
}

ThemeData buildTheme() {
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(20),
    borderSide: BorderSide.none,
  );
  // buh style platform-iin undsen fontoos udamshina
  final text = ThemeData().textTheme;
  final buttonText = text.labelLarge!.copyWith(fontWeight: FontWeight.w600);
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.dark,
      error: AppColors.danger,
    ),
    scaffoldBackgroundColor: Colors.transparent,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: AppColors.dark,
      titleTextStyle: text.titleLarge!.copyWith(
        color: AppColors.dark,
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.78),
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: AppColors.dark, width: 1.3),
      ),
      errorBorder: border.copyWith(
        borderSide: const BorderSide(color: AppColors.danger),
      ),
      focusedErrorBorder: border.copyWith(
        borderSide: const BorderSide(color: AppColors.danger),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.dark,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(19)),
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: Colors.white.withValues(alpha: 0.85),
        foregroundColor: AppColors.dark,
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(19)),
        side: BorderSide.none,
        textStyle: buttonText,
      ),
    ),
  );
}

class GradientBackground extends StatelessWidget {
  const GradientBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.bgTop, AppColors.bgBottom],
        ),
      ),
      child: Stack(
        children: [
          const _Blob(Alignment(-1.2, -0.9), Color(0xFFFFFFFF), 370),
          const _Blob(Alignment(1.2, 0.2), Color(0xFFF1D9CB), 330),
          const _Blob(Alignment(-1.2, 1.1), Color(0xFFDAD9E0), 380),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

// radial gradient = blur filter-gui buduun tolbo (hurdan)
class _Blob extends StatelessWidget {
  const _Blob(this.align, this.color, this.size);
  final Alignment align;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: Align(
          alignment: align,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  color.withValues(alpha: 0.55),
                  color.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.highlight = false,
  });
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final bool highlight;

  static final _radius = BorderRadius.circular(25);

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: _radius,
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 28,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: _radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Material(
            type: MaterialType.transparency,
            child: Ink(
              decoration: BoxDecoration(
                borderRadius: _radius,
                border: Border.all(color: AppColors.glassEdge),
                color: highlight ? null : AppColors.glass,
                gradient: highlight
                    ? const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xF7FFFFFF), Color(0xEAF7EEE9)],
                      )
                    : null,
              ),
              child: InkWell(
                borderRadius: _radius,
                onTap: onTap,
                child: Padding(padding: padding, child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.glass,
        shape: const CircleBorder(side: BorderSide(color: AppColors.glassEdge)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox.square(
            dimension: 44,
            child: Icon(icon, size: 20, color: AppColors.dark),
          ),
        ),
      ),
    );
  }
}

// dialog-iin ard delgets buduun, tsenhertsen haragdana (liquid glass)
Future<T?> showGlassDialog<T>(BuildContext context, WidgetBuilder builder) {
  return showDialog<T>(
    context: context,
    barrierColor: const Color(0x55323439),
    builder: (c) => BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
      child: builder(c),
    ),
  );
}
