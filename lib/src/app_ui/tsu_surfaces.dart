import 'dart:ui' show ImageFilter;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'tsu_app_ui_theme.dart';

/// Thẻ, bảng, danh sách: nền đặc, viền 1px, `shadow-sm`. KHÔNG kính, KHÔNG gradient (mục 5.1).
class TsuCard extends StatelessWidget {
  const TsuCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;

  /// Có thì cả thẻ bấm được (có hiệu ứng nhấn, focus bàn phím).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = TsuAppUiTheme.of(context).colors;
    final r = BorderRadius.circular(TsuAppMetrics.radiusCard);
    Widget inner = Padding(padding: padding, child: child);
    if (onTap != null) {
      inner = InkWell(borderRadius: r, onTap: onTap, child: inner);
    }
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: r,
        border: Border.all(color: c.border),
        boxShadow: c.shadowSm,
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: r,
        child: inner,
      ),
    );
  }
}

/// Bề mặt kính mờ: CHỈ cho thanh đầu, menu thả, hộp thoại (mục 5.1). Nền đặc `surface` khi hiệu ứng tắt hoặc tương
/// phản cao (`MediaQuery.highContrast`). Không lồng [TsuGlass] trong [TsuGlass].
class TsuGlass extends StatelessWidget {
  const TsuGlass({
    super.key,
    required this.child,
    this.borderRadius = BorderRadius.zero,
    this.border,
    this.shadows,
    this.forceSolid = false,
  });

  final Widget child;
  final BorderRadius borderRadius;

  /// Bật viền mảnh: kính dùng `glass-border`, nền đặc dùng `border`.
  final bool? border;
  final List<BoxShadow>? shadows;

  /// `true` ⇒ luôn nền đặc (vd. thân hộp thoại có ô nhập).
  final bool forceSolid;

  @override
  Widget build(BuildContext context) {
    final c = TsuAppUiTheme.of(context).colors;
    final solid = forceSolid || TsuAppUiTheme.solidOf(context);
    final side = (border ?? false)
        ? Border.all(color: solid ? c.border : c.glassBorder)
        : null;
    final deco = BoxDecoration(
      color: solid ? c.surface : c.glass,
      borderRadius: borderRadius,
      border: side,
    );
    final box = DecoratedBox(decoration: deco, child: child);
    final blurred = solid
        ? box
        : ClipRRect(
            borderRadius: borderRadius,
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: TsuAppMetrics.glassBlur,
                sigmaY: TsuAppMetrics.glassBlur,
              ),
              child: box,
            ),
          );
    if (shadows == null || shadows!.isEmpty) return blurred;
    // Bóng chỉ vẽ BÊN NGOÀI viền (như CSS), để không xuyên qua nền kính bán trong suốt.
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: ClipPath(
              clipper: _OutsideClipper(borderRadius),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: borderRadius,
                  boxShadow: shadows,
                ),
              ),
            ),
          ),
        ),
        blurred,
      ],
    );
  }
}

class _OutsideClipper extends CustomClipper<Path> {
  _OutsideClipper(this.radius);
  final BorderRadius radius;

  @override
  Path getClip(Size size) => Path.combine(
    PathOperation.difference,
    Path()
      ..addRect(Rect.fromLTWH(-400, -400, size.width + 800, size.height + 800)),
    Path()..addRRect(radius.toRRect(Offset.zero & size)),
  );

  @override
  bool shouldReclip(_OutsideClipper old) => old.radius != radius;
}
