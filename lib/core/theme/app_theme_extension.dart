import 'package:flutter/material.dart';

@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.brand,
    required this.brandSoft,
    required this.ink,
    required this.inkMuted,
    required this.danger,
    required this.dangerSoft,
    required this.surface,
    required this.cardUnread,
    required this.cardRead,
    required this.border,
    required this.skeletonBase,
    required this.skeletonHighlight,
    required this.snackbarBg,
    required this.snackbarAction,
  });

  final Color brand;
  final Color brandSoft;
  final Color ink;
  final Color inkMuted;
  final Color danger;
  final Color dangerSoft;
  final Color surface;
  final Color cardUnread;
  final Color cardRead;
  final Color border;
  final Color skeletonBase;
  final Color skeletonHighlight;
  final Color snackbarBg;
  final Color snackbarAction;

  static const light = AppColors(
    brand: Color(0xFF0891B2),
    brandSoft: Color(0xFFE6F6FA),
    ink: Color(0xFF0F2530),
    inkMuted: Color(0xFF607480),
    danger: Color(0xFFE5484D),
    dangerSoft: Color(0xFFFDECEC),
    surface: Color(0xFFFFFFFF),
    cardUnread: Color(0xFFFFFFFF),
    cardRead: Color(0xFFF8FAFB),
    border: Color(0xFFE4ECF0),
    skeletonBase: Color(0xFFE2E8EE),
    skeletonHighlight: Color(0xFFF1F5F8),
    snackbarBg: Color(0xFF0F2530),
    snackbarAction: Color(0xFFF5B749),
  );

  static const dark = AppColors(
    brand: Color(0xFF22B8CF),
    brandSoft: Color(0xFF103440),
    ink: Color(0xFFEDF4F7),
    inkMuted: Color(0xFF93A8B3),
    danger: Color(0xFFF26469),
    dangerSoft: Color(0xFF3A1B1E),
    surface: Color(0xFF0C181F),
    cardUnread: Color(0xFF13242E),
    cardRead: Color(0xFF0E1B23),
    border: Color(0xFF1F3440),
    skeletonBase: Color(0xFF1B2E38),
    skeletonHighlight: Color(0xFF273F4C),
    snackbarBg: Color(0xFF1A2D38),
    snackbarAction: Color(0xFFF5B749),
  );

  @override
  AppColors copyWith({
    Color? brand,
    Color? brandSoft,
    Color? ink,
    Color? inkMuted,
    Color? danger,
    Color? dangerSoft,
    Color? surface,
    Color? cardUnread,
    Color? cardRead,
    Color? border,
    Color? skeletonBase,
    Color? skeletonHighlight,
    Color? snackbarBg,
    Color? snackbarAction,
  }) {
    return AppColors(
      brand: brand ?? this.brand,
      brandSoft: brandSoft ?? this.brandSoft,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      danger: danger ?? this.danger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      surface: surface ?? this.surface,
      cardUnread: cardUnread ?? this.cardUnread,
      cardRead: cardRead ?? this.cardRead,
      border: border ?? this.border,
      skeletonBase: skeletonBase ?? this.skeletonBase,
      skeletonHighlight: skeletonHighlight ?? this.skeletonHighlight,
      snackbarBg: snackbarBg ?? this.snackbarBg,
      snackbarAction: snackbarAction ?? this.snackbarAction,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      brand: Color.lerp(brand, other.brand, t)!,
      brandSoft: Color.lerp(brandSoft, other.brandSoft, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      cardUnread: Color.lerp(cardUnread, other.cardUnread, t)!,
      cardRead: Color.lerp(cardRead, other.cardRead, t)!,
      border: Color.lerp(border, other.border, t)!,
      skeletonBase: Color.lerp(skeletonBase, other.skeletonBase, t)!,
      skeletonHighlight: Color.lerp(
        skeletonHighlight,
        other.skeletonHighlight,
        t,
      )!,
      snackbarBg: Color.lerp(snackbarBg, other.snackbarBg, t)!,
      snackbarAction: Color.lerp(snackbarAction, other.snackbarAction, t)!,
    );
  }
}

@immutable
class AppSpacing extends ThemeExtension<AppSpacing> {
  const AppSpacing({
    this.xs = 4,
    this.sm = 8,
    this.md = 12,
    this.lg = 16,
    this.xl = 24,
    this.xxl = 32,
    this.cardRadius = 14,
    this.chipRadius = 20,
  });

  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double xxl;
  final double cardRadius;
  final double chipRadius;

  static const standard = AppSpacing();

  @override
  AppSpacing copyWith({
    double? xs,
    double? sm,
    double? md,
    double? lg,
    double? xl,
    double? xxl,
    double? cardRadius,
    double? chipRadius,
  }) {
    return AppSpacing(
      xs: xs ?? this.xs,
      sm: sm ?? this.sm,
      md: md ?? this.md,
      lg: lg ?? this.lg,
      xl: xl ?? this.xl,
      xxl: xxl ?? this.xxl,
      cardRadius: cardRadius ?? this.cardRadius,
      chipRadius: chipRadius ?? this.chipRadius,
    );
  }

  @override
  AppSpacing lerp(ThemeExtension<AppSpacing>? other, double t) {
    if (other is! AppSpacing) return this;
    return AppSpacing(
      xs: _lerpDouble(xs, other.xs, t),
      sm: _lerpDouble(sm, other.sm, t),
      md: _lerpDouble(md, other.md, t),
      lg: _lerpDouble(lg, other.lg, t),
      xl: _lerpDouble(xl, other.xl, t),
      xxl: _lerpDouble(xxl, other.xxl, t),
      cardRadius: _lerpDouble(cardRadius, other.cardRadius, t),
      chipRadius: _lerpDouble(chipRadius, other.chipRadius, t),
    );
  }

  static double _lerpDouble(double a, double b, double t) => a + (b - a) * t;
}

extension ThemeContextX on BuildContext {
  AppColors get appColors =>
      Theme.of(this).extension<AppColors>() ?? AppColors.light;

  AppSpacing get appSpacing =>
      Theme.of(this).extension<AppSpacing>() ?? AppSpacing.standard;

  TextTheme get textTheme => Theme.of(this).textTheme;
}
