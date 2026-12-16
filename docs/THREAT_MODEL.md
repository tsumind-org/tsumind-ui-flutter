# THREAT_MODEL.md - tsumind_ui (STRIDE)

> Theo `LANGUAGE_SELECTION.md` mục 5.2 điểm 5. Cập nhật khi thêm tính năng chạm dữ liệu, mạng hay quyền. Lần sửa: 17/12/2026 (bản 1.0.0).

## 1. Phạm vi và tài sản

Gói Dart/Flutter nhúng trong app. Không có máy chủ, không lưu dữ liệu riêng, không xử lý dữ liệu D2+.

| Tài sản | Nơi ở | Mức |
| --- | --- | --- |
| Tên thiết bị đã ghép đôi, hiện trên màn đồng bộ | app + `tsulink` giữ; gói chỉ hiển thị | D1 |
| Quyết định "rời app tới URL nào" | `TsuLinkPolicy` + modal xác nhận | - |

## 2. Ranh giới tin cậy

1. **URL truyền vào `showTsuOpenExternal`** có thể tới từ bản kê, tệp nhập hay QR: KHÔNG tin cậy.
2. **Dữ liệu từ `TsuLinkController`** (tên thiết bị, mã QR, mã so khớp): xác thực và mã hoá là việc của `tsulink`; gói chỉ hiển thị.

## 3. STRIDE

| Loại | Mối đe doạ | Biện pháp | Còn lại |
| --- | --- | --- | --- |
| S - Giả mạo | URL nhìn giống `tsumind.com` (tên miền con giả, userinfo, IDN, `%74`) | Kiểm chuỗi gốc: chỉ ASCII, cấm `@`, `%` trong authority, `xn--`, so host theo nhãn; bảng ca ở `test/external_test.dart` | Chuyển hướng mở hoặc chiếm tên miền con trên `*.tsumind.com` - trách nhiệm repo website/hạ tầng |
| T - Sửa đổi | Kiểm một URL nhưng mở URL khác | Mở đúng `Uri` mà `check` trả về; modal hiện đúng chuỗi sẽ mở | Trình duyệt/hệ điều hành ngoài phạm vi |
| R - Chối bỏ | Không áp dụng: gói không ghi nhật ký hành vi người dùng | - | - |
| I - Lộ thông tin | URL chứa dữ liệu người dùng lọt vào log | Log khi từ chối chỉ có scheme + host, cắt 100 ký tự; URL đồng hành chỉ mang `app=<slug>` | - |
| D - Từ chối dịch vụ | Màn đồng bộ để cổng nghe mở | Đóng khi rời màn, chạy nền, 10 phút không thao tác (có test) | - |
| E - Nâng quyền | Scheme nguy hiểm (`intent:`, `javascript:`, `file:`, `data:`) | Danh sách scheme đóng: `https` và hai scheme cửa hàng khớp nguyên chuỗi | App gọi `launchUrl` trực tiếp thì vượt qua gói |

## 4. Định dạng và thuật toán

- Gói không định nghĩa định dạng tệp hay giao thức và không chứa mật mã. Mã viết bằng Dart; cảnh báo = lỗi (`flutter analyze --fatal-infos`).

## Rủi ro chấp nhận - cảnh báo tư thế Scorecard (RQ1, rà 17/12/2026)

| # | Kiểm | Vì sao không sửa được ở mức repo | Xử lý | Xem lại |
| --- | --- | --- | --- | --- |
| 3 | Maintained | Scorecard cho 0 điểm với repo dưới 90 ngày tuổi (repo tạo 20/11/2026) | Đóng "won't fix" | 18/02/2027 |
| 2 | Fuzzing | Scorecard không nhận dạng fuzz viết bằng Dart; đầu vào không tin cậy duy nhất (`TsuLinkPolicy.check`) đã fuzz ở `test/link_policy_fuzz_test.dart` | Đóng "won't fix" | Khi Scorecard hỗ trợ Dart |
| 1 | BranchProtection | Ruleset nhánh chính do phiên điều phối quản (ADR-0011: một người duyệt); còn thiếu duyệt CODEOWNERS, áp cho admin, buộc nhánh cập nhật | **Giữ mở** (không dismiss) | Phiên điều phối đổi ruleset |

## Phát hiện trong lịch sử git - chờ chủ dự án quyết (rà 17/12/2026)

`tsuguard scan --history --all` còn 1 phát hiện `generic-api-key` tại `test/dpop_test.dart:19` (file đã gỡ ở v1.0.0, còn trong lịch sử).
Nhật ký phiên MJ1 ghi đây là khoá giả của test (có thẻ `gitleaks:allow`; `gitleaks` 0 phát hiện). Không viết lại lịch sử. Việc ghi ngoại lệ
cho tsuguard do chủ dự án quyết; tới khi đó `gh-ra-quet.sh` vẫn đếm là vi phạm.
