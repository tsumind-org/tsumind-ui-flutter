import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show WidgetsBinding;
import 'package:tsumind_ui/tsumind_ui.dart' show TsuUpdateBadge;
import 'package:windows_taskbar/windows_taskbar.dart';

/// Vẽ huy hiệu bản cũ ở nơi hệ điều hành vẽ biểu tượng app. `icon == null` là gỡ.
typedef TsuTaskbarDraw = Future<void> Function(String? icon, String label);

/// Tệp `.ico` phủ lên nút thanh tác vụ Windows cho [soBanCham] bản chậm, `null` khi không chậm (APP_INTEGRITY 2.6).
String? tsuTaskbarIcon(int soBanCham, {required bool highContrast}) {
  if (soBanCham <= 0) return null;
  final muc = soBanCham >= 2 ? 'critical' : 'warning';
  return 'packages/tsumind_update_gate/assets/taskbar/'
      'badge-update-$muc${highContrast ? '-hc' : ''}.ico';
}

String tsuTaskbarLabel(int soBanCham) =>
    soBanCham >= 2 ? TsuUpdateBadge.nhanRatCu : TsuUpdateBadge.nhanCu;

/// Chỉ Windows có nút thanh tác vụ nhận huy hiệu. Lỗi không bao giờ chặn app: huy hiệu chỉ là chỉ báo.
Future<void> drawTsuTaskbarBadge(String? icon, String label) async {
  if (kIsWeb || !Platform.isWindows) return;
  // Cửa sổ chỉ hiện sau khung hình đầu; Windows bỏ huy hiệu vẽ trước lúc đó.
  await WidgetsBinding.instance.waitUntilFirstFrameRasterized;
  try {
    if (icon == null) {
      await WindowsTaskbar.resetOverlayIcon();
    } else {
      await WindowsTaskbar.setOverlayIcon(
        ThumbnailToolbarAssetIcon(icon),
        tooltip: label,
      );
    }
  } on Object catch (e) {
    debugPrint('Cổng cập nhật: không vẽ được huy hiệu (${e.runtimeType})');
  }
}
