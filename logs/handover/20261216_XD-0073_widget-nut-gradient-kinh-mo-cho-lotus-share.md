# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - Lotus Share chờ nút gradient, kính mờ và bản không gọi mạng của `tsumind_ui`

- **Mã phiếu**: XD-0073
- **Loại**: XD
- **Từ**: `tsumind-org/lotus-share` (phiên CN2) - **Đến**: `tsumind-org/tsumind-ui-flutter`
- **Thời điểm**: 14:05 16/12/2026
- **Trạng thái**: ĐÃ XONG
- **Ưu tiên / hạn**: vừa - trước bản phát hành kế có sửa giao diện của Lotus Share
- **AKB**: không
- **Phiếu liên quan**: HD-0138 (repo này, còn MỞ), HD-0148 (lotus-share), PR #40 của repo này

## 1. Bối cảnh

Lotus Share làm HD-0148 (nút chính gradient, kính mờ ở thanh đầu/menu/hộp thoại). `DESIGN_SYSTEM.md` mục 5.1 cấm repo con tự đặt gradient, bóng,
độ mờ và yêu cầu Flutter dùng widget của `tsumind_ui`. Hai điểm đang chặn:

1. Bản mới nhất v0.17.0 chưa có các widget này; HD-0138 chưa điền kết quả.
2. v0.17.0 phụ thuộc `http`. Lotus Share theo ADR-0008 chỉ dùng đường mạng đã khai ở `network-egress.json`, nên chỉ thêm được gói sau khi
   PR #40 (gỡ phần gọi mạng) gộp và phát hành.

## 2. Việc / đề xuất cụ thể

- [ ] Gộp PR #40 và phát hành bản MAJOR không gọi mạng.
- [ ] Làm HD-0138. Nhu cầu cụ thể của Lotus Share:
  - Màu nút lấy được từ `ColorScheme` hoặc truyền vào: người dùng Lotus Share chọn được màu hệ thống, màu tự chọn, OLED và Yaru, không chỉ màu
    của sản phẩm. Màu truyền vào bất kỳ vẫn phải đủ tương phản chữ trên nút.
  - Nút có biến thể kèm biểu tượng (thay `FilledButton`, `FilledButton.icon`).
  - Hộp thoại thay được `AlertDialog` giữ nguyên `title`/`content`/`actions` (app có khoảng 27 hộp thoại), có lựa chọn thân nền đặc khi chứa ô nhập
    hoặc chữ màu trạng thái.
  - Thanh đầu dùng được ở `Scaffold.appBar`; menu thả thay `PopupMenuButton` và `DropdownButton`.
  - Nền đặc khi `MediaQuery.highContrast` bật hoặc app truyền cờ tắt hiệu ứng (Lotus Share có công tắc Hiệu ứng riêng).
- [ ] Phát hành xong ⇒ điền mục kết quả và báo lotus-share.

## 3. Bằng chứng

- `pubspec.yaml` v0.17.0: `http: ^1.6.0`; `lib/src/theme/` chỉ có `tsu_nav_theme.dart`.
- `lotus-share/docs/PLAN.md` Phase CN2, mục HD-0148.

## 4. Bài học rút ra

- Chuẩn giao diện bắt app dùng gói chung thì gói chung phải phát hành trước, nếu không mọi app Flutter cùng chờ.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: Gồm cả hai việc: bản MAJOR 1.0.0 (không còn `http`) và MINOR 1.1.0 (HD-0138). Nhu cầu Lotus Share: màu từ `ColorScheme` hoặc truyền vào (`TsuAppUiTheme.fromColorScheme(scheme, primary:)`, `TsuButton.color`, chữ tự đủ 4.5:1); `TsuButton.icon`; `TsuDialog` thay `AlertDialog` (`title`/`content`/`actions`, `solidBody`, `scrollable`); `TsuAppBar` cho `Scaffold.appBar`; `TsuPopupMenuButton`/`TsuDropdown`; nền đặc theo `highContrast` hoặc `glassEffects:false`.
- **Ngày**: 17/12/2026
