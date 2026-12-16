# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - Màn "Đồng bộ thiết bị" (TL3) nhận giao diện trừu tượng, không buộc vào `LinkNode`

- **Mã phiếu**: HD-0005 (`HD` hợp đồng dùng chung)
- **Từ**: tsuscan (phiên agent-scan, Phase SYN1) - **Đến**: tsumind-ui-flutter (`~/projects/tsudev-ui-flutter`)
- **Thời điểm**: 04/12/2026
- **Trạng thái**: HOÀN THÀNH
- **Ưu tiên / hạn**: vừa - trước khi chốt API màn TL3 (tsuscan cần ở Phase P9)
- **AKB**: không

## 1. Bối cảnh

Tsu Scan chốt ADR-0013 (repo tsuscan, thay ADR-0003): dữ liệu chỉ ở thiết bị, đồng bộ TsuLink. Kho dữ liệu D3 của Tsu
Scan là SQLite3MC trong lõi Rust `tsuscan-ffi`, nên Tsu Scan liên kết **crate Rust `tsulink`** thẳng vào `tsuscan-ffi`
(cắm kho qua `RowStore`/`Node::open_with_store` từ tsulink v0.10.0, tệp trang qua `FileProvider`) - không dùng gói Dart
`tsulink` (thư viện gốc thứ hai, kho JSON rõ hoặc bản ghi D3 phải đi qua cầu Dart).

`LOCAL_SYNC.md` mục 8: màn "Đồng bộ thiết bị" dùng chung trong `tsumind_ui`, repo không tự vẽ khác. Nếu màn TL3 nhận
thẳng `LinkNode` của gói Dart `tsulink`, app có lõi Rust riêng (tsuscan; có thể cả tsufiles, tsutmylink...) không dùng
được màn chung.

## 2. Việc / đề xuất cụ thể

- [x] Màn TL3 nhận một giao diện Dart trừu tượng (vd. `TsuLinkController`: `startHost()` ⇒ URI QR + hạn, `joinQr(uri)`,
      `startSas()`/`confirmSas(bool)` ⇒ 6 chữ số, `devices()`/`removeDevice(fp)`, `sync(fp)` ⇒ `Stream` tiến độ, `cancel()`,
      `close()` khi rời màn, mã lỗi ổn định như `tsulink`), kèm cài đặt sẵn bọc `LinkNode` cho app dùng gói Dart.
- [x] Kiểu dữ liệu trên giao diện là kiểu Dart thuần (chuỗi vân tay, số, enum lỗi), không lộ kiểu sinh bởi
      `flutter_rust_bridge` của gói `tsulink` - để app tự cài bằng cầu FRB của mình.
- [x] Ghi hợp đồng này trong README/CHANGELOG của `tsumind_ui`; báo lại tsuscan khi có bản (tsuscan bắt đầu P9 sau P8).

## 3. Bằng chứng

- tsuscan `docs/adr/0013-du-lieu-chi-o-thiet-bi-dong-bo-tsulink.md` mục 2.4 + mục 4 (phương án gói Dart đã loại).
- tsulink `CHANGELOG.md` 0.10.0: `Node::open_with_store(cfg, Arc<dyn RowStore>, cert, key)`.
- tsudev-ui-flutter `logs/STATE.md`: TL3 "màn Đồng bộ thiết bị trong `tsumind_ui` dùng `tsulink` v0.8.1".

## 4. Bài học rút ra

- Màn dùng chung cho một thư viện có nhiều đường ràng buộc (Dart, C ABI, Rust trực tiếp) nên nhận giao diện trừu tượng
  ngay từ đầu; buộc vào một ràng buộc cụ thể làm app có lõi riêng phải tự vẽ lại - trái luật "không tự vẽ khác".

## 5. Phương án và lý do

| Phương án | Ưu | Nhược | Bên đề xuất |
| --- | --- | --- | --- |
| Giao diện trừu tượng + cài đặt sẵn cho `LinkNode` | Mọi app dùng được màn chung | Thêm một lớp | tsuscan |
| Màn chỉ nhận `LinkNode` | Đơn giản | App lõi Rust riêng phải chạy thêm thư viện gốc thứ hai hoặc tự vẽ màn | - |

## 6. Tiêu chí xong

- `tsumind_ui` có màn "Đồng bộ thiết bị" nhận giao diện trừu tượng, có cài đặt sẵn cho gói Dart `tsulink`, test widget
  bằng cài đặt giả; tsuscan được báo phiên bản.

## 7. Kết quả (phiên `tsudev-ui-flutter` điền)

- `tsumind_ui` **v0.15.0** (05/12/2026): `TsuLinkSyncScreen` nhận `TsuLinkController` (thuần Dart: `TsuLinkHost`, `TsuLinkSas`, `TsuLinkCancel`,
  `TsuLinkException` với mã khớp `LinkErrorCode` tsulink v0.11.0) - không lộ kiểu FRB; tsuscan tự cài `TsuLinkController` bằng cầu FRB riêng.
- Cài đặt sẵn: gói con `packages/tsumind_ui_link` (`LinkNodeController`) cho app dùng gói Dart `tsulink`. Test widget bằng controller giả.
- Hợp đồng ghi ở README (mục "Đồng bộ thiết bị") + CHANGELOG 0.15.0, ADR-0003. Đã báo tsuscan.

