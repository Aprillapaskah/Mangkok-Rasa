import 'package:flutter/material.dart';
import 'mangkok_brand_colors.dart';

/// Shared layout, app bar, and action tiles aligned with login / kasir dasbor.
abstract final class MangkokUi {
  static BoxDecoration get bodyGradientDecoration => const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            MangkokBrandColors.surface,
            MangkokBrandColors.black,
          ],
        ),
      );

  static PreferredSizeWidget appBarDivider() => PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(
          height: 1,
          color: MangkokBrandColors.orange.withValues(alpha: 0.15),
        ),
      );

  static AppBar appBar({
    required String title,
    Widget? leading,
    List<Widget>? actions,
    PreferredSizeWidget? bottom,
    bool automaticallyImplyLeading = true,
    bool centerTitle = true,
    Color titleColor = MangkokBrandColors.cream,
  }) {
    return AppBar(
      backgroundColor: MangkokBrandColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: centerTitle,
      foregroundColor: MangkokBrandColors.cream,
      automaticallyImplyLeading: automaticallyImplyLeading,
      leading: leading,
      actions: actions,
      title: Text(
        title,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w600,
          color: titleColor,
        ),
      ),
      bottom: bottom ?? appBarDivider(),
    );
  }

  static Widget bodyGradient({required Widget child}) {
    return Container(
      decoration: bodyGradientDecoration,
      child: child,
    );
  }

  static Widget loadingScaffold() {
    return Scaffold(
      backgroundColor: MangkokBrandColors.black,
      body: bodyGradient(
        child: const Center(
          child: CircularProgressIndicator(
            color: MangkokBrandColors.orange,
          ),
        ),
      ),
    );
  }

  static InputDecoration textFieldDecoration({
    String? hintText,
    String? labelText,
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) {
    final base = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(
        color: MangkokBrandColors.cream.withValues(alpha: 0.2),
      ),
    );
    return InputDecoration(
      hintText: hintText,
      labelText: labelText,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      hintStyle: TextStyle(
        fontFamily: 'Poppins',
        color: MangkokBrandColors.cream.withValues(alpha: 0.45),
        fontSize: 14,
      ),
      labelStyle: TextStyle(
        fontFamily: 'Poppins',
        color: MangkokBrandColors.cream.withValues(alpha: 0.75),
        fontSize: 14,
      ),
      floatingLabelStyle: const TextStyle(
        fontFamily: 'Poppins',
        color: MangkokBrandColors.orange,
      ),
      filled: true,
      fillColor: MangkokBrandColors.black.withValues(alpha: 0.35),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: base,
      enabledBorder: base,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: MangkokBrandColors.orange,
          width: 1.5,
        ),
      ),
    );
  }

  static ThemeData darkFormTheme(BuildContext context) {
    final base = Theme.of(context);
    return base.copyWith(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: Colors.transparent,
      canvasColor: MangkokBrandColors.card,
      textTheme: base.textTheme.apply(
        bodyColor: MangkokBrandColors.cream,
        displayColor: MangkokBrandColors.cream,
      ),
      colorScheme: base.colorScheme.copyWith(
        brightness: Brightness.dark,
        primary: MangkokBrandColors.orange,
        onPrimary: MangkokBrandColors.cream,
        surface: MangkokBrandColors.card,
        onSurface: MangkokBrandColors.cream,
        secondary: MangkokBrandColors.yellow,
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return MangkokBrandColors.orange;
          }
          return MangkokBrandColors.cream.withValues(alpha: 0.55);
        }),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return MangkokBrandColors.cream;
          }
          return MangkokBrandColors.cream.withValues(alpha: 0.45);
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return MangkokBrandColors.orange.withValues(alpha: 0.55);
          }
          return MangkokBrandColors.surface;
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: MangkokBrandColors.black.withValues(alpha: 0.35),
        hintStyle: TextStyle(
          color: MangkokBrandColors.cream.withValues(alpha: 0.45),
          fontFamily: 'Poppins',
        ),
        labelStyle: TextStyle(
          color: MangkokBrandColors.cream.withValues(alpha: 0.75),
          fontFamily: 'Poppins',
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: MangkokBrandColors.cream.withValues(alpha: 0.2),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: MangkokBrandColors.cream.withValues(alpha: 0.2),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: MangkokBrandColors.orange,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}

/// Kartu aksi seperti grid di dasbor kasir.
class MangkokActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback? onTap;

  const MangkokActionCard({
    super.key,
    required this.icon,
    required this.title,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        final maxH = constraints.maxHeight;
        final hasBoundedWidth = maxW.isFinite && maxW < double.infinity;
        final hasBoundedHeight = maxH.isFinite && maxH < double.infinity;

        Widget inkChild = Ink(
          decoration: BoxDecoration(
            color: MangkokBrandColors.card,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: MangkokBrandColors.orange.withValues(alpha: 0.32),
            ),
            boxShadow: [
              BoxShadow(
                color: MangkokBrandColors.orange.withValues(alpha: 0.1),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.max,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      MangkokBrandColors.orange.withValues(alpha: 0.9),
                      MangkokBrandColors.orangeDeep,
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: MangkokBrandColors.orange.withValues(alpha: 0.35),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  icon,
                  size: 32,
                  color: MangkokBrandColors.cream,
                ),
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    color: MangkokBrandColors.cream,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );

        if (hasBoundedWidth) {
          inkChild = SizedBox(width: maxW, child: inkChild);
        }
        if (hasBoundedHeight) {
          inkChild = SizedBox(height: maxH, child: inkChild);
        }

        return Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: onTap ??
                () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: MangkokBrandColors.card,
                      content: Text(
                        '$title dibuka',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          color: MangkokBrandColors.cream,
                        ),
                      ),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
            child: inkChild,
          ),
        );
      },
    );
  }
}

class MangkokGradientButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool busy;

  const MangkokGradientButton({
    super.key,
    required this.label,
    this.onPressed,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: busy ? null : onPressed,
        borderRadius: BorderRadius.circular(999),
        child: Ink(
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            gradient: LinearGradient(
              colors: onPressed == null || busy
                  ? [
                      MangkokBrandColors.cream.withValues(alpha: 0.25),
                      MangkokBrandColors.cream.withValues(alpha: 0.15),
                    ]
                  : const [
                      MangkokBrandColors.orange,
                      MangkokBrandColors.orangeDeep,
                    ],
            ),
            boxShadow: onPressed == null || busy
                ? null
                : [
                    BoxShadow(
                      color: MangkokBrandColors.orange.withValues(alpha: 0.42),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
          ),
          child: Center(
            child: busy
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: MangkokBrandColors.cream,
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          color: onPressed == null
                              ? MangkokBrandColors.cream.withValues(alpha: 0.45)
                              : MangkokBrandColors.cream,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
