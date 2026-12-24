# ARCHITECTURE.md - tsumind_ui

## Tổng quan

Gói Dart/Flutter dùng chung của các app TsuMIND, ghim qua git. Không có máy chủ. Plugin nền tảng duy nhất: `url_launcher`
(mở trình duyệt sau modal xác nhận). Thư mục `lib/src/`:

| Module | Việc |
| --- | --- |
| `device_sync/` | Màn "Đồng bộ thiết bị" (LOCAL_SYNC mục 8, ADR-0003) |
| `external/` | Danh sách trắng URL + modal xác nhận mở ngoài app (PRODUCT_POLICY 3.9) |
| `theme/` | Thanh điều hướng đủ tương phản |
| `storage/` | Giao diện kho khoá-giá trị, xoá khoá của tính năng đã bỏ |
| `endpoints/` | Tên miền của hệ, liên kết điều khoản |

Mô hình đe doạ: [`THREAT_MODEL.md`](THREAT_MODEL.md).

## Ngôn ngữ mạnh (`LANGUAGE_SELECTION.md` 5.2)

| Quy tắc | Trạng thái |
| --- | --- |
| Kiểu chặt | `strict-casts`, `strict-inference`, `strict-raw-types` (`analysis_options.yaml`) |
| Mã đọc dữ liệu không tin cậy an toàn bộ nhớ + fuzz | Dart; dữ liệu không tin cậy duy nhất là URL, kiểm bằng bảng ca của bộ quy ước (không có bộ phân tích tự viết cần fuzz) |
| Rust `forbid(unsafe_code)` ở lõi | không áp dụng (không có lõi Rust) |
| Cảnh báo = lỗi trong CI | `flutter analyze --fatal-infos`, `dart format --set-exit-if-changed` |
| `docs/THREAT_MODEL.md` | có |
| Định dạng mới mang phiên bản + tên thuật toán | không áp dụng (gói không định nghĩa định dạng) |

## Nền tảng theo giai đoạn (ADR-0009, `LANGUAGE_SELECTION.md` 5.3)

- **Loại**: thư viện. Không phát hành bản riêng cho nền tảng nào; app dùng gói tự theo thứ tự Website → Windows → Android.
- **GĐ hiện tại**: không áp dụng. Gói chạy trên mọi nền tảng Flutter mà app dựng; test chạy trên runner Linux của CI (không phải đóng gói).
- **Nền tảng đã phát hành**: không có (chỉ git tag).
- **Linux, macOS, iOS**: không có job dựng/đóng gói (đo 04/12/2026); không thêm.

## Website sản phẩm (`PRODUCT_POLICY.md` 5.1)

Không áp dụng (thư viện). Tài liệu nằm ở `README.md` trên GitHub.

## Đường mạng (ADR-0008)

Khai ở `network-egress.json` (`kind: library`, `update_hosts: ["tsumind.com"]`). Chỉ gói con `packages/tsumind_update_gate` gọi mạng: GET bản kê
phiên bản và chữ ký (E1), không gửi dữ liệu người dùng; `tsumind_ui` không gọi mạng (ADR-0004). Phần `.tsulic` không dùng mạng.
