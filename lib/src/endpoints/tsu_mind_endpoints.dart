/// Một chỗ cấu hình tên miền của hệ TsuMIND (phiếu TM7 mục B9, `TSUMIND_MIGRATION.md` P4-T01).
///
/// Gói chỉ còn liên kết tới trang chính sách mở bằng trình duyệt (ADR-0008: không gọi máy chủ). App cần đổi tên miền
/// dùng `--dart-define=TSUMIND_DOMAIN=<tên miền>` (hằng lúc biên dịch).
abstract final class TsuMindEndpoints {
  /// Tên miền chính (`NAMING_CONVENTION.md` mục 3.4).
  static const nextDomain = 'tsumind.com';

  /// Tên miền gói dùng để dựng mọi URL.
  static const domain = String.fromEnvironment(
    'TSUMIND_DOMAIN',
    defaultValue: nextDomain,
  );

  /// Gốc `https://<domain>`.
  static const origin = 'https://$domain';

  /// Chính sách thanh toán (PRODUCT_POLICY 3.7.3).
  static const paymentPolicy = '$origin/chinh-sach-thanh-toan';

  /// Điều khoản sử dụng.
  static const terms = '$origin/terms';
}
