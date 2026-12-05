# ADR-0003: Màn "Đồng bộ thiết bị" nhận giao diện Dart trừu tượng, phần nối `tsulink` ở gói con riêng

- **Trạng thái**: ĐÃ CHẤP NHẬN
- **Ngày**: 04/12/2026
- **Người quyết định**: chủ dự án TsuMIND (bố cục), phiên repo `tsumind-ui-flutter` (kiến trúc, AGENT_PROTOCOL 6.5)
- **Liên quan**: phiếu `20261202-TL3`, `HD-0005` (tsuscan), `LOCAL_SYNC.md` mục 1 (L1-L7), 8, 10; `tsulink` v0.11.0

## 1. Bối cảnh

- `LOCAL_SYNC.md` 8: màn "Đồng bộ thiết bị" (QR, quét QR, so mã số, danh sách thiết bị, tiến độ) nằm trong `tsumind_ui`, app không tự vẽ khác.
- App có hai kiểu lõi: gói Dart `tsulink` (plugin `flutter_rust_bridge`, thư viện native) và lõi Rust riêng liên kết crate `tsulink` thẳng
  (tsuscan, có thể tsufiles) - HD-0005.
- `tsumind_ui` hiện thuần Dart, không plugin nền tảng; app không đồng bộ (huy hiệu, Pro) không được bị kéo thư viện native.
- Dữ liệu: vân tay, tên máy, tiến độ - D1. Mật mã, giao thức ở `tsulink` (L7), gói này không tự cài.
- Chi phí: 0.

## 2. Các phương án đã cân nhắc

| Phương án | Ưu | Nhược | Chi phí |
| --- | --- | --- | --- |
| A. Màn nhận `LinkNode` của gói Dart `tsulink` | Ít lớp | Mọi app dùng `tsumind_ui` kéo thư viện native; app lõi Rust riêng không dùng được màn chung | 0 |
| B. Giao diện trừu tượng `TsuLinkController` trong `tsumind_ui` + cài đặt bọc `LinkNode` ở gói con `packages/tsumind_ui_link` | `tsumind_ui` vẫn thuần Dart; app lõi riêng tự cài giao diện; test widget bằng cài đặt giả | Thêm một lớp, hai gói ghim cùng tag | 0 |
| C. Không làm gì | - | Trái LOCAL_SYNC 8, mỗi app tự vẽ | 0 |

## 3. Quyết định

Chọn **B**.

- `lib/src/device_sync/` (xuất từ `tsumind_ui.dart`): kiểu Dart thuần `TsuLinkDevice`, `TsuLinkPeer`, `TsuLinkQr` (URI + hạn),
  `TsuLinkSas` (`code`, `peerAlias`, `peerFingerprint`, `finish(bool)`), `TsuLinkProgress`, `TsuLinkException` (`code` ổn định khớp
  `LinkErrorCode`/C ABI, `kind` enum), giao diện `TsuLinkController` (`open()`/`close()` theo vòng đời màn - L4; `devices`, `removeDevice`,
  `startHost` ⇒ `TsuLinkHost` (`qr`, `acceptQr`, `acceptSas`, `close`), `joinQr`, `discover`, `joinSas`, `sync(fingerprint)` ⇒ `Stream` tiến độ,
  `cancel`). Không lộ kiểu sinh bởi FRB.
- Widget `TsuLinkSyncScreen(controller:, scanQr:, strings:)`: bố cục chủ dự án chọn 04/12/2026 - **danh sách + nút Thêm**:
  dòng "Máy này" (tên + vân tay rút gọn); danh sách thiết bị đã ghép đôi, mỗi dòng có lần đồng bộ gần nhất, nút **Đồng bộ** và thanh tiến độ
  ngay trên dòng; nút **Thêm thiết bị** mở bảng dưới với **Hiện mã QR** / **Quét mã QR**; so 6 chữ số là hộp thoại **Khớp** / **Không khớp**.
  Quét QR do app truyền `scanQr` (gói không kéo plugin camera). Bảng dưới thêm mục **So mã số** (tìm máy cùng mạng ⇒ `joinSas`) cho
  máy không camera; bên kia bấm "Dùng mã số" trong hộp thoại QR ⇒ `acceptSas` (bổ sung khi cài đặt, 04/12/2026 - cùng bố cục). Lỗi ánh xạ theo `code` sang vi/en (L5: lược đồ khác ⇒ nhắc cập nhật app).
- `packages/tsumind_ui_link/`: `LinkNodeController implements TsuLinkController` bọc `LinkNode` (`tsulink` ghim tag), app gói Dart thêm
  phụ thuộc `path: packages/tsumind_ui_link`.
- L4: màn gọi `open()` khi hiện, `close()` khi rời màn hoặc 10 phút không hoạt động; test widget kiểm.

## 4. Hệ quả

- Thêm: app lõi Rust riêng (tsuscan) dùng được màn chung; app không đồng bộ không kéo native.
- Bớt: hai gói phải ghim cùng tag; CI phải `flutter analyze` cả `packages/tsumind_ui_link`.
- Báo tsuscan (HD-0005) và tsulink (TL3) khi phát hành.

## 5. Bổ sung 05/12/2026 - quyền GHI theo thiết bị (TL5, tsulink v0.12.0)

Chủ dự án ủy quyền agent chọn phương án (05/12/2026). Quyết định:

- **Giao diện tuỳ chọn `TsuLinkAccessControl`** (một phương thức `setDeviceAccess`), KHÔNG thêm vào `TsuLinkController`: thêm phương thức
  trừu tượng vào giao diện sẽ làm hỏng mọi cài đặt sẵn có (tsuscan tự cài). Màn kiểm `controller is TsuLinkAccessControl` để hiện mục.
- **Kiểu thuần Dart** `TsuLinkAccess`/`TsuLinkAccessMode` (khớp `LinkAccess` của tsulink), `TsuLinkDevice.access` mặc định "Đọc và ghi".
- **Bố cục**: dòng thiết bị chỉ ghi nhãn khi khác mặc định ("Chỉ đọc", "Giới hạn: ..."), để danh sách gọn; đổi quyền ở menu ⋮ → bảng dưới
  (cùng kiểu "Thêm thiết bị") gồm ba lựa chọn có câu giải thích. "Giới hạn" chỉ hiện khi app khai `accessItems` (tên bảng/tài liệu dễ
  hiểu) - màn không tự đoán tên bảng; mục quyền hiện có mà app không khai vẫn giữ (hiện mã thô) để không âm thầm mất khi lưu.
  "Giới hạn" phải chọn ít nhất một mục. Đã loại: công tắc ngay trên dòng (chật ở khổ hẹp, dễ bấm nhầm một thay đổi bảo mật).
