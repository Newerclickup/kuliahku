import 'package:material_ui/material_ui.dart';

/// Konfigurasi tema terpusat "Fresh Emerald & Teal" berbasis Material 3
/// (Light & Dark) dengan tipografi lokal Plus Jakarta Sans.
abstract final class AppTheme {
  static const String fontFamily = 'PlusJakartaSans';

  /// Fitur tipografi tabular agar angka Rupiah, jam, countdown, dan statistik sejajar rapi.
  static const List<FontFeature> tabularFigures = [
    FontFeature.tabularFigures(),
  ];

  // Palet Light Mode — Fresh Emerald & Teal
  static const Color _lightPrimary = Color(0xFF0D9488); // Teal 600
  static const Color _lightOnPrimary = Color(0xFFFFFFFF);
  static const Color _lightPrimaryContainer = Color(0xFFCCFBF1); // Teal 100
  static const Color _lightOnPrimaryContainer = Color(0xFF115E59);
  static const Color _lightSecondary = Color(0xFF059669); // Emerald 600
  static const Color _lightOnSecondary = Color(0xFFFFFFFF);
  static const Color _lightSecondaryContainer = Color(0xFFD1FAE5);
  static const Color _lightOnSecondaryContainer = Color(0xFF065F46);
  static const Color _lightTertiary = Color(0xFFD97706); // Amber 600
  static const Color _lightOnTertiary = Color(0xFFFFFFFF);
  static const Color _lightTertiaryContainer = Color(0xFFFEF3C7);
  static const Color _lightOnTertiaryContainer = Color(0xFF92400E);
  static const Color _lightScaffoldBg = Color(0xFFF2F7F6);
  static const Color _lightSurface = Color(0xFFFFFFFF);
  static const Color _lightOnSurface = Color(0xFF0F172A);
  static const Color _lightOnSurfaceVariant = Color(0xFF475569);
  static const Color _lightOutline = Color(0xFF94A3B8);
  static const Color _lightOutlineVariant = Color(0xFFE2ECEA);
  static const Color _lightError = Color(0xFFDC2626);
  static const Color _lightErrorContainer = Color(0xFFFEE2E2);
  static const Color _lightOnErrorContainer = Color(0xFF991B1B);

  // Palet Dark Mode — Deep Forest Emerald & Teal
  static const Color _darkPrimary = Color(0xFF2DD4BF); // Teal 400
  static const Color _darkOnPrimary = Color(0xFF042F2E);
  static const Color _darkPrimaryContainer = Color(0xFF134E4A);
  static const Color _darkOnPrimaryContainer = Color(0xFFCCFBF1);
  static const Color _darkSecondary = Color(0xFF34D399); // Emerald 400
  static const Color _darkOnSecondary = Color(0xFF022C22);
  static const Color _darkSecondaryContainer = Color(0xFF064E3B);
  static const Color _darkOnSecondaryContainer = Color(0xFFD1FAE5);
  static const Color _darkTertiary = Color(0xFFFBBF24);
  static const Color _darkOnTertiary = Color(0xFF451A03);
  static const Color _darkTertiaryContainer = Color(0xFF451A03);
  static const Color _darkOnTertiaryContainer = Color(0xFFFEF3C7);
  static const Color _darkScaffoldBg = Color(0xFF0B1312);
  static const Color _darkSurface = Color(0xFF14211F);
  static const Color _darkNavBarBg = Color(0xFF101B19);
  static const Color _darkOnSurface = Color(0xFFF0FDFB);
  static const Color _darkOnSurfaceVariant = Color(0xFF99B3AE);
  static const Color _darkOutline = Color(0xFF4B6863);
  static const Color _darkOutlineVariant = Color(0xFF1F3330);
  static const Color _darkError = Color(0xFFF87171);
  static const Color _darkOnError = Color(0xFF450A0A);
  static const Color _darkErrorContainer = Color(0xFF7F1D1D);
  static const Color _darkOnErrorContainer = Color(0xFFFEE2E2);

