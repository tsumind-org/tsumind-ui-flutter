import 'package:flutter/services.dart';

/// Đọc vân tay SHA-256 của các chứng thư đang ký gói app.
typedef TsuSignerReader = Future<List<String>> Function();

/// Vân tay chứng thư ký APK, ghim lúc dựng bản phát hành: `--dart-define=TSU_APK_CERT_SHA256=<hex>[,<hex>]`. Bản dựng thử, gỡ lỗi
/// và CI để trống: không kiểm.
const tsuApkCerts = String.fromEnvironment('TSU_APK_CERT_SHA256');

Future<List<String>> readTsuPackageSigners() async =>
    await const MethodChannel('tsumind_update_gate')
        .invokeListMethod<String>('signers') ??
    const [];

/// Các vân tay trong [ds], bỏ dấu hai chấm và chữ hoa.
Set<String> tsuParseCerts(String ds) => {
  for (final c in ds.split(','))
    if (c.trim().isNotEmpty) c.trim().replaceAll(':', '').toLowerCase(),
};
