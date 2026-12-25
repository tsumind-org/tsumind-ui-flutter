# ADR-0004: Cổng bắt buộc cập nhật cho app Flutter ở gói con riêng

- **Trạng thái**: ĐÃ CHẤP NHẬN
- **Ngày**: 25/12/2026
- **Người quyết định**: phiên điều phối bộ quy ước (AGENT_PROTOCOL 6.5)
- **Liên quan**: `APP_INTEGRITY.md` 2.1, 2.2, 6; phiếu HD-0217, HD-0261; ADR-0008 của bộ quy ước

## 1. Bối cảnh

- `APP_INTEGRITY.md` 2.2 buộc mọi app khoá khi có bản mới. `qulythuchi` và `sound-db` chưa có cổng; tsuscan, tsutmylink dùng lõi Rust riêng.
- `tsumind_ui` cam kết không gọi mạng và đã bỏ `cryptography` từ 1.0.0.

## 2. Các phương án

| Phương án | Ưu | Nhược |
| --- | --- | --- |
| A. Mỗi app tự viết | Không thêm gói | Mã kiểm chữ ký chép nhiều nơi, lệch nhau |
| B. Đặt trong `tsumind_ui` | Một gói | Mọi app dùng giao diện chung bị kéo mạng và `cryptography` |
| C. Gói con `packages/tsumind_update_gate` | Mã kiểm chữ ký một chỗ, `tsumind_ui` vẫn không mạng | Hai gói ghim cùng tag |

## 3. Quyết định

Chọn **C**, như ADR-0003.

- Kiểm chữ ký trước khi đọc nội dung; khoá công khai ghim trong mã; `alg` và `kid` phải đúng, tiêu đề không được có trường lạ.
- Bản đệm nằm ở chỗ người dùng ghi được nên kiểm lại chữ ký và hạn mỗi lần đọc. Bản kê cũ hơn bản đệm bị bỏ.
- Tải bản kê mới trước, chỉ dùng bản đệm khi không tải được bản nào hợp lệ. Nhờ vậy máy chủ hạ `latest` (nâng nhầm) là app mở khoá ở lượt
  kiểm sau, còn phát lại bản kê cũ thì không né được khoá.
- Không có bản kê nào còn hạn thì không khoá. Bản tự dựng (phiên bản sai khuôn) không khoá và không gọi mạng; app kiểm bằng `isActive`.
- Lớp khoá có `Navigator` riêng để hộp thoại của hai nút (hỏi mật khẩu bản sao lưu) hiện phía trên.
- Gói không tự mở trang tải: app truyền `onUpdate`, đi qua danh sách trắng của app. Trường `url` trong bản kê là dữ liệu lớp máy nên không đọc.
- Dùng `DartEd25519` thuần Dart để kết quả giống nhau ở mọi nền tảng.

## 4. Hệ quả

- Xoay khoá ký bản kê thì phải thêm khoá mới vào `tsuVersionKeys` và phát hành app trước khi máy chủ chuyển khoá.
- Người chặn mạng tới `tsumind.com` từ đầu sẽ không bị khoá; đây là giới hạn đã nêu ở `APP_INTEGRITY.md` mục 0.