  /// Gradien utama Hero Card Fresh Emerald (`#0F766E` -> `#0D9488` -> `#059669`).
  static const LinearGradient emeraldHeroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF0F766E),
      Color(0xFF0D9488),
      Color(0xFF059669),
    ],
  );

  /// Gradien Hero Saldo Keuangan (`#0F766E` -> `#0D9488`).
  static const LinearGradient emeraldSaldoGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF0F766E),
      Color(0xFF0D9488),
    ],
  );

  /// Soft diffuse shadow standar untuk kartu di Light Mode.
  static List<BoxShadow> softCardShadow(Brightness brightness) {
    if (brightness == Brightness.dark) return const [];
    return [
      BoxShadow(
        color: const Color(0xFF0F172A).withValues(alpha: 0.05),
        blurRadius: 16,
        offset: const Offset(0, 4),
      ),
    ];
  }

  /// Dekorasi permukaan kartu terpadu (putih bersih + border super halus + soft shadow).
  static BoxDecoration softCardDecoration(
    BuildContext context, {
    Color? color,
    Color? borderColor,
    double borderWidth = 1,
    double radius = 18,
    Gradient? gradient,
    bool withShadow = true,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return BoxDecoration(
      color: gradient == null ? (color ?? colorScheme.surface) : null,
      gradient: gradient,
      borderRadius: BorderRadius.circular(radius),
      border: gradient == null
          ? Border.all(
              color: borderColor ??
                  colorScheme.outlineVariant.withValues(alpha: 0.45),
              width: borderWidth,
            )
          : null,
      boxShadow: withShadow
          ? (gradient != null
              ? [
                  BoxShadow(
                    color: const Color(0xFF0D9488).withValues(
                      alpha: isDark ? 0.22 : 0.24,
                    ),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ]
              : softCardShadow(theme.brightness))
          : const [],
    );
  }

  static ThemeData get light => _buildTheme(Brightness.light);

  static ThemeData get dark => _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    final colorScheme = isDark
        ? const ColorScheme(
            brightness: Brightness.dark,
            primary: _darkPrimary,
            onPrimary: _darkOnPrimary,
            primaryContainer: _darkPrimaryContainer,
            onPrimaryContainer: _darkOnPrimaryContainer,
            secondary: _darkSecondary,
            onSecondary: _darkOnSecondary,
            secondaryContainer: _darkSecondaryContainer,
            onSecondaryContainer: _darkOnSecondaryContainer,
            tertiary: _darkTertiary,
            onTertiary: _darkOnTertiary,
            tertiaryContainer: _darkTertiaryContainer,
            onTertiaryContainer: _darkOnTertiaryContainer,
            error: _darkError,
            onError: _darkOnError,
            errorContainer: _darkErrorContainer,
            onErrorContainer: _darkOnErrorContainer,
            surface: _darkSurface,
            onSurface: _darkOnSurface,
            onSurfaceVariant: _darkOnSurfaceVariant,
            outline: _darkOutline,
            outlineVariant: _darkOutlineVariant,
            surfaceContainerLowest: _darkScaffoldBg,
            surfaceContainerLow: _darkSurface,
            surfaceContainer: Color(0xFF182725),
            surfaceContainerHigh: Color(0xFF1E302D),
            surfaceContainerHighest: Color(0xFF263C39),
          )
        : const ColorScheme(
            brightness: Brightness.light,
            primary: _lightPrimary,
            onPrimary: _lightOnPrimary,
            primaryContainer: _lightPrimaryContainer,
            onPrimaryContainer: _lightOnPrimaryContainer,
            secondary: _lightSecondary,
            onSecondary: _lightOnSecondary,
            secondaryContainer: _lightSecondaryContainer,
            onSecondaryContainer: _lightOnSecondaryContainer,
            tertiary: _lightTertiary,
            onTertiary: _lightOnTertiary,
            tertiaryContainer: _lightTertiaryContainer,
            onTertiaryContainer: _lightOnTertiaryContainer,
            error: _lightError,
            onError: Colors.white,
            errorContainer: _lightErrorContainer,
            onErrorContainer: _lightOnErrorContainer,
            surface: _lightSurface,
            onSurface: _lightOnSurface,
            onSurfaceVariant: _lightOnSurfaceVariant,
            outline: _lightOutline,
            outlineVariant: _lightOutlineVariant,
            surfaceContainerLowest: Color(0xFFFFFFFF),
            surfaceContainerLow: _lightSurface,
            surfaceContainer: Color(0xFFF8FBFA),
            surfaceContainerHigh: Color(0xFFEEF5F3),
            surfaceContainerHighest: Color(0xFFE2ECEA),
          );

    final scaffoldBg = isDark ? _darkScaffoldBg : _lightScaffoldBg;
    final cardBg = isDark ? _darkSurface : _lightSurface;
    final navBarBg = isDark ? _darkNavBarBg : _lightSurface;

    final baseTextTheme =
        (isDark ? Typography.material2021().white : Typography.material2021().black)
            .apply(
              fontFamily: fontFamily,
              bodyColor: colorScheme.onSurface,
              displayColor: colorScheme.onSurface,
            );

    final textTheme = baseTextTheme.copyWith(
      headlineMedium: baseTextTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
      ),
      headlineSmall: baseTextTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
      ),
      titleLarge: baseTextTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
      titleMedium: baseTextTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.15,
      ),
      titleSmall: baseTextTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w700,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: fontFamily,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: scaffoldBg,
      cardColor: cardBg,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        surfaceTintColor: Colors.transparent,
        backgroundColor: scaffoldBg,
        foregroundColor: colorScheme.onSurface,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: navBarBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: colorScheme.primaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: colorScheme.primary, size: 24);
          }
          return IconThemeData(color: colorScheme.onSurfaceVariant, size: 23);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return TextStyle(
              fontFamily: fontFamily,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: colorScheme.primary,
            );
          }
          return TextStyle(
            fontFamily: fontFamily,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: colorScheme.onSurfaceVariant,
          );
        }),
      ),
      cardTheme: CardThemeData(
        elevation: isDark ? 0 : 1.5,
        shadowColor: const Color(0xFF0F172A).withValues(alpha: 0.08),
        surfaceTintColor: Colors.transparent,
        color: cardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
        margin: EdgeInsets.zero,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: cardBg,
        selectedColor: colorScheme.primaryContainer,
        showCheckmark: false,
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.55),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
        labelStyle: textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurfaceVariant,
        ),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: colorScheme.onPrimaryContainer,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant.withValues(alpha: 0.7),
        thickness: 1,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cardBg,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardBg,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? colorScheme.surfaceContainer : colorScheme.surfaceContainer,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return colorScheme.primaryContainer;
            }
            return colorScheme.surfaceContainer;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return colorScheme.onPrimaryContainer;
            }
            return colorScheme.onSurfaceVariant;
          }),
          side: WidgetStatePropertyAll(
            BorderSide(
              color: colorScheme.outlineVariant.withValues(alpha: 0.7),
            ),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor:
            isDark ? const Color(0xFF14B8A6) : _lightPrimary,
        foregroundColor: Colors.white,
        elevation: 3,
        highlightElevation: 5,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}

