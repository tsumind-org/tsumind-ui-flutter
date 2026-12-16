# PLAN - tsumind-ui-flutter

> Kế hoạch theo Phase (`AGENT_PROTOCOL.md` mục 4.2). Nguồn việc: phiếu `logs/handover/`.

## Phase TM7 - Đổi tên TsuDEV → TsuMIND (phiếu `20261130-TM7`)

- [x] B0 đồng bộ bộ quy ước v10.7.0 (hai lượt, `--check` đạt)
- [x] B1 kiểm kê (`check-naming` full: 301 dòng trước → 0 dòng sau, STRICT thoát 0)
- [x] B2 `allowlist-legacy.txt` (BRE, có bước CI kiểm cú pháp mẫu)
- [x] B3 chữ hiển thị không thuộc hợp đồng → TsuMIND; chữ hợp đồng giữ nguyên văn (allowlist có lý do)
- [x] B4 gói `tsudev_ui` → `tsumind_ui` + gói tương thích `compat/tsudev_ui`; `TsuMindEntitlementsApi`, `notTsuMind`
- [x] B5 tài sản thương hiệu: gói không chứa logo/favicon (huy hiệu vẽ bằng mã, không mang chữ thương hiệu) - không có việc
- [x] B6 đường dẫn máy cũ: 0 dòng
- [x] B7 CI cổng tên STRICT
- [x] B8 định danh app/gói: gói thư viện không có applicationId/bundle ID; khoá lưu `tsu.*` không chứa `tsudev` - không cần chuyển dữ liệu
- [x] B9 một chỗ cấu hình tên miền `TsuMindEndpoints` (mặc định `tsudev.com`)
- [x] B10 updater/gói phân phối: không áp dụng (thư viện ghim tag git)
- [x] B11 URL GitHub `tsumind-org` (PR #14 của phiên điều phối) + bộ quy ước v10.7.0 (PR này)

Nghiệm thu: format + analyze + test xanh; `check-standards.sh`, `sync-standards.sh --check`, `check-naming` STRICT đạt.

## Phase LG4 - Mục Tài khoản thụ động, bỏ nhắc đăng nhập tự hiện (phiếu `20261126-LG4`)

- [x] `@Deprecated` `TsuSignInReminder`/`SignInReminderPolicy` (+ kiểu đi kèm) và `TsuSignInScreen` (AUTH 2.1)
- [x] `TsuAccountTile` theo AUTH 2.1 + 14.4 v10.7.0 (không thêm `TsuSignInSheet` - v10.7.0 ghi ngừng dùng, cấm màn chọn lối vào)
- [x] `removeLegacyLocalKeys` xoá thêm `tsu.signin_reminder.*`
- [x] Test ca 17 + golden Sáng/Tối (Flutter 3.47.8)
- [x] v0.11.0: PR #17 xanh, merge, tag, Release; mục 4 phiếu LG4

Nghiệm thu: format + analyze + test xanh; cổng quy ước, `check-naming` STRICT, `check-central-login` đạt; CI xanh.

## Phase TM7b - Phần chờ mở khoá

- [x] **Bật `tsumind.com`** (PR #41, gộp 04/12/2026, phát hành ở v0.13.0): đổi `TsuMindEndpoints.domain` mặc định sang `nextDomain` khi CẢ HAI đạt:
      `curl -sI https://tsumind.com/oidc/.well-known/openid-configuration` trả `200` với `issuer` mới (TM4 + TM5 + TM6
      của repo `tsumind`), VÀ bộ quy ước đổi tiền tố QR `CROSS_DEVICE_LOGIN.md` mục 3 T9. Đo 01/12/2026 09:20: `tsumind.com/oidc/.well-known/...`
      đã 200 nhưng `issuer` vẫn `https://tsudev.com/oidc` (chờ TM5); bản nháp T9 ở `tsumind-standards` nhận CẢ HAI tiền tố
      `https://tsudev.com/x/` + `https://tsumind.com/x/` (danh sách cố định mục 4.0) - ĐÃ làm ở v0.12.0 (`TsuXdLink.hosts`,
      bộ quy ước v10.10.0). Còn chờ: `issuer` mới (TM5) rồi đổi `TsuMindEndpoints.domain` mặc định. Phiếu sang repo `tsumind`: `~/projects/tsudev/logs/handover/20261201-UIF1_*` (01/12/2026: chốt issuer, issuer theo host trong chuyển tiếp).
      UIF1 trả lời 01/12/2026 (phiên `tsudev-53`): issuer đích chốt `https://tsumind.com/oidc` (`TsuMindEndpoints` không sửa);
      issuer theo host CHƯA bật (chờ TM5: DNS `id.tsumind.com`, cookie phiên) ⇒ GIỮ `domain = tsudev.com` tới khi phiếu UIF1 ghi "issuer theo host: BẬT".
      Phiếu bổ sung `20261201-UIF1B` (01/12/2026, ở repo `tsumind`, đã nhắn `tsudev-53`): 3 điều nghiệm thu đo được + xin mốc TM5
      (TM5 nằm trong phiếu `20261130-TM56`, còn việc 👤 OAuth callback).
      Mã SẴN: PR nháp #41 (`feat/tm7b-domain-tsumind`: domain mặc định + golden + test) - tín hiệu về thì rebase, đo lại 3 điều, gộp, phát hành MINOR.
      04/12/2026: cả 3 điều ĐẠT (điều 3 do phiên repo `tsumind` đo 03/12, phiếu `UIF1B` mục 3, đã đóng).
- [x] **Chữ hợp đồng** (v0.12.0, bộ quy ước v10.10.0, phiếu TM7XR): khi bộ quy ước đổi "TsuDEV Pro"/"Đã ủng hộ TsuDEV"/câu QR/thân 14.4.3 sang TsuMIND ⇒ đồng bộ
      `.standards`, sửa `lib/` + test cùng PR, xoá dòng allowlist tương ứng. Đề xuất đã gửi `tsumind-standards`
      (`logs/handover/20261201-TM7X_*`).
- [x] **Tên check CI bắt buộc**: đổi `Quy ước tsudev`/`Gói Flutter (tsudev_ui)` sang `Quy ước`/`Gói Flutter` theo
      `TSUMIND_MIGRATION` 0.6.3 (PR đổi tên job mở 01/12/2026, phiếu sang phiên điều phối đổi ruleset, rồi merge ngay) - tránh PR treo chờ check không tồn tại. Xong 01/12/2026: ruleset `main-bao-ve` đổi (chủ dự án chạy `--ap`), PR #24 merge `4bcec08`.
- [x] **Tên scope OIDC** `tsudev.entitlements`, `tsudev.xd`, mã lối vào `tsudev`: đổi khi IdP (repo `tsumind`, TM5) công bố
      tên mới, giữ đọc cả hai tới TM11. Phiếu `20261201-UIF1` ở repo `tsumind` (mục 2.3).
      UIF1 (01/12/2026): IdP công bố `tsumind.entitlements`/`tsumind.xd` SONG SONG `tsudev.*` tới TM11 (cùng quyền, có một tên xin được tên kia;
      403 JSON vẫn trả tên cũ, `WWW-Authenticate` liệt kê cả hai) - backend CHƯA deploy; đổi tài liệu/ví dụ scope khi `tsudev-53` báo đã deploy.
      Mã lối vào `tsudev`: máy chủ không có giá trị này (chỉ `idp_hint` google|github); nó chỉ nằm ở `TsuSignInScreen` đã ngừng dùng
      ⇒ QUYẾT ĐỊNH: không đổi tên, gỡ cùng `TsuSignInScreen` ở bản MAJOR (TM11).
      Xong 01/12/2026: IdP deploy (tsumind PR #439 `1fb942d`, đo `scopes_supported` ở cả hai host có `tsumind.*`) ⇒ README +
      chú thích khuyến nghị `tsumind.entitlements`/`tsumind.xd`, tên cũ còn nhận tới TM11 (không đổi mã - thư viện không tự xin scope).
      04/12/2026: discovery `https://tsumind.com/oidc` trả issuer mới (phiếu `20261203-TM5B`); PR #41 đã cập nhật theo `main`. Còn chờ đo điều 3: authorize + PKCE bằng app mẫu ⇒ `iss` mới.
- [x] **TM11** (xong ở v1.0.0, Phase MJ1): bỏ `compat/tsudev_ui`, `typedef TsudevEntitlementsApi`, getter `notTsudev` (bản MAJOR kế tiếp), khi mọi app
      Flutter đã chuyển `tsumind_ui`. Đo 01/12/2026: còn `qulythuchi`, `sound-db` (`tsudev_ui` v0.4.0) - phiếu `20261201-UIF2` ở hai repo đó.
      UIF2 `qulythuchi` xong 01/12/2026 (phiên `qulythuchi-fb`): ghim `tsumind_ui` v0.12.0, hết `tsudev_ui`/compat - PR qulythuchi#106
      (đã gộp). UIF2 `sound-db` xong 01/12/2026 (phiên `sound-db-77`): `tsumind_ui` v0.12.0, đã bỏ `TsuSignInScreen`
      (dùng `TsuAccountTile`), không dùng API `@Deprecated` - PR sound-db#75 ĐÃ GỘP (`a66d556`). qulythuchi#106 ĐÃ GỘP (`0aaef14`). Còn chặn TM11: LG4 qulythuchi (gỡ `TsuSignInScreen`/`TsuSignInOption`). **Điều kiện thêm trước khi xoá `TsuSignInScreen`/`TsuSignInOption` ở TM11**: màn chào
      `qulythuchi` còn dùng hai lớp này (gỡ theo LG4 của qulythuchi) ⇒ báo trước phiên `qulythuchi` để LG4 xong trước bản MAJOR. ĐÃ báo 01/12/2026: phiếu `20261201-UIF3` ở qulythuchi (chưa commit) + nhắn `qulythuchi-fb`. Bổ sung nghiệm thu `git grep` + mục phản hồi (mốc LG4).
      Mã SẴN: PR nháp #40 (`feat/tm11-major`); qulythuchi thử trước bằng `ref: feat/tm11-major`. Còn gãy ở qulythuchi:
      `onboarding.dart` + nhóm test `qr_sign_in_test.dart:95`. sound-db tương thích.

## Phase NB1 - Dữ liệu tuyệt đối ở thiết bị (phiếu `20261202-NB1R`, ADR-0008 bộ quy ước)

Kiểm kê 04/12/2026 (`package:http` trong `lib/`): `entitlements/entitlements_repository.dart` (JWS quyền lợi), `entitlements/jwks.dart`
(JWKS), `sign_in/tsu_xd_approver.dart` (đăng nhập chéo thiết bị). Cả ba ngoài E1-E5; hợp đồng JWS/DPoP là LỊCH SỬ (`PRODUCT_POLICY.md` 7.4.1).

- [x] ADR chọn thư viện Ed25519 cho Dart (so phụ thuộc, bảo trì, vector RFC 8032) - `docs/adr/0002-*.md`: `cryptography`.
- [x] Bộ kiểm `.tsulic` ngoại tuyến (`PRODUCT_POLICY.md` 7.4): khoá công khai do app truyền vào, kiểm `product`, `pro_until`, `revoked_lic`.
      Khoá ký thật do chủ dự án giữ; test chỉ dùng khoá giả.
- [x] Chốt byte được ký theo phiếu HD-0008 (đóng 04/12/2026, bộ quy ước v13.32.0): giữ nguyên mã, thêm test vector chung.
- [x] Huy hiệu, chủ đề Pro, nhắc gia hạn đọc quyền lợi từ `.tsulic`/cửa hàng thay JWS: `TsuProStatus`, `TsuLicenseStore`,
      `ProRenewal*` nhận `TsuProTerm` (04/12/2026). Play Billing phía app không có ngày hết hạn ⇒ `TsuProStatus.activeNow()`.
- [x] Gỡ ba đường mạng trên + mã cài đặt + đăng nhập ở bản MAJOR, sau khi qulythuchi và sound-db chuyển xong (gửi phiếu `HD`).
      Đã gửi phiếu (04/12/2026, sau v0.14.0): qulythuchi `HD-0012`, sound-db `HD-0013`. CHỜ hai phiếu báo xong. Gỡ chung một bản MAJOR
      với TM11 (PR nháp #40) để app chỉ phải nâng một lần.
      Mã SẴN (04/12/2026) trên nhánh `feat/tm11-major` (PR nháp #40, đã rebase lên v0.14.0): gỡ JWS/JWKS/DPoP/`InstallationId`/XD/
      `TsuAccountTile`, bỏ `http` + `pointycastle`, `removeLegacyLocalKeys` xoá thêm khoá cũ; 109 test đạt, cổng tên + đường mạng đạt.
      sound-db nhận HD-0013 (Phase S8 của sound-db, sau S4). Còn: hai phiếu báo xong ⇒ bỏ nháp, chọn số phiên bản (1.0.0 dự kiến -
      hỏi chủ dự án), gộp, gắn tag, báo app.
- [x] `network-egress.json` (`"kind": "library"`, `update_hosts: []`); `check-network-egress.sh` đạt (04/12/2026, v0.14.0). Cổng quét tĩnh
      không thấy URL ghép chuỗi của ba đường cũ ⇒ README ghi rõ ba đường này cho tới bản MAJOR.

## Phase TL3 - Màn "Đồng bộ thiết bị" (phiếu `20261202-TL3`, `HD-0005`)

- [x] Chốt kiến trúc + bố cục: ADR-0003 (giao diện `TsuLinkController` trong `tsumind_ui`, gói con `packages/tsumind_ui_link` bọc `LinkNode`
      `tsulink` v0.11.0). Chủ dự án chọn bố cục "danh sách + nút Thêm" (04/12/2026).
- [x] `lib/src/device_sync/`: kiểu Dart thuần + `TsuLinkController` + `TsuLinkException` (mã khớp `LinkErrorCode`), xuất từ `tsumind_ui.dart`.
- [x] `TsuLinkSyncScreen` + chuỗi (chỉ tiếng Việt - HD-0018/ADR-0021): máy này, danh sách (Đồng bộ + tiến độ trên dòng), Thêm thiết bị (bảng dưới: Hiện mã QR / Quét mã QR
      qua `scanQr` app truyền), hộp thoại so 6 chữ số, ánh xạ lỗi (hết hạn, khoá 10 phút, lược đồ khác ⇒ nhắc cập nhật).
- [x] L4: `open()` khi hiện, `close()` khi rời màn hoặc 10 phút không hoạt động - test widget bằng controller giả.
- [x] Test widget đủ 5 phần + golden Sáng/Tối; `flutter analyze --fatal-infos` + test xanh.
- [x] `packages/tsumind_ui_link`: `LinkNodeController` (discovery ⇒ addr, `listen`/`serveOne` khi màn mở, `syncWith` ⇒ tiến độ, `LinkCancel`);
      CI analyze gói con. Không tự cài mật mã (L7); thiếu API ⇒ phiếu ngược về tsulink.
- [x] README + CHANGELOG (ghi phiên bản `tsulink`), phát hành MINOR (v0.15.0, 05/12/2026 - sau sự cố #54 lỡ đích, PR #55); điền phiếu TL3 mục 4, HD-0005; báo `tsulink-e0` và phiên tsuscan.

Tiêu chí nghiệm thu: màn đủ 5 phần, cổng nghe đóng khi rời màn (test), analyze + test xanh, hai phiếu được báo.

## Kế hoạch huy hiệu

| Mã | Huy hiệu | Trạng thái | Hồ sơ | Hạn | Người làm |
| --- | --- | --- | --- | --- | --- |
| C1 | OpenSSF Best Practices | đạt passing (16948) ⇒ silver | `docs/best-practices.md` | 31/01/2027 | agent |
| C2 | OpenSSF Scorecard | 6.9 (đo 04/12/2026), đích >= 7 | `.github/workflows/scorecard.yml` | 31/01/2027 | agent |
| C3 | Chữ ký + chứng thực bản phát hành | chưa (Release v0.12.0 không có tệp đính kèm) | - | 31/01/2027 | agent |
| C10 | Nhãn hiệu | không áp dụng: có phí (nguyên tắc chi phí 0) | - | - | - |
| C11 | Quyền tác giả | không áp dụng: có phí (nguyên tắc chi phí 0) | - | - | - |

## Phase MJ1 - Bản MAJOR 1.0.0 (phiếu XD-0074 bước 1; gồm #40, HD-0094, HD-0227, XD-0029)

- [x] Đưa `main` (v0.17.0) vào `feat/tm11-major`, gỡ xung đột, test xanh.
- [x] Đồng bộ bộ quy ước v13.102.0; rà sâu định kỳ (`gh-ra-quet.sh --sau --cong --ghi-nhat-ky`).
- [x] Gỡ Pro: huy hiệu, `.tsulic`, màn mua, chủ đề Pro, nhắc gia hạn, `cryptography`; `removeLegacyLocalKeys` xoá `tsu.pro_*`, `tsu.licenses`.
- [x] `TsuLinkPolicy`, `showTsuOpenExternal`, `TsuSupportDialog` + nút "Đồng hành" theo mẫu `UNG_HO_VA_MO_NGOAI_APP.md`; test đủ bảng ca mục 3 điểm 9, gồm bản dựng `play`.
- [x] `tsumind_ui_link` ghim `tsulink` v0.13.1 (`5e44d6b`, XD-0029).
- [x] README, CHANGELOG 1.0.0 (API đã gỡ + cách thay), AGENTS, ARCHITECTURE, THREAT_MODEL, SECURITY, `network-egress.json`.
- [x] CI xanh, rà độc lập (làn C), gộp #40, tag + Release `v1.0.0`; phiếu + nhắn lotus-share, qulythuchi, sound-db.

Nghiệm thu: `pubspec.yaml` không còn `http`/`pointycastle`/`cryptography`; lệnh `git grep` ở mục 6 phiếu HD-0094 không còn kết quả trong mã; analyze + test + cổng xanh.
