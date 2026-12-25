/// Cổng bắt buộc cập nhật của hệ TsuMIND (APP_INTEGRITY 2.1, 2.2): có bản mới trên kênh của app là khoá, không có nút bỏ qua.
///
/// Mạng: đúng một lượt GET bản kê và một lượt GET chữ ký ở `tsumind.com`, không gửi dữ liệu nào của người dùng.
library;

export 'src/app_version.dart';
export 'src/gate.dart';
export 'src/gate_view.dart';
export 'src/manifest.dart';
export 'src/package_signer.dart' show TsuSignerReader, tsuApkCerts;
export 'src/source.dart';
export 'src/taskbar_badge.dart' show TsuTaskbarDraw;
