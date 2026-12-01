/// Một chỗ cấu hình tên miền của hệ TsuMIND (phiếu TM7 mục B9, `TSUMIND_MIGRATION.md` P4-T01).
///
/// Mọi URL máy chủ trong gói (OIDC issuer, API quyền lợi, đăng nhập chéo thiết bị, trang chính sách) dựng từ
/// [domain]. Mặc định [nextDomain] từ khi IdP bật issuer theo host (TM5, phiếu `UIF1` mục 4.2 "issuer theo host: BẬT"):
/// discovery `https://tsumind.com/oidc` trả issuer mới, tên miền cũ vẫn trả issuer cũ với cùng JWKS tới TM11.
///
/// App cần quay về tên miền cũ (ví dụ đang đo sự cố) dùng `--dart-define=TSUMIND_DOMAIN=<tên miền cũ>` (hằng lúc biên
/// dịch). Bộ quét QR không phụ thuộc giá trị này: [TsuXdLink.hosts] nhận cả hai tiền tố.
abstract final class TsuMindEndpoints {
  /// Tên miền cũ, còn phục vụ issuer cũ tới TM11. TMNC-EXCEPTION.
  static const legacyDomain = 'tsudev.com'; // TMNC-EXCEPTION

  /// Tên miền chính (`NAMING_CONVENTION.md` mục 3.4).
  static const nextDomain = 'tsumind.com';

  /// Tên miền gói dùng để dựng mọi URL máy chủ.
  static const domain = String.fromEnvironment(
    'TSUMIND_DOMAIN',
    defaultValue: nextDomain,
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
