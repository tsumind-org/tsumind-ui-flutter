# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - Huy hiệu "bản cũ" chấm than vàng/đỏ (APP_INTEGRITY.md mục 2.6)

- **Mã phiếu**: 20261203-HD9R (`HD` - quy tắc mới áp mọi repo sản phẩm, phiếu gốc `20261203-HD9` ở bộ quy ước)
- **Từ**: tsumind-standards (phiên điều phối) - **Đến**: tsudev-ui-flutter
- **Thời điểm**: 03/12/2026
- **Trạng thái**: HOÀN THÀNH
- **Ưu tiên / hạn**: vừa - TRƯỚC bản phát hành kế tiếp có cổng phiên bản (cổng 5e báo LƯU Ý khi thiếu `update_gate.badge`)
- **AKB**: không

## 1. Bối cảnh

Chủ dự án chốt 03/12/2026 (qua tsuguard): app chưa lên bản mới nhất mang **dấu chấm than ở góc dưới phải biểu tượng** - **vàng** khi chậm
1 bản, **đỏ** khi chậm ≥ 2 bản - thống nhất toàn hệ, dùng ĐÚNG bộ biểu tượng chung (bóng kính 3D, gradient). Bộ quy ước `13.14.0`:
`APP_INTEGRITY.md` v2.1.0 mục 2.6 + `templates/update-badge/` (SVG/PNG 16-256/ICO, bản `-small` và `-hc`, công cụ `ghep-huy-hieu.mjs`).

## 2. Việc cần làm

- [ ] `sync-standards.sh` lên `13.14.0`; đọc `APP_INTEGRITY.md` mục 2.6 + `.standards/templates/update-badge/README.md`.
- [ ] Ghép biểu tượng: `npm i -D sharp@0.35.5` rồi `node .standards/templates/update-badge/ghep-huy-hieu.mjs --icon <icon vuông >= 256 px> --ra <thư mục> --hc`; commit đầu ra.
- [ ] Hiện huy hiệu ở mọi nơi app tự vẽ được biểu tượng (bảng "Nơi hiện" mục 2.6: khay + overlay thanh tác vụ Windows, trong app, ảnh lớn
  thông báo Android, favicon web); nhãn trợ năng vi/en đúng nguyên văn; bản `-hc` khi tương phản cao; gỡ huy hiệu khi `k` = 0.
- [ ] Đếm `k` từ `recent` của bản kê đã kiểm chữ ký (thiếu `recent` ⇒ vàng); KHÔNG thêm lượt mạng.
- [ ] Test: `k` = 0 không huy hiệu, `k` = 1 vàng, `k` ≥ 2 đỏ, thiếu `recent` ⇒ vàng.
- [ ] `app-integrity.json`: `update_gate.badge` = `{"icons": "...", "test": "..."}` (sản phẩm không giao diện: `{"na": "<lý do>"}`); cổng 5e ĐẠT.
- [ ] **Riêng repo này (thư viện UI dùng chung)**: widget `TsuUpdateBadge` (đặt huy hiệu góc dưới phải một widget biểu tượng, chọn `-small`/`-hc` theo cỡ + `MediaQuery.highContrast`, `Semantics` = nhãn trợ năng) + hàm thuần `demBanCham(recent, latest, current)` theo mục 2.6 (có test 4 ca). Các app Flutter dùng lại, không tự viết.
- [ ] Repo chưa có cổng phiên bản (mục 2.2) ⇒ làm cùng lúc với cổng; chưa phát hành bản nào ⇒ ghi Phase vào `docs/PLAN.md`, không cần làm ngay.

## 3. Bằng chứng

- Phiếu gốc `tsumind-standards/logs/handover/20261203-HD9_huy-hieu-cham-than-ban-cu.md`; `APP_INTEGRITY.md` v2.1.0 mục 2.6, 8.1.

## 4. Bài học rút ra

- App chạy nền không tự bật cửa sổ chỉ để báo cập nhật: huy hiệu trên biểu tượng + modal khi người dùng mở là đủ, ít làm phiền.
- Một ký hiệu chung toàn hệ: người dùng học một lần, nhận ra ở mọi app.

## 5. Phương án và lý do

| Phương án | Ưu | Nhược | Bên đề xuất |
| --- | --- | --- | --- |
| Bộ huy hiệu chung + công cụ ghép (chọn) | Thống nhất, tái lập được, 0 đồng | Mỗi repo phải ghép + test | chủ dự án / bộ quy ước |
| Mỗi app tự vẽ | Nhanh | Không đồng bộ | - |

## 6. Tiêu chí xong

- Huy hiệu vàng/đỏ hiện đúng ở các nơi mục 2.6, test 4 ca đạt, `app-integrity.json` có `update_gate.badge`, cổng 5e ĐẠT.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: `demBanCham` + `TsuUpdateBadge` + ảnh huy hiệu đi kèm gói (v1.2.0), test các ca `k` = 0/1/≥2/thiếu `recent`, golden Sáng/Tối. Bộ quy ước đã ở `13.102.0`. Nhãn chỉ tiếng Việt (ADR-0021). `app-integrity.json`/`ghep-huy-hieu.mjs` không áp dụng: thư viện không có biểu tượng app hay bản phát hành cho người dùng; việc đó thuộc từng repo app.
- **Ngày**: 17/12/2026
- **Ghi chú cho phiên gửi**: app Flutter ghim `v1.2.0` rồi dùng widget; khay/thanh tác vụ/thông báo vẫn do app ghép.
