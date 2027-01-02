// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'tsu_app_ui_theme.dart';

/// Thẻ, bảng, danh sách: nền đặc, viền 1px. KHÔNG bóng, KHÔNG kính, KHÔNG gradient (mục 5.1).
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
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: r,
        child: inner,
      ),
    );
  }
}

/// Nền đặc của thanh đầu, menu thả, hộp thoại. Giữ tên cũ để app không phải đổi mã; kiểu phẳng (ADR-0074) không làm mờ.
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

  /// Bật viền 1px `border-control` để tách khỏi nền phía sau.
  final bool? border;

  /// Chỉ còn để tương thích, KHÔNG còn tác dụng: kiểu phẳng không có bóng.
  final List<BoxShadow>? shadows;

  /// Chỉ còn để tương thích, KHÔNG còn tác dụng: nền luôn đặc.
  final bool forceSolid;

  @override
  Widget build(BuildContext context) {
    final c = TsuAppUiTheme.of(context).colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: borderRadius,
        border: (border ?? false) ? Border.all(color: c.borderControl) : null,
      ),
      child: child,
    );
  }
}
