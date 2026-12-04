# THREAT_MODEL.md - tsumind_ui (STRIDE)

> Theo `LANGUAGE_SELECTION.md` mục 5.2 điểm 5. Cập nhật khi thêm tính năng chạm dữ liệu, mạng hay quyền. Lần sửa: 04/12/2026.

## 1. Phạm vi và tài sản

Gói Dart/Flutter nhúng trong app (qulythuchi, sound-db, ...). Không có máy chủ riêng, không xử lý dữ liệu D2+.

| Tài sản | Nơi ở | Mức |
| --- | --- | --- |
| Giấy phép `.tsulic` đã nhập (`lic_id`, `product`, `pro_until`) | kho cục bộ của app, khoá `tsu.licenses` | D1 |
| Mốc nhắc gia hạn (`tsu.pro_expired.notified_until`, `tsu.pro_renewal.seen_pro_until`) | kho cục bộ | D0 |
| Khoá công khai `tsu-lic-<năm>` | app ghim lúc dựng | công khai |
| (tới bản MAJOR) JWS quyền lợi đệm, JWKS đệm, mã cài đặt | kho cục bộ | D1 |

## 2. Ranh giới tin cậy

1. **Chuỗi `.tsulic` người dùng nhập** (tệp, dán, QR) ⇒ `TsuLicenseVerifier`: đầu vào KHÔNG tin cậy duy nhất của gói.
2. **Bản kê phiên bản** (`revoked_lic`): app kiểm chữ ký bản kê rồi mới truyền vào; gói tin danh sách app đưa.
3. **Kho cục bộ**: người kiểm soát thiết bị sửa được; gói kiểm lại chữ ký mỗi lần đọc.
4. **Mạng**: bản hiện hành (v0.14.0) còn ba đường cũ, chỉ chạy khi app tự gọi: JWS quyền lợi, JWKS, xác nhận đăng nhập máy khác
   (`README.md`). Bản MAJOR kế tiếp (PR #40) gỡ hết ⇒ gói không gọi mạng (`network-egress.json`, ADR-0008).

## 3. STRIDE

| Loại | Mối đe doạ | Biện pháp | Còn lại |
| --- | --- | --- | --- |
| S - Giả mạo | Tự ký `.tsulic` bằng khoá của mình | Khoá chọn theo `kid` CHỈ từ danh sách app ghim; không lấy khoá trong giấy phép; Ed25519 (RFC 8032) | Lộ khoá riêng ký giấy phép ⇒ chủ dự án xoay `kid` (khoá ở ngoài repo) |
| T - Sửa đổi | Sửa `pro_until`/`product` trong giấy phép hoặc trong kho | Chữ ký trên byte `payload`; kiểm lại mỗi lần đọc; fuzz đột biến (`test/tsu_license_test.dart`) | - |
| R - Chối bỏ | Không áp dụng: gói không ghi nhật ký hành vi người dùng | - | - |
| I - Lộ thông tin | Log/ngoại lệ chứa nội dung giấy phép | `TsuLicenseException` chỉ mang mã lỗi + chi tiết ngắn; không log | App tự lo phần sao lưu kho |
| D - Từ chối dịch vụ | Chuỗi rất dài/lồng sâu làm treo app | Tách phần cố định `a.b.kid`, base64url chặt, `jsonDecode` một lần; fuzz kiểm chỉ ném lỗi đã biết | Giới hạn độ dài do app đặt ở ô nhập |
| E - Nâng quyền | Dùng giấy phép sản phẩm khác, giấy phép đã thu hồi | Kiểm `product`, `revoked_lic`, `v` | Người sửa mã app vượt được mọi kiểm phía thiết bị - chấp nhận (PRODUCT_POLICY 7.4: quyền lợi chỉ trên thiết bị đó) |

## 4. Định dạng và thuật toán

- `.tsulic` mang `v` (phiên bản định dạng) và `kid` (khoá + năm); thuật toán cố định Ed25519/SHA-512, ghi ở ADR-0002 và
  `templates/tsulic/` của bộ quy ước. Đổi thuật toán ⇒ tăng `v`, ADR mới.
- Mã đọc dữ liệu không tin cậy viết bằng Dart (an toàn bộ nhớ) + fuzz; cảnh báo = lỗi (`flutter analyze --fatal-infos`, strict-casts/inference/raw-types).
