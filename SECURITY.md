# Chính sách bảo mật - tsumind-ui-flutter

## Báo lỗ hổng

**KHÔNG mở issue công khai.** Dùng [Báo cáo lỗ hổng riêng tư của GitHub](https://github.com/tsumind-org/tsumind-ui-flutter/security/advisories/new).
Gửi kèm: thành phần, phiên bản (tag), cách tái hiện, tác động. Phản hồi trong 7 ngày, bản sửa lỗi nghiêm trọng trong
30 ngày. Quy trình chung: [`.standards/SECURITY.md`](.standards/SECURITY.md).

## Phạm vi và cam kết

- **Không gọi mạng** (ADR-0008, `network-egress.json`): gói không có tài khoản, máy chủ quyền lợi, mã cài đặt hay telemetry.
- **Kiểm `.tsulic`**: chữ ký Ed25519 trên byte JSON của `payload` (không phải trên chuỗi base64url); khoá chọn theo `kid` trong danh sách
  khoá công khai do app ghim lúc dựng, không bao giờ lấy khoá từ chính giấy phép; kiểm `v`, `product`, `revoked_lic`. Mọi lỗi ⇒
  `TsuLicenseException` có mã, kho bỏ qua giấy phép hỏng ⇒ trạng thái miễn phí. Fuzz đột biến seed cố định kiểm chỉ nhận đúng bản gốc.
- **Ranh giới tin cậy**: người kiểm soát thiết bị có thể sửa kho cục bộ hoặc mã app; kết quả kiểm chỉ để bật quyền lợi trên thiết bị đó
  (PRODUCT_POLICY 7.4).
- **Mật mã**: Ed25519/SHA-512 của `cryptography` (cài đặt Dart thuần, ghim qua pub, Dependabot theo dõi - ADR-0002); không tự cài đặt
  thuật toán. Log không chứa nội dung giấy phép.

## English summary

- **Reporting**: do **not** open a public issue. Use GitHub
  [private vulnerability reporting](https://github.com/tsumind-org/tsumind-ui-flutter/security/advisories/new) with the
  affected component, version (tag), steps to reproduce and impact. We reply within 7 days and ship a fix for serious
  issues within 30 days; fixed vulnerabilities are named in [CHANGELOG.md](CHANGELOG.md).
- **No network**: the package has no account, entitlement server, installation id or telemetry (ADR-0008).
- **`.tsulic` licences**: Ed25519 signature over the JSON payload bytes; the key is chosen by `kid` from the public keys
  pinned by the app, never taken from the licence; `v`, `product` and `revoked_lic` are checked. Any failure is a typed
  `TsuLicenseException` and the store ignores the licence. A seeded mutation fuzz test checks that arbitrary input only
  ever yields the original licence or a known rejection.
- **Trust boundary**: whoever controls the device can change local storage; the result only unlocks features on that device.
- **Cryptography**: Ed25519 / SHA-512 from `cryptography` (pure Dart); no home-made primitives; licence contents are never logged.
