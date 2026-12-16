# Chính sách bảo mật - tsumind-ui-flutter

## Báo lỗ hổng

**KHÔNG mở issue công khai.** Dùng [Báo cáo lỗ hổng riêng tư của GitHub](https://github.com/tsumind-org/tsumind-ui-flutter/security/advisories/new).
Gửi kèm: thành phần, phiên bản (tag), cách tái hiện, tác động. Phản hồi trong 7 ngày, bản sửa lỗi nghiêm trọng trong
30 ngày. Quy trình chung: [`.standards/SECURITY.md`](.standards/SECURITY.md).

## Phạm vi và cam kết

- **Không gọi mạng ngoài** (ADR-0008, `network-egress.json`): không tài khoản, máy chủ quyền lợi, mã cài đặt hay telemetry. Màn
  "Đồng bộ thiết bị" chỉ dùng mạng nội bộ qua `tsulink` do app nối vào.
- **Lối ra ngoài app**: `TsuLinkPolicy` kiểm URL trên chuỗi gốc theo danh sách trắng ghim trong mã; `showTsuOpenExternal` chỉ mở URL
  đã kiểm, sau khi người dùng xác nhận. Log khi từ chối chỉ gồm scheme + host.
- **Mật mã**: gói không chứa mã mật mã. Mã hoá kênh và ghép đôi thuộc `tsulink`.

## English summary

- **Reporting**: do **not** open a public issue. Use GitHub
  [private vulnerability reporting](https://github.com/tsumind-org/tsumind-ui-flutter/security/advisories/new) with the
  affected component, version (tag), steps to reproduce and impact. We reply within 7 days and ship a fix for serious
  issues within 30 days; fixed vulnerabilities are named in [CHANGELOG.md](CHANGELOG.md).
- **No internet requests**: no account, entitlement server, installation id or telemetry (ADR-0008). Device sync is local-network
  only, through `tsulink`.
- **External links**: URLs are checked on the raw string against a hard-coded allowlist and opened only after the user
  confirms. A rejected URL is logged as scheme + host only.
- **Cryptography**: none in this package; channel encryption and pairing belong to `tsulink`.
