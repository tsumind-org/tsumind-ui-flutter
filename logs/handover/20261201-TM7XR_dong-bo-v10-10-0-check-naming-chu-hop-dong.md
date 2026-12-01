# PHIẾU - TM7XR: đồng bộ bộ quy ước v10.10.0 (cổng check-naming hết fail-open, chữ hợp đồng TsuMIND)

- **Mã phiếu**: 20261201-TM7XR - **Từ**: phiên điều phối `tsumind-standards` (01/12/2026) - **Đến**: phiên repo `tsudev-ui-flutter`
- **Trạng thái**: ĐÃ ĐÓNG (01/12/2026, phiên `tsudev-ui-flutter-4c`) - **Gốc**: phiếu `20261201-TM7X` ở `tsumind-standards`; CHANGELOG 10.10.0
- **Điều kiện bắt đầu**: PR v10.10.0 của `tsumind-standards` đã merge + có tag (trước đó chỉ đọc, không đồng bộ)

## 1. Việc chung

1. `./scripts/sync-standards.sh` lên v10.10.0. `scripts/check-naming.sh` mới: mẫu `allowlist-legacy.txt` sai cú pháp BRE
   hoặc `git grep` lỗi ⇒ thoát 2 (trước đây báo OK giả); quét cả tệp chưa commit. Chạy lại
   `NAMING_LEGACY=full ./scripts/check-naming.sh`: nếu cổng in "cảnh báo - mẫu ... ( | )" thì viết lại mẫu theo BRE
   (`^\(lib\|test\)/`) - mẫu kiểu ERE chưa từng có tác dụng, vi phạm thật có thể lộ ra.
2. Chữ hợp đồng đổi TsuDEV → TsuMIND, gói `tsudev_ui`/`@tsudev/ui` → `tsumind_ui`/`@tsumind/ui`: nếu repo hiển thị hoặc so nguyên
   văn các chuỗi này, đổi chuỗi + test trong cùng PR, gỡ dòng tương ứng khỏi `allowlist-legacy.txt`. Tên miền giữ `tsudev.com`.
3. Đổi tên job CI bắt buộc (nếu có): làm theo `TSUMIND_MIGRATION.md` 0.6.3 - mở PR đổi tên job, chờ các check khác xanh, rồi ghi
   phiếu sang phiên điều phối kèm số PR + cặp tên cũ/mới; phiên điều phối đổi ruleset; merge ngay. Tên mới nên trung tính
   (`Quy ước`, không chứa tên thương hiệu/gói). KHÔNG tự sửa ruleset.

## 2. Riêng repo này

Check bắt buộc: `Quy ước tsudev`, `Gói Flutter (tsudev_ui)`. Đổi chuỗi hợp đồng + test (PRODUCT_POLICY 3.7.3/7.5/7.6/4.2, CROSS_DEVICE 6-7, AUTH 14.4.3) và bộ quét QR hai tiền tố (CROSS_DEVICE 4.0). Gỡ bước CI kiểm cú pháp allowlist riêng (cổng chuẩn đã fail-closed).

## 3. Kết quả (phiên repo điền)

- 01/12/2026 (v0.12.0): mục 1.1 xong - `check-naming.sh` mới OK, 2 cảnh báo ngoặc nghĩa đen (không phải nhóm) đã viết lại
  (`tsu_pro_themes.g.dart` hết cần miễn vì tệp sinh lại thành `tsumind-pro-themes`; README dùng `.`). Mục 1.2 xong - 47
  dòng chữ hợp đồng lib/test/README đổi sang TsuMIND, gỡ toàn bộ khối allowlist chữ hợp đồng. Bộ quét QR nhận đúng
  `TsuXdLink.hosts` (hai tiền tố, không theo `--dart-define`). Gỡ bước CI kiểm allowlist riêng.
- Mục 1.3 (tên job CI): PR #24 (`Quy ước tsudev`→`Quy ước`, `Gói Flutter (tsudev_ui)`→`Gói Flutter`); phiếu
  `tsumind-standards/logs/handover/20261201-TM7XR-CK_*` + đã nhắn phiên điều phối. Chờ đổi ruleset ⇒ merge #24 ⇒ ĐÓNG phiếu.
- 01/12/2026: chủ dự án chạy `ruleset-check-rename.sh --ap` (phiếu TM7XR-CK, phiên `projects-40`); ruleset `main-bao-ve` #27699270 đòi `Quy ước`, `Quét lộ bí mật (gitleaks)`, `Gói Flutter` (phiên `-4c` kiểm lại bằng `gh api`). PR #24 mọi check xanh + `CLEAN` ⇒ merge `4bcec08`. Mục 1.1-1.3 xong ⇒ **ĐÓNG phiếu**.