/// Wadah kartu terpadu dengan permukaan bersih, border sangat halus,
/// dan *soft diffuse shadow* di Light Mode agar bebas dari *border syndrome*.
class AppSurfaceCard extends StatelessWidget {
  const AppSurfaceCard({
    super.key,
    required this.child,
    this.color,
    this.borderColor,
    this.borderWidth = 1,
    this.radius = 18,
    this.gradient,
    this.onTap,
    this.tapKey,
    this.padding,
    this.withShadow = true,
  });

  final Widget child;
  final Color? color;
  final Color? borderColor;
  final double borderWidth;
  final double radius;
  final Gradient? gradient;
  final VoidCallback? onTap;
  final Key? tapKey;
  final EdgeInsetsGeometry? padding;
  final bool withShadow;

  @override
  Widget build(BuildContext context) {
    final content = padding != null
        ? Padding(padding: padding!, child: child)
        : child;

    return Container(
      decoration: AppTheme.softCardDecoration(
        context,
        color: color,
        borderColor: borderColor,
        borderWidth: borderWidth,
        radius: radius,
        gradient: gradient,
        withShadow: withShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Material(
          type: MaterialType.transparency,
          child: onTap != null
              ? InkWell(
                  key: tapKey,
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(radius),
                  child: content,
                )
              : content,
        ),
      ),
    );
  }
}
