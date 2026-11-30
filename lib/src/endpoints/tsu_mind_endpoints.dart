/// Một chỗ cấu hình tên miền của hệ TsuMIND (phiếu TM7 mục B9, `TSUMIND_MIGRATION.md` P4-T01).
///
/// Mọi URL máy chủ trong gói (OIDC issuer, API quyền lợi, đăng nhập chéo thiết bị, trang chính sách) dựng từ
/// [domain]. Chuyển sang tên miền mới chỉ đổi giá trị mặc định ở đây, khi `https://tsumind.com` trả `200`
/// (phiên `tsumind` làm TM4 + TM6), đồng thời bộ quy ước đổi tiền tố QR `CROSS_DEVICE_LOGIN.md` mục 3 T9.
///
/// App có thể thử trước bằng `--dart-define=TSUMIND_DOMAIN=tsumind.com` (hằng lúc biên dịch, không đổi được lúc
/// chạy - bộ quét QR vẫn so khớp tuyệt đối một tên miền duy nhất).
abstract final class TsuMindEndpoints {
  /// Tên miền đang phục vụ hôm nay. TMNC-EXCEPTION: tên miền cũ giữ tới khi tsumind.com phục vụ (TM4/TM6).
  static const legacyDomain = 'tsudev.com'; // TMNC-EXCEPTION

  /// Tên miền đích sau TM4/TM6 (`NAMING_CONVENTION.md` mục 3.4).
  static const nextDomain = 'tsumind.com';

  /// Tên miền gói dùng để dựng mọi URL máy chủ.
  static const domain = String.fromEnvironment(
    'TSUMIND_DOMAIN',
    defaultValue: legacyDomain,
  );

  /// Gốc `https://<domain>`.
  static const origin = 'https://$domain';

  /// OIDC issuer của IdP.
  static const oidcIssuer = '$origin/oidc';

  /// `GET` JWS quyền lợi (PRODUCT_POLICY 7.4).
  static const entitlements = '$origin/api/me/entitlements';

  /// Trang giải thích vì sao đăng nhập (AUTH_AND_ACCOUNT 14.4).
  static const privacySignIn = '$origin/privacy#dang-nhap';

  /// Chính sách thanh toán (PRODUCT_POLICY 3.7.3).
  static const paymentPolicy = '$origin/chinh-sach-thanh-toan';

  /// Điều khoản sử dụng.
  static const terms = '$origin/terms';
}
