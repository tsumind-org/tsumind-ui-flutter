// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/tsu_nav_theme.dart' show tsuContrast;

/// Màu và giá trị hiệu ứng của chuẩn giao diện app TsuMIND - tsumind-standards `DESIGN_SYSTEM.md` mục 5.1,
/// ADR-0033, khối `app` của `design-tokens.json` (phiếu HD-0138).
///
/// Giá trị bo góc, bóng, kính, viền sáng nút nằm CỐ ĐỊNH ở đây: repo app KHÔNG tự đặt lại (mục 5.1).
/// Chỉ màu chính khác nhau giữa các app; [TsuAppColors.fromScheme] nhận màu bất kỳ (màu hệ thống, màu tự chọn, OLED, Yaru)
/// và tự chọn màu chữ trên nút sao cho đủ 4.5:1 ở MỌI điểm của gradient.
@immutable
class TsuAppColors {
  const TsuAppColors({
    required this.brightness,
    required this.primary,
    required this.primaryFrom,
    required this.primaryTo,
    required this.onPrimary,
    required this.primaryShadow,
    required this.surface,
    required this.border,
    required this.borderControl,
    required this.textPrimary,
    required this.textSecondary,
    required this.danger,
    required this.onDanger,
    required this.focusRing,
  });

  /// Bộ màu mặc định của bộ quy ước (màu chính `tsumind`), Sáng hoặc Tối.
  factory TsuAppColors.tokens(Brightness brightness) =>
      TsuAppColors.fromPrimary(
        brightness == Brightness.light
            ? const Color(0xFF0868C4)
            : const Color(0xFF38BDF8),
        brightness,
      );

  /// Màu chính [primary] bất kỳ trên nền trung tính của bộ quy ước.
  factory TsuAppColors.fromPrimary(Color primary, Brightness brightness) {
    final light = brightness == Brightness.light;
    return TsuAppColors._derive(
      brightness: brightness,
      primary: primary,
      surface: light ? const Color(0xFFF8FAFC) : const Color(0xFF0F1114),
      border: light ? const Color(0xFFD5DBE3) : const Color(0xFF22272F),
      borderControl: light ? const Color(0xFF64748B) : const Color(0xFF6E6E6E),
      textPrimary: light ? const Color(0xFF0A0A0A) : const Color(0xFFEDEDED),
      textSecondary: light ? const Color(0xFF334155) : const Color(0xFFB4B4B4),
      danger: light ? const Color(0xFFDC2626) : const Color(0xFFF87171),
    );
  }

  /// Lấy mọi màu từ [ColorScheme] của app; [primary] (nếu có) thay `scheme.primary`.
  factory TsuAppColors.fromScheme(ColorScheme scheme, {Color? primary}) =>
      TsuAppColors._derive(
        brightness: scheme.brightness,
        primary: primary ?? scheme.primary,
        surface: scheme.surface,
        border: scheme.outlineVariant,
        borderControl: scheme.outline,
        textPrimary: scheme.onSurface,
        textSecondary: scheme.onSurfaceVariant,
        danger: scheme.error,
      );

  factory TsuAppColors._derive({
    required Brightness brightness,
    required Color primary,
    required Color surface,
    required Color border,
    required Color borderControl,
    required Color textPrimary,
    required Color textSecondary,
    required Color danger,
  }) {
    final opaque = primary.withValues(alpha: 1);
    final on = _bestOn(opaque);
    // Chữ sáng ⇒ gradient tối dần xuống dưới; chữ tối ⇒ sáng dần lên trên: độ tương phản chỉ tăng so với [primary].
    final lightText = on == _white;
    final from = lightText ? opaque : _shift(opaque, 0.12);
    final to = lightText ? _shift(opaque, -0.13) : opaque;
    return TsuAppColors(
      brightness: brightness,
      primary: opaque,
      primaryFrom: from,
      primaryTo: to,
      onPrimary: on,
      primaryShadow: opaque.withValues(alpha: 0.26),
      surface: surface,
      border: border,
      borderControl: borderControl,
      textPrimary: textPrimary,
      textSecondary: textSecondary,
      danger: danger,
      onDanger: _bestOn(danger),
      focusRing: opaque,
    );
  }

  final Brightness brightness;
  final Color primary;

  /// Hai đầu gradient dọc của nút chính (`primary-from` → `primary-to`).
  final Color primaryFrom;
  final Color primaryTo;

  /// Chữ trên nút chính; đạt ≥ 4.5:1 trên cả [primaryFrom] và [primaryTo].
  final Color onPrimary;
  final Color primaryShadow;
  final Color surface;
  final Color border;
  final Color borderControl;
  final Color textPrimary;
  final Color textSecondary;
  final Color danger;
  final Color onDanger;
  final Color focusRing;

  bool get isLight => brightness == Brightness.light;

  /// Nền kính (`app.<chế độ>.glass`): bề mặt trộn 82 % độ đục.
  Color get glass => surface.withValues(alpha: 0.82);

