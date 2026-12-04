# ADR-0002: Dùng `cryptography` (thuần Dart) để kiểm chữ ký Ed25519 của `.tsulic`

- **Trạng thái**: ĐÃ CHẤP NHẬN
- **Ngày**: 04/12/2026
- **Người quyết định**: phiên repo này (Phase NB1, `docs/PLAN.md`)
- **Liên quan**: PRODUCT_POLICY 7.4, ADR-0008 bộ quy ước mục 2.4, phiếu `20261202-NB1R`

## 1. Bối cảnh

Giấy phép ngoại tuyến `.tsulic` ký bằng Ed25519. `pointycastle` 4.0.0 (đang dùng cho ES256) không có Ed25519. Gói chỉ cần **kiểm**
chữ ký, không ký, không giữ khoá riêng.

## 2. Các phương án đã cân nhắc

Đo 04/12/2026 trên Dart VM và JS (`dart compile js`, Node): năm vector RFC 8032 mục 7.1, đảo bit chữ ký, dị bản `S + L` (RFC 8032 mục
5.1.7 bắt buộc từ chối).

| Phương án | Vector RFC 8032 | Từ chối `S + L` | Bảo trì, phụ thuộc |
| --- | --- | --- | --- |
| **A. `cryptography` 2.9.0** | Đạt (VM, JS) | Có | 11/2025, dint.dev, Apache-2.0; thêm `crypto`, `ffi` và gói nền của Dart |
| B. `ed25519_edwards` 0.3.2 | Đạt (VM, JS) | VM có, **JS không** | 08/2026, không có nhà phát hành xác minh, Apache-2.0; thêm `adaptive_number`, `fixnum` |
| C. `pinenacl` 0.6.0 | Đạt (VM, JS) | **Không** | 05/2024, MIT |
| D. Tự viết trên `pointycastle` | - | - | Loại: không tự viết mật mã khi có thư viện đạt |

Không phương án nào từ chối khoá công khai bậc nhỏ.

## 3. Quyết định

Chọn **A**, gọi thẳng `DartEd25519` với `DartSha512`: kết quả giống nhau ở mọi nền tảng, không phụ thuộc WebCrypto hay plugin. Đo được
khoảng 20 ms mỗi lần kiểm trên VM, 0,2-0,5 giây trên JS (lần đầu 1,4 giây) - chấp nhận được vì chỉ kiểm khi nhập và khi mở app.

Cách đọc hợp đồng 7.4 dưới đây là **TẠM THỜI**: bộ quy ước chưa nói rõ và đang xử lý ở phiếu `HD-0008` (repo `tsumind-standards`).
`MUST NOT` gắn tag phát hành có `TsuLicenseVerifier` hay cấp `.tsulic` thật trước khi phiếu có kết quả; kết quả khác thì sửa mã theo.

1. Chữ ký tính trên **byte của payload** (JSON chuẩn hoá), không phải trên chuỗi base64url.
2. Payload có đúng sáu trường của 7.4; trường lạ, khoá trùng hoặc JSON chưa chuẩn hoá ⇒ từ chối.
3. Giấy phép hết hạn vẫn đọc được để nhắc gia hạn; quyền Pro chỉ theo `isProActive(now)`.
4. Khoá công khai do app truyền vào. Khoá bậc nhỏ (kể cả 32 byte 0 giữ chỗ) bị chặn lúc dựng, vì ai cũng giả được chữ ký cho khoá đó.

## 4. Hệ quả

- (+) Kiểm `.tsulic` không cần mạng; test có vector RFC 8032 và `S + L` nên bản thư viện mới bị lỗi sẽ làm đỏ CI.
- (-) Thêm một thư viện mật mã cạnh `pointycastle`. `pointycastle` gỡ được khi bỏ JWS/DPoP ở bản MAJOR (Phase NB1).
- (-) Đồng hồ thiết bị bị chỉnh lùi thì giấy phép hết hạn vẫn mở Pro; không chống được khi ngoại tuyến (ADR-0008 đã chấp nhận rủi ro tương tự).
