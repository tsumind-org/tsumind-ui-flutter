// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/tsu_nav_theme.dart' show tsuContrast;

/// Màu và giá trị hiệu ứng của chuẩn giao diện app TsuMIND - tsumind-standards `DESIGN_SYSTEM.md` mục 5.1,
/// ADR-0074 (phẳng hoàn toàn: không gradient, không bóng, không kính mờ), khối `app` của `design-tokens.json`.
///
/// Giá trị bo góc nằm CỐ ĐỊNH ở đây: repo app KHÔNG tự đặt lại (mục 5.1).
/// Chỉ màu chính khác nhau giữa các app; [TsuAppColors.fromScheme] nhận màu bất kỳ (màu hệ thống, màu tự chọn, OLED, Yaru)
/// và tự chọn màu chữ trên nút sao cho đủ 4.5:1 ở cả ba trạng thái thường, rê chuột, nhấn.
@immutable
class TsuAppColors {
  const TsuAppColors({
    required this.brightness,
    required this.primary,
    required this.primaryHover,
    required this.primaryActive,
    required this.onPrimary,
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
    // Chữ sáng ⇒ nền tối dần khi rê chuột, nhấn; chữ tối ⇒ nền sáng dần: độ tương phản chỉ tăng so với [primary].
    final step = on == _white ? -1 : 1;
    return TsuAppColors(
      brightness: brightness,
      primary: opaque,
      primaryHover: _shift(opaque, 0.06 * step),
      primaryActive: _shift(opaque, 0.12 * step),
      onPrimary: on,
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

  /// Nền nút chính khi rê chuột và khi nhấn (`primary-hover`, `primary-active`).
  final Color primaryHover;
  final Color primaryActive;

  /// Chữ trên nút chính; đạt ≥ 4.5:1 trên [primary], [primaryHover] và [primaryActive].
  final Color onPrimary;

  /// Chỉ còn để tương thích: nút không còn gradient, hai đầu đều bằng [primary].
  Color get primaryFrom => primary;
  Color get primaryTo => primary;

  /// Chỉ còn để tương thích: nút không còn bóng, luôn trong suốt.
  Color get primaryShadow => const Color(0x00000000);

  /// Nền nút phụ khi rê chuột và khi nhấn: [surface] pha một chút màu chữ.
  Color get surfaceHover =>
      Color.alphaBlend(textPrimary.withValues(alpha: 0.05), surface);
  Color get surfaceActive =>
      Color.alphaBlend(textPrimary.withValues(alpha: 0.09), surface);
  final Color surface;
  final Color border;
  final Color borderControl;
  final Color textPrimary;
  final Color textSecondary;
  final Color danger;
  final Color onDanger;
  final Color focusRing;

  /// Nền nút nguy hiểm khi rê chuột và khi nhấn; chữ [onDanger] vẫn đạt ≥ 4.5:1.
  Color get dangerHover => _shift(danger, onDanger == _white ? -0.06 : 0.06);
  Color get dangerActive => _shift(danger, onDanger == _white ? -0.12 : 0.12);

  bool get isLight => brightness == Brightness.light;

  /// Chỉ còn để tương thích: kiểu phẳng không có kính, luôn bằng [surface].
  Color get glass => surface;

  /// Chỉ còn để tương thích: luôn bằng [border].
  Color get glassBorder => border;

  /// Chỉ còn để tương thích: nút không còn viền sáng, luôn trong suốt.
  Color get buttonEdge => const Color(0x00000000);

  /// Chỉ còn để tương thích: kiểu phẳng không có bóng, luôn rỗng.
  List<BoxShadow> get shadowSm => const [];

  /// Chỉ còn để tương thích: kiểu phẳng không có bóng, luôn rỗng.
  List<BoxShadow> get shadowMd => const [];

  /// Chỉ còn để tương thích: kiểu phẳng không có bóng, luôn rỗng.
  List<BoxShadow> get shadowLg => const [];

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
  static const double radiusControl = 6;

  /// `app.radius.lg`: thẻ, hộp thoại.
  static const double radiusCard = 8;

  /// Chỉ còn để tương thích: kiểu phẳng không làm mờ.
  static const double glassBlur = 0;

  /// Chiều cao tối thiểu của nút (vùng chạm ≥ 44).
  static const double buttonHeight = 44;
}

/// Gắn vào `ThemeData.extensions` để mọi widget `Tsu*` của chuẩn giao diện dùng chung một bộ màu.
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

  /// Chỉ còn để tương thích, KHÔNG còn tác dụng: mọi bề mặt luôn là nền đặc. App nên bỏ công tắc "Hiệu ứng".
  final bool glassEffects;

  /// Lấy từ `Theme`, thiếu thì suy từ `ColorScheme`.
  static TsuAppUiTheme of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<TsuAppUiTheme>() ??
        TsuAppUiTheme.fromColorScheme(theme.colorScheme);
  }

  /// Chỉ còn để tương thích: kiểu phẳng luôn dựng nền đặc.
  static bool solidOf(BuildContext context) => true;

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
