# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - Thứ tự làm: bản MAJOR (#40) rồi widget giao diện app (điều phối)

- **Mã phiếu**: XD-0074
- **Loại**: XD
- **Từ**: `tsumind-org/tsumind-standards` (phiên điều phối) - **Đến**: `tsumind-org/tsumind-ui-flutter`
- **Thời điểm**: 16/12/2026
- **Trạng thái**: ĐÃ XONG (một phần: xem mục 7)
- **Ưu tiên / hạn**: cao - Lotus Share (HD-0148) và các app Flutter đang chờ
- **AKB**: không
- **Phiếu liên quan**: XD-0073 (lotus-share), HD-0138, HD-0094, XD-0029, HD-0012 (qulythuchi), HD-0013 (sound-db), PR #40

## 1. Bối cảnh

Lotus Share bị chặn bởi PR #40 (gỡ `http`) và HD-0138 (widget). Kiểm 16/12/2026 trên `origin/main` hai app:

- Điều kiện giữ #40 ở trạng thái nháp ĐÃ HẾT: qulythuchi (`bbf0ced`) và sound-db (`b2de087`) không còn gọi API mà #40 gỡ. Chỗ khớp duy nhất
  là chuỗi trong test chặn của sound-db (`apps/app/test/pro_test.dart:322`).
- Cả hai app ghim SHA `024666b` (v0.17.0) nên bản MAJOR không làm hỏng bản đang dùng; app tự nâng khi sẵn sàng.
- #40 đang XUNG ĐỘT với `main` (nhánh thiếu 13 commit), CI xanh là của 04/12/2026 nên không còn giá trị.
- HD-0094 (gỡ Pro) cũng là thay đổi phá vỡ và chạm cùng vùng mã. Hai app còn dùng API Pro/`.tsulic`, sẽ gỡ theo HD-0093 và HD-0095.

## 2. Việc / đề xuất cụ thể

- [ ] **Bước 1 - một bản MAJOR duy nhất**: đưa `main` vào nhánh #40, gỡ xung đột; gộp luôn HD-0094 (gỡ Pro, thêm `TsuSupportDialog`,
      `showTsuOpenExternal`, `TsuLinkPolicy`) và XD-0029 (nâng ghim `tsulink`). Số phiên bản: `1.0.0` như #40 dự kiến. CI chạy lại xanh,
      rà độc lập, gộp, phát hành. CHANGELOG ghi rõ API đã gỡ và cách thay.
- [ ] **Bước 2 - MINOR kế tiếp**: HD-0138, lấy "Nhu cầu cụ thể của Lotus Share" ở XD-0073 mục 2 làm yêu cầu đầu vào.
- [ ] Báo lotus-share sau TỪNG bước; báo qulythuchi và sound-db sau bước 1.
- [ ] Commit các phiếu đang nằm chưa theo dõi ở `logs/handover/` (HD-0043, XD-0029, HD-0094, HD-0138, XD-0073, phiếu này).

## 3. Bằng chứng

- `git rev-list --left-right --count origin/main...origin/feat/tm11-major` = `13 2`; GitHub báo `CONFLICTING`.
- HD-0012 mục 7 và HD-0013 mục 7: hai app ghi không còn chặn bản MAJOR.

## 4. Bài học rút ra

- PR nháp chờ tín hiệu phải có người kiểm lại điều kiện: hai app đã báo xong từ 04-05/12 nhưng #40 vẫn nằm chờ tới 16/12.

## 5. Phương án và lý do

- Chọn: gộp #40 + HD-0094 thành một MAJOR, vì app chỉ phải di trú một lần.
- Loại: phát hành #40 trước rồi MAJOR thứ hai cho HD-0094 - Lotus Share có gói không `http` sớm hơn nhưng vẫn chờ HD-0138, hai app kia phải
  di trú hai lần. Nếu HD-0094 vướng lâu thì được tách và phát hành #40 trước.

## 6. Tiêu chí xong

- Bản MAJOR không còn `http` trong `pubspec.yaml`, đã phát hành; bản MINOR có widget của HD-0138; lotus-share xác nhận dùng được.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: Bước 1 xong: #40 gộp (a97d7c0), phát hành v1.0.0 (tag + Release), gồm HD-0094, HD-0227, XD-0029. Phiếu HD gửi qulythuchi, sound-db, lotus-share. Các phiếu chưa theo dõi đã commit. CÒN: bước 2 (HD-0138, MINOR) - làm ở phiên kế.
- **Ngày**: 17/12/2026
- **Ghi chú cho phiên gửi**: Đã đóng #40 thành một MAJOR duy nhất như đề xuất; HD-0094 không phải tách.
