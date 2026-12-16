# ARCHITECTURE.md - tsumind_ui

## Tổng quan

Gói Dart/Flutter dùng chung của các app TsuMIND, ghim qua git tag. Không có máy chủ, không plugin nền tảng: app tự nối kho cục bộ
(`TsuKeyValueStore`). Thư mục `lib/src/`:

| Module | Việc |
| --- | --- |
| `badge/` | Huy hiệu Pro / Ủng hộ (PRODUCT_POLICY 4) |
| `license/` | Kiểm `.tsulic` ngoại tuyến, kho giấy phép, `TsuProStatus` (PRODUCT_POLICY 7.4, ADR-0002) |
| `pro_renewal/` | Nhắc gia hạn / báo hết kỳ (7.6) |
| `pro_purchase/` | Màn mua Pro (3.7.3, 7.5) |
| `pro_theme/` | Chủ đề Pro sinh từ `tokens/pro-themes.json` |
| `theme/` | Thanh điều hướng đủ tương phản |
| `storage/` | Giao diện kho khoá-giá trị, xoá khoá cũ |
| `endpoints/` | Liên kết trang chính sách |

Bản hiện hành còn `entitlements/`, `installation/`, `sign_in/`, `account/` (đường mạng cũ); bản MAJOR kế tiếp gỡ (PR #40, Phase NB1).
Mô hình đe doạ: [`THREAT_MODEL.md`](THREAT_MODEL.md).

## Ngôn ngữ mạnh (`LANGUAGE_SELECTION.md` 5.2)

| Quy tắc | Trạng thái |
| --- | --- |
| Kiểu chặt | `strict-casts`, `strict-inference`, `strict-raw-types` (`analysis_options.yaml`) |
| Mã đọc dữ liệu không tin cậy an toàn bộ nhớ + fuzz | Dart; fuzz đột biến cho `TsuLicenseVerifier` |
| Rust `forbid(unsafe_code)` ở lõi | không áp dụng (không có lõi Rust) |
| Cảnh báo = lỗi trong CI | `flutter analyze --fatal-infos`, `dart format --set-exit-if-changed` |
| `docs/THREAT_MODEL.md` | có |
| Định dạng mới mang phiên bản + tên thuật toán | `.tsulic` có `v`, `kid`; thuật toán ghi ở ADR-0002 |

## Nền tảng theo giai đoạn (ADR-0009, `LANGUAGE_SELECTION.md` 5.3)

- **Loại**: thư viện. Không phát hành bản riêng cho nền tảng nào; app dùng gói tự theo thứ tự Website → Windows → Android.
- **GĐ hiện tại**: không áp dụng. Gói chạy trên mọi nền tảng Flutter mà app dựng; test chạy trên runner Linux của CI (không phải đóng gói).
- **Nền tảng đã phát hành**: không có (chỉ git tag).
- **Linux, macOS, iOS**: không có job dựng/đóng gói (đo 04/12/2026); không thêm.

## Website sản phẩm (`PRODUCT_POLICY.md` 5.1)

Không áp dụng (thư viện). Tài liệu nằm ở `README.md` trên GitHub.

## Đường mạng (ADR-0008)

Khai ở `network-egress.json` (`kind: library`, `update_hosts: []`). Phần `.tsulic` không dùng mạng.
