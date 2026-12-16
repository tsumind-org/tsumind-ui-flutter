# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - Chuẩn giao diện chung cho mọi app, màu được trùng (bộ quy ước 13.77.0)

- **Mã phiếu**: HD-0138
- **Loại**: HD (đổi hợp đồng dùng chung)
- **Từ**: `tsumind-org/tsumind-standards` (phiên điều phối) - **Đến**: `tsumind-org/tsumind-ui-flutter`
- **Thời điểm**: 10/12/2026
- **Trạng thái**: MỞ
- **Ưu tiên / hạn**: cao - các app Flutter chờ widget này
- **Phiếu liên quan**: HD-0136, [ADR-0033](https://github.com/tsumind-org/tsumind-standards/blob/main/docs/adr/0033-mau-duoc-trung-chuan-app-chung.md)

## 1. Bối cảnh

Chủ dự án chốt 10/12/2026: sản phẩm được dùng màu trùng nhau, chỉ bố cục website phải khác; mọi app máy tính, di động, tool dùng một chuẩn
tối giản có bóng mềm, kính nhẹ và nút gradient dịu. Giữa hai app chỉ khác màu chính, logo, nội dung.

## 2. Việc cụ thể

- [ ] Đồng bộ bộ quy ước lên `13.77.0` trở lên, sinh lại mọi tệp phụ thuộc token. Bộ sinh hoặc test kiểm danh sách vai trò cố định thì thêm
      `primary-from`, `primary-to`, `primary-shadow`, `highlight`.
- [ ] Đọc khối `app` của `design-tokens.json` (bo góc, bóng, kính, `button-edge`) vào theme của gói.
- [ ] Thêm widget dùng chung theo `DESIGN_SYSTEM.md` mục 5.1: nút chính gradient, nút phụ, thẻ nền đặc, thanh đầu/menu/hộp thoại kính mờ. Bảng
      giá trị: `.standards/templates/app-ui/README.md`.
- [ ] Đủ trạng thái hover, nhấn, focus, vô hiệu; tương phản cao hoặc tắt hiệu ứng trong suốt ⇒ nền đặc, không làm mờ.
- [ ] Ảnh vàng Sáng + Tối với ít nhất 2 sản phẩm; phát hành MINOR rồi báo các repo Flutter dùng gói.

## 3. Bằng chứng

- Bản phát hành: https://github.com/tsumind-org/tsumind-standards/releases/tag/v13.77.0
- Token cũ không đổi giá trị ở sản phẩm nào ngoài `tmylink`.

## 4. Bài học rút ra

- Hiệu ứng kính và gradient phải đo tương phản ở điểm xấu nhất; `forced-colors` ép màu nhưng giữ alpha nên phải tự đặt nền đặc.

## 6. Tiêu chí xong

- Việc ở mục 2 xong hoặc ghi `na` kèm lý do; cổng token và ảnh vàng đạt.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**:
- **Ngày**:
- **Ghi chú cho phiên gửi**:
