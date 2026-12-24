// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Huy hiệu "bản cũ": chấm than ở góc dưới phải biểu tượng app (APP_INTEGRITY.md mục 2.6).
///
/// [soBanCham] = 0 (hoặc âm): không huy hiệu; 1: vàng; từ 2: đỏ. Tính bằng `demBanCham`.
/// Huy hiệu chỉ là chỉ báo, KHÔNG thay modal khoá (mục 2.2).
class TsuUpdateBadge extends StatelessWidget {
  const TsuUpdateBadge({
    super.key,
    required this.soBanCham,
    required this.size,
    required this.child,
  });

  final int soBanCham;

  /// Cạnh của biểu tượng [child] (vuông), đơn vị logic.
  final double size;

  final Widget child;

  static const nhanCu = 'Có phiên bản mới - cần cập nhật';
  static const nhanRatCu = 'Đã cũ nhiều phiên bản - cần cập nhật ngay';

  @override
  Widget build(BuildContext context) {
    final icon = SizedBox.square(dimension: size, child: child);
    if (soBanCham <= 0) return icon;

    final critical = soBanCham >= 2;
    final label = critical ? nhanRatCu : nhanCu;
    // Tỉ lệ theo bộ huy hiệu chung: 0.5 cho biểu tượng nhỏ, 0.42 từ 32 trở lên.
    final side = size * (size < 32 ? 0.5 : 0.42);
    final variant = (MediaQuery.maybeHighContrastOf(context) ?? false)
        ? '-hc'
        : side <= 24
        ? '-small'
        : '';
    final level = critical ? 'critical' : 'warning';

    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Semantics(
        container: true,
        label: label,
        child: Stack(
          children: [
            icon,
            Positioned(
              right: 0,
              bottom: 0,
              child: Image.asset(
                'assets/update_badge/$level$variant.png',
                package: 'tsumind_ui',
                width: side,
                height: side,
                filterQuality: FilterQuality.medium,
                excludeFromSemantics: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
