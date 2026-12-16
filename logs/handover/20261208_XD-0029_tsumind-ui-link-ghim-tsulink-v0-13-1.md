# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - `tsumind_ui_link` ghim `tsulink` v0.13.1

- **Mã phiếu**: XD-0029
- **Từ**: qulythuchi (phiên agent-qulythuchi, NB1c-2a) - **Đến**: tsumind-ui-flutter
- **Thời điểm**: 08/12/2026
- **Trạng thái**: ĐÃ XONG
- **Ưu tiên / hạn**: thấp - qulythuchi đang chạy bằng `dependency_overrides`
- **AKB**: không

## 1. Bối cảnh

qulythuchi dùng `tsumind_ui_link` v0.17.0 (màn "Đồng bộ thiết bị"). Gói này ghim `tsulink` v0.12.0 (`808c630`); app cần
v0.13.1 (`5e44d6b`, vá cargokit `compileSdk = 37` - LO-0021 đã đóng ở tsulink) để dựng được Android. API `LinkNode` không đổi
giữa hai bản ⇒ qulythuchi tạm dùng `dependency_overrides` (ADR-0027 mục 2.9 của qulythuchi).

## 2. Việc / đề xuất cụ thể

- [ ] Đổi ghim `tsulink` trong `packages/tsumind_ui_link/pubspec.yaml` sang v0.13.1 (`5e44d6b`) hoặc mới hơn, phát hành bản vá.
- [ ] Nhắn qulythuchi số phiên bản ⇒ qulythuchi gỡ `dependency_overrides`.

## 3. Bằng chứng

- qulythuchi `apps/app/pubspec.yaml` khối `dependency_overrides` (chú thích "TẠM (ADR-0027)").
- tsulink LO-0021 (cargokit vỡ với `compileSdk 37` / AGP 9.1).

## 4. Bài học rút ra

- Gói nối (adapter) ghim thư viện native nên theo kịp bản vá dựng của thư viện đó; app ghim bản mới hơn sẽ phải override.

## 5. Phương án và lý do (bắt buộc với phiếu XD)

| Phương án | Ưu | Nhược | Bên đề xuất |
| --- | --- | --- | --- |
| Đổi ghim ở `tsumind_ui_link` | Hết override ở mọi app | Một bản phát hành nhỏ | qulythuchi |
| Giữ override ở từng app | Không việc ở ui-flutter | Mỗi app tự lệch, dễ quên gỡ | - |

## 6. Tiêu chí xong

- `tsumind_ui_link` có thẻ ghim `tsulink` >= v0.13.1; qulythuchi gỡ override, CI xanh.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: tsumind_ui_link 1.0.0 ghim tsulink v0.13.1 (5e44d6b). qulythuchi gỡ dependency_overrides khi nâng lên v1.0.0 (SHA a97d7c062fa7cc0ea007a4f42c0b3be8b4b12b91).
- **Ngày**: 17/12/2026