  /// Viền kính (`app.<chế độ>.glass-border`).
  Color get glassBorder =>
      isLight ? const Color(0xCCFFFFFF) : const Color(0x1AFFFFFF);

  /// Viền sáng trong 1px của nút chính (`app.*.button-edge`).
  Color get buttonEdge => const Color(0x61FFFFFF);

  /// `shadow-sm` cho thẻ, nút phụ.
  List<BoxShadow> get shadowSm => isLight
      ? const [
          BoxShadow(
            color: Color(0x0F0F172A),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
          BoxShadow(
            color: Color(0x0D0F172A),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ]
      : const [
          BoxShadow(
            color: Color(0x80000000),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ];

  /// `shadow-md` cho menu, nút khi rê chuột.
  List<BoxShadow> get shadowMd => isLight
      ? const [
          BoxShadow(
            color: Color(0x0F0F172A),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
          BoxShadow(
            color: Color(0x1A0F172A),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ]
      : const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
          BoxShadow(
            color: Color(0x73000000),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ];

  /// `shadow-lg` cho hộp thoại.
  List<BoxShadow> get shadowLg => isLight
      ? const [
          BoxShadow(
            color: Color(0x140F172A),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
          BoxShadow(
            color: Color(0x330F172A),
            blurRadius: 48,
            offset: Offset(0, 24),
          ),
        ]
      : const [
          BoxShadow(
            color: Color(0x80000000),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
          BoxShadow(
            color: Color(0x99000000),
            blurRadius: 48,
            offset: Offset(0, 24),
          ),
        ];

  static const _white = Color(0xFFFFFFFF);
  static const _nearBlack = Color(0xFF0A0A0A);

  /// Chữ trắng nếu đạt 4.5:1, rồi gần-đen, cuối cùng đen tuyền (≥ 4.58:1 với màu bất kỳ, nên luôn có lời giải).
  static Color _bestOn(Color bg) {
    final opaque = bg.withValues(alpha: 1);
    if (tsuContrast(_white, opaque) >= 4.5) return _white;
    if (tsuContrast(_nearBlack, opaque) >= 4.5) return _nearBlack;
    return const Color(0xFF000000);
  }

  static Color _shift(Color c, double dLightness) {
    final hsl = HSLColor.fromColor(c);
    return hsl
        .withLightness((hsl.lightness + dLightness).clamp(0.0, 1.0))
        .toColor();
  }
}

/// Giá trị cố định của khối `app` (không phụ thuộc màu).
abstract final class TsuAppMetrics {
  /// `app.radius.control`: nút, ô nhập, menu.
  static const double radiusControl = 10;

  /// `app.radius.lg`: thẻ, hộp thoại.
  static const double radiusCard = 14;

  /// `app.glass-blur`.
  static const double glassBlur = 16;

  /// Chiều cao tối thiểu của nút (vùng chạm ≥ 44).
  static const double buttonHeight = 44;
}

/// Gắn vào `ThemeData.extensions` để mọi widget `Tsu*` của chuẩn giao diện dùng chung một bộ màu và công tắc hiệu ứng.
/// Không gắn thì widget tự suy ra từ `ColorScheme` hiện tại.
@immutable
class TsuAppUiTheme extends ThemeExtension<TsuAppUiTheme> {
  const TsuAppUiTheme({required this.colors, this.glassEffects = true});

  /// Suy từ [ColorScheme]; [primary] (tuỳ chọn) thay `scheme.primary`.
  factory TsuAppUiTheme.fromColorScheme(
    ColorScheme scheme, {
    Color? primary,
    bool glassEffects = true,
  }) => TsuAppUiTheme(
    colors: TsuAppColors.fromScheme(scheme, primary: primary),
    glassEffects: glassEffects,
  );

  final TsuAppColors colors;

  /// `false` ⇒ thanh đầu, menu, hộp thoại dùng nền đặc, không làm mờ (công tắc "Hiệu ứng" của app).
  /// Tương phản cao của hệ điều hành luôn ép nền đặc, bất kể giá trị này.
  final bool glassEffects;

  /// Lấy từ `Theme`, thiếu thì suy từ `ColorScheme`.
  static TsuAppUiTheme of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<TsuAppUiTheme>() ??
        TsuAppUiTheme.fromColorScheme(theme.colorScheme);
  }

  /// Có phải dựng nền đặc, không làm mờ không.
  static bool solidOf(BuildContext context) =>
      !of(context).glassEffects ||
      MediaQuery.maybeHighContrastOf(context) == true;

  @override
  TsuAppUiTheme copyWith({TsuAppColors? colors, bool? glassEffects}) =>
      TsuAppUiTheme(
        colors: colors ?? this.colors,
        glassEffects: glassEffects ?? this.glassEffects,
      );

  @override
  TsuAppUiTheme lerp(ThemeExtension<TsuAppUiTheme>? other, double t) =>
      t < 0.5 || other is! TsuAppUiTheme ? this : other;
}
