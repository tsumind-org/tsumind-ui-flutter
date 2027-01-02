# Nhật ký thay đổi

Theo [Keep a Changelog](https://keepachangelog.com/vi/1.1.0/) và SemVer.

## [Chưa phát hành]

## [3.0.0] - 02/01/2027

### Đổi

- Giao diện app chuyển sang kiểu phẳng hoàn toàn (ADR-0074 của bộ quy ước): nút một màu, bề mặt nền đặc, không gradient, không bóng, không kính mờ.
  Nút và ô bo 6px, thẻ và hộp thoại bo 8px. Rê chuột và nhấn đổi màu nền, nút không còn xê dịch. Menu và hộp thoại tách khỏi nền bằng viền.
- `TsuAppColors` thêm `primaryHover`, `primaryActive`, `surfaceHover`, `surfaceActive`, `dangerHover`, `dangerActive`. Hàm dựng `TsuAppColors(...)` nhận
  `primaryHover`, `primaryActive` thay cho `primaryFrom`, `primaryTo`, `primaryShadow`; app dùng `tokens`, `fromPrimary`, `fromScheme` không phải sửa.
- `glassEffects`, `solidOf`, `glass*`, `shadow*`, `primaryFrom`, `primaryTo` còn đó cho mã cũ biên dịch được nhưng không còn tác dụng. App bỏ công tắc "Hiệu ứng".

## [2.3.0] - 25/12/2026

### Thêm

- `tsumind_update_gate` 1.2.0: khoá bản không chính thức trên Android (APP_INTEGRITY 2.3). Bản phát hành ghim vân tay chứng thư bằng
  `--dart-define=TSU_APK_CERT_SHA256`; gói ký bằng khoá khác, hoặc không đọc được chữ ký, thì hiện "Phiên bản không chính thức" với đúng hai nút. Không truyền
  thì không kiểm. Gói con thành plugin Android (Java), không thêm quyền, không gọi mạng.

## [2.2.0] - 25/12/2026

### Thêm

- `tsumind_update_gate` 1.1.0: huy hiệu bản cũ (APP_INTEGRITY 2.6). `TsuUpdateGate.soBanCham` đếm số bản chậm từ bản kê; `TsuUpdateGateView(logo:)` hiện
  logo kèm huy hiệu ở hộp thoại khoá; Windows có huy hiệu ở nút thanh tác vụ (thêm thư viện `windows_taskbar`, MIT, không gọi mạng).

## [2.1.1] - 25/12/2026

### Thêm

- `tsumind_update_gate` 1.0.1: `TsuGateBackObserver` cho app dùng `MaterialApp` không có router, để nút Quay lại của Android tác động vào lớp khoá.

## [2.1.0] - 25/12/2026

### Thêm

- Gói con `packages/tsumind_update_gate` 1.0.0 (ADR-0004): kiểm bản kê phiên bản có chữ ký và khoá app khi kênh của app có bản mới, đúng hai nút
  "Cập nhật ngay" và "Xuất dữ liệu", không có nút bỏ qua (APP_INTEGRITY 2.2). `tsumind_ui` không đổi API và vẫn không gọi mạng.

### Đổi

- CI dựng bằng Flutter 3.50.3 (HD-0241). Import `flutter/material.dart` tạm bỏ qua cảnh báo lỗi thời; chuyển sang gói `material_ui` phải làm cùng lúc với mọi app dùng gói này.

## [2.0.0] - 24/12/2026

Bản MAJOR: gỡ API theo ADR-0047 của bộ quy ước (không donate, ủng hộ, đồng hành).

### Gỡ

- `TsuSupportButton`, `TsuSupportDialog`, `TsuSupport` và cờ dựng `TSU_KENH`. Không app nào của hệ đang dùng. App còn gọi thì xoá lối vào đó, không thay bằng gì.

### Đổi

- Mẫu hợp đồng của modal mở ra ngoài app đổi tên thành `MO_NGOAI_APP.md`; hành vi và danh sách trắng giữ nguyên.
- Đồng bộ bộ quy ước `v13.144.0`.

## [1.2.0] - 17/12/2026

Bản MINOR (HD9R): huy hiệu "bản cũ", `APP_INTEGRITY.md` mục 2.6. Không đổi API cũ.

### Thêm

- `demBanCham(current:, recent:, latest:)`: số bản app đang chậm, từ bản kê đã kiểm chữ ký.
- `TsuUpdateBadge`: chấm than vàng (chậm 1 bản) / đỏ (từ 2 bản) ở góc dưới phải biểu tượng; bản tương phản cao; tooltip + nhãn trợ năng
  tiếng Việt (ADR-0021). Ảnh huy hiệu đi kèm gói ở `assets/update_badge/`.

## [1.1.0] - 17/12/2026

Bản MINOR (HD-0138, XD-0073): widget chuẩn giao diện app, `DESIGN_SYSTEM.md` mục 5.1 / ADR-0033. Không đổi API cũ.

### Thêm

- `TsuAppUiTheme` (`ThemeExtension`, `TsuAppUiTheme.fromColorScheme`), `TsuAppColors` (`tokens`, `fromPrimary`, `fromScheme`),
  `TsuAppMetrics`. Màu chính nhận giá trị bất kỳ (màu hệ thống, tự chọn, OLED, Yaru): chữ trên nút tự chọn lại để đủ 4.5:1
  ở mọi điểm của gradient (test quét 360 sắc độ).
- `TsuButton` (chính gradient, phụ, nguy hiểm; `TsuButton.icon`; hover/nhấn/focus/vô hiệu) thay `FilledButton`.
- `TsuCard` (nền đặc), `TsuGlass`, `TsuAppBar` (dùng ở `Scaffold.appBar`), `TsuDialog` (thay `AlertDialog`, `solidBody` cho thân có ô nhập),
  `TsuPopupMenuButton` (thay `PopupMenuButton`), `TsuDropdown` (thay `DropdownButton`).
- Nền đặc, không làm mờ khi `MediaQuery.highContrast` hoặc `TsuAppUiTheme.glassEffects == false` (công tắc "Hiệu ứng" của app).
- Golden 2 sản phẩm (lotus, sounddb) x Sáng/Tối.

### Giới hạn đã biết

- Menu thả (`TsuPopupMenuButton`, `TsuDropdown`) dùng nền ĐẶC `bg-surface`: `PopupMenuButton` của Flutter không cho làm mờ nền sau menu
  (mục 5.1 cho phép nền đặc khi không làm mờ được). Thanh đầu và hộp thoại có kính thật.

## [1.0.0] - 17/12/2026

Bản MAJOR (XD-0074): gộp TM11, NB1, gỡ TsuMIND Pro (HD-0094, ADR-0030 bộ quy ước) và chữ "Đồng hành" (HD-0227, ADR-0038).
App chỉ phải di trú một lần.

### Gỡ (phá vỡ) và cách thay

| API đã gỡ | Cách thay |
| --- | --- |
| `TsuBadge`, `TsuNameWithBadge`, `TsuBadgeKind` | Bỏ; hiện tên bằng `Text`. Không còn huy hiệu |
| `TsuProTheme*`, `tsuResolveProTheme`, `tsuApplyProTheme`, `TsuProAvatarFrame` | Bỏ; dùng chủ đề màu của app |
| `ProPurchaseSheet`, `showProPurchaseSheet`, `ProBenefit` | Bỏ; thay lối vào bằng `TsuSupportButton` ở Cài đặt và Giới thiệu |
| `ProRenewal*`, `maybeShowProRenewal`, `TsuProTerm` | Bỏ |
| `TsuLicense*`, `TsuProStatus` | Bỏ; không còn giấy phép `.tsulic`. Gọi `removeLegacyLocalKeys` để xoá `tsu.licenses` và `tsu.pro_*` |
| `Entitlement*`, `TsuMindEntitlementsApi`, `TsudevEntitlementsApi`, `DiscoveryJwks`, `StaticJwks`, `JwksSource`, `Es256PublicKey`, `parseJwks` | Bỏ; không còn máy chủ quyền lợi |
| `DpopSigner`, `DpopKey`, `SoftwareDpopKey`, `jwkThumbprint`, `InstallationId` | Bỏ (ADR-0008) |
| `TsuXd*`, `TsuSignIn*`, `SignInReminder*`, `TsuAccount*` | Bỏ; app không có tài khoản. Đồng bộ giữa máy dùng `TsuLinkSyncScreen` |
| `TsuMindEndpoints.paymentPolicy`, `legacyDomain`, `oidcIssuer`, `entitlements`, `privacySignIn` | Bỏ; còn `domain`, `nextDomain`, `origin`, `terms` |
| Gói tương thích `compat/tsudev_ui` (TMNC-EXCEPTION: tên gói cũ) | Import `package:tsumind_ui/tsumind_ui.dart` |

Phụ thuộc bỏ: `http`, `pointycastle`, `cryptography`. Phụ thuộc thêm: `url_launcher`.

### Thêm

- `TsuSupportButton`, `TsuSupportDialog`, `TsuSupport`: nút "Đồng hành" và modal "Mời tác giả ly cà phê"; bản dựng
  `--dart-define=TSU_KENH=play|appstore` không có nút.
- `showTsuOpenExternal`, `TsuLinkPolicy`: modal xác nhận + danh sách trắng URL cho mọi lối ra ngoài app.
- `removeLegacyLocalKeys` xoá thêm khoá tài khoản, `tsu.dpop.key`, `tsu.licenses` và hai mốc nhắc gia hạn Pro.

### Đổi

- Gói con `tsumind_ui_link` 1.0.0 ghim `tsulink` **v0.13.1** (SHA `5e44d6b`, vá dựng Android `compileSdk 37`; XD-0029). App gỡ được
  `dependency_overrides` cho `tsulink`.

## [0.17.0] - 05/12/2026

### Thêm

- Quyền GHI theo thiết bị trên màn "Đồng bộ thiết bị" (TL5, ADR-0003 mục 5): kiểu `TsuLinkAccess`, `TsuLinkAccessMode`, `TsuLinkAccessItem`;
  `TsuLinkDevice.access` (mặc định "Đọc và ghi"); giao diện tuỳ chọn `TsuLinkAccessControl.setDeviceAccess`. Dòng thiết bị ghi "Chỉ đọc" /
  "Giới hạn: ..." khi khác mặc định; menu ⋮ → "Quyền của thiết bị" mở bảng ba lựa chọn. `TsuLinkSyncScreen.accessItems` khai mục cho
  "Giới hạn". Chuỗi mới trong `TsuLinkSyncStrings` có giá trị mặc định. Không phá vỡ API: controller cũ không cài `TsuLinkAccessControl`
  thì màn ẩn mục.
- Gói con `tsumind_ui_link` 0.17.0: `LinkNodeController` cài `TsuLinkAccessControl` (bọc `LinkNode.setDeviceAccess`) và đọc
  `LinkDevice.access`.

## [0.16.0] - 05/12/2026

### Đổi

- Gói con `packages/tsumind_ui_link` 0.16.0 ghim `tsulink` **v0.12.0** (SHA `808c630`, thẻ có thể bị dời) - bản vá bảo mật của tsulink:
  quyền GHI theo thiết bị kiểm ở bên nhận (`LinkNode.setDeviceAccess`, `LinkDevice.access`, ADR-0008 của tsulink), kho mã hoá
  `LinkNode.openEncrypted` + `generateStorageKey` (ADR-0007), panic trong lõi không còn làm sập app, tiến độ đúng thứ tự. App dùng thẳng
  `LinkNode` cho hai API mới; `LinkNodeController` nhận cả node mở bằng `openEncrypted`. Không đổi API của `tsumind_ui`.

## [0.15.0] - 05/12/2026

### Thêm

- Màn "Đồng bộ thiết bị" `TsuLinkSyncScreen` (LOCAL_SYNC.md mục 8, ADR-0003, phiếu TL3): máy này, danh sách thiết bị đã ghép đôi
  (nút Đồng bộ + tiến độ trên dòng, gỡ thiết bị), nút "Thêm thiết bị" (Hiện mã QR có đếm ngược / Quét mã QR qua `scanQr` của app /
  So mã số), hộp thoại so 6 chữ số. L4: `open()` khi hiện, `close()` khi rời màn, app chạy nền hoặc 10 phút không thao tác.
- Giao diện thuần Dart `TsuLinkController`, `TsuLinkHost`, `TsuLinkSas`, `TsuLinkCancel`, `TsuLinkException` (mã khớp `LinkErrorCode`
  của `tsulink` v0.11.0). `tsumind_ui` không kéo thư viện native; cài đặt bọc `tsulink` ở gói con `packages/tsumind_ui_link`.
- `TsuQrView`: vẽ mã QR. Phụ thuộc mới: `qr` (BSD-3-Clause, thuần Dart).
- Chuỗi của màn chỉ tiếng Việt (ADR-0021 bộ quy ước, phiếu HD-0018).
- Gói con `packages/tsumind_ui_link` 0.15.0: `LinkNodeController` bọc `LinkNode` của `tsulink` **v0.11.0** (git tag). App dùng plugin
  `tsulink` thêm phụ thuộc `tsumind_ui_link` (git, `path: packages/tsumind_ui_link`, cùng tag). `network-egress.json`: `local_network: true`
  (E4 - đồng bộ trong mạng nội bộ qua `tsulink`).

## [0.14.0] - 04/12/2026

### Thêm

- `TsuProStatus`: quyền lợi trên thiết bị từ `.tsulic` hoặc cửa hàng (ADR-0008). Có `isPro`, `badge()` (lọc theo lựa chọn hiện/ẩn
  của PRODUCT_POLICY 4.1), `merge()`. `TsuProStatus.activeNow()` cho cửa hàng không trả ngày hết hạn ở phía app (Play Billing):
  có Pro, không nhắc gia hạn.
- `TsuLicenseStore`: lưu `.tsulic` đã nhập (khoá `tsu.licenses`), kiểm lại chữ ký và `revoked_lic` mỗi lần đọc.
- `TsuProTerm`: giao diện thời hạn Pro mà `ProRenewal*` cần.
- `network-egress.json` (`kind: library`, không `update_hosts`); cổng `check-network-egress.sh` đạt (ADR-0008 bộ quy ước).

### Đổi

- `maybeShowProRenewal`, `ProRenewalController.check`, `ProRenewalPolicy.decide` nhận `TsuProTerm` thay `EntitlementState`.
  `EntitlementState` vẫn dùng được (đã cài `TsuProTerm`), nên không phá vỡ app cũ.
- `TsuBadgeKind` chuyển sang `lib/src/badge/tsu_badge_kind.dart`; vẫn xuất từ `package:tsumind_ui/tsumind_ui.dart`.

## [0.13.0] - 04/12/2026

### Thêm

- `TsuLicenseVerifier`, `TsuLicense`: kiểm giấy phép ngoại tuyến `.tsulic` (PRODUCT_POLICY 7.4, ADR-0002). Phụ thuộc mới: `cryptography`.
  Test chạy bộ vector chung của bộ quy ước v13.32.0.

### Đổi

- `TsuMindEndpoints.domain` mặc định `tsumind.com` (issuer `https://tsumind.com/oidc`, API quyền lợi, trang chính sách, chữ
  "Bạn sẽ đăng nhập tại" của `TsuAccountTile` + golden). IdP trả issuer theo host, JWKS chung; app đã cài vẫn dùng tên
  miền cũ tới TM11. Quay về: `--dart-define=TSUMIND_DOMAIN=<tên miền cũ>`.
- Tài liệu + chú thích: scope OIDC khuyến nghị `tsumind.entitlements`/`tsumind.xd` (IdP công bố 01/12/2026, phiếu UIF1R);
  tên cũ `tsudev.*` vẫn nhận tới TM11 (TMNC-EXCEPTION: tên scope do IdP quy định). Không đổi mã.
- Bộ quy ước v10.10.0 → v13.32.0.

## [0.12.0] - 01/12/2026

Đồng bộ bộ quy ước **v10.10.0** (phiếu `20261201-TM7XR`): chữ hợp đồng TsuDEV → TsuMIND, bộ quét QR hai tiền tố. Không
phá vỡ API; chữ hiển thị đổi (app nâng `ref` thấy chữ mới ở bản kế tiếp, PRODUCT_POLICY v3.1.0 không cần ân hạn).

### Thêm

- `TsuXdLink.hosts` - danh sách tiền tố QR ĐÓNG, viết cứng (`CROSS_DEVICE_LOGIN` v1.3.0 mục 3 T9 + 4.0): tên miền cũ và
  `tsumind.com`; test từ chối subdomain (`id.`, `www.`), `<host>.evil.io`, `evil<host>`, cổng khác, http, host lạ.

### Đổi

- Chữ hợp đồng nguyên văn theo `PRODUCT_POLICY` v3.1.0 (3.7.3, 4.2, 7.5, 7.6), `CROSS_DEVICE_LOGIN` v1.3.0 (6.3, 7),
  `AUTH_AND_ACCOUNT` v5.1.0: "TsuMIND Pro", "Đã ủng hộ TsuMIND"/"Supported TsuMIND", "Mã QR này không phải của TsuMIND.",
  cảnh báo mã khớp, câu định vị, chủ đề Pro, thân lời nhắc (ngừng dùng). Golden ProRenewal cập nhật.
- `TsuXdLink.parse` kiểm host theo `TsuXdLink.hosts`, không còn theo `TsuMindEndpoints.domain` (`--dart-define` không
  nới/thu hẹp được bộ quét).
- Tệp sinh chủ đề Pro theo `pro-themes.json` mới (`tsumind-pro-themes`).
- Bộ quy ước v10.7.0 → v10.10.0; CI bỏ bước kiểm cú pháp `allowlist-legacy.txt` riêng (cổng `check-naming.sh` mới thoát
  2 khi mẫu lỗi); gỡ các dòng allowlist chữ hợp đồng.

### Ngừng dùng

- `TsuXdLink.host` - dùng `TsuXdLink.hosts`; bỏ ở TM11.

## [0.11.0] - 01/12/2026

Không nhắc đăng nhập tự động (phiếu `20261126-LG4`, `AUTH_AND_ACCOUNT` 2.1 + 14.4 của bộ quy ước **v10.7.0**). Không phá
vỡ: API cũ còn, chỉ đánh dấu ngừng dùng.

### Thêm

- `TsuAccountTile` + `TsuAccountStrings`, `TsuAccountState`, `TsuAccountStatus`: mục Tài khoản thụ động trong Cài đặt -
  "Chưa đăng nhập" / "Phiên đã hết hạn - Đăng nhập lại", đúng hai loại nút **Đăng nhập trên trình duyệt** và **Mở trang
  tài khoản** (mục 2.1), "Vì sao nên đăng nhập?" (`/privacy#dang-nhap`), tên miền nhận diện; đã đăng nhập: tên, email,
  `restricted`/`suspended` do máy chủ trả (nhãn + icon + lý do + Khiếu nại), Đăng xuất, Xoá tài khoản. Không tự hiện,
  không nút tô màu/tự lấy tiêu điểm, không ô nhập, không gói mạng.
- `legacySignInReminderKeys`; test ca 17 (AUTH 16): 5 phiên, đồng hồ qua 30 ngày ⇒ 0 bề mặt N1-N4, 0 kết nối HTTP trước
  khi bấm; golden Sáng/Tối mục Tài khoản.

### Đổi

- `removeLegacyLocalKeys` xoá thêm `tsu.signin_reminder.next_at`, `tsu.signin_reminder.dismiss_count` (14.4.2 điểm 6).
  App gọi mỗi lần khởi động (vô hại khi gọi lại).

### Ngừng dùng (gỡ ở bản MAJOR kế tiếp)

- `TsuSignInReminder`, `SignInReminderPolicy`, `SignInReminderConditions`, `SignInReminderResult`,
  `SignInReminderStrings` (14.4.1 cấm mọi lời nhắc tự hiện). App gỡ lời gọi `maybeShow`.
- `TsuSignInScreen`, `TsuSignInStrings`, `TsuSignInOption` (2.1: màn chọn lối vào chỉ cổng vẽ). Phiếu LG4 (soạn theo
  v8.0.0) có nêu `TsuSignInSheet`; bộ quy ước v10.7.0 mục 2.1 + 14.4.4 cấm màn chọn lối vào trong app và ghi
  `TsuSignInSheet` ngừng dùng ⇒ **không thêm**. Chức năng cần tài khoản gọi thẳng luồng trình duyệt của app.

## [0.10.0] - 01/12/2026

Đổi tên TsuDEV → TsuMIND (phiếu `20261130-TM7`, bộ quy ước **v10.7.0**). **Thay đổi phá vỡ** cho app: tên gói.

### Đổi

- Gói `tsudev_ui` → **`tsumind_ui`** (`lib/tsumind_ui.dart`). App đổi khoá phụ thuộc + `import 'package:tsumind_ui/tsumind_ui.dart';`.
  App chưa kịp đổi ghim gói tương thích `compat/tsudev_ui` (chỉ re-export, `path: compat/tsudev_ui`; bỏ ở TM11).
- `TsudevEntitlementsApi` → `TsuMindEntitlementsApi` (tên cũ còn là `typedef` `@Deprecated`);
  `TsuXdStrings.notTsudev` → `notTsuMind` (getter cũ `@Deprecated`).
- Chữ hiển thị không thuộc hợp đồng: TsuDEV → TsuMIND (màn đăng nhập thống nhất). Chữ nguyên văn của bộ quy ước
  (TsuDEV Pro 3.7.3/7.5/7.6, nhãn huy hiệu 4.2, câu QR/mã khớp CROSS_DEVICE_LOGIN mục 7, thân nhắc đăng nhập 14.4.3)
  **giữ nguyên** tới khi bộ quy ước trung tâm đổi.
- Đồng bộ bộ quy ước v7.1.0 → v10.7.0 (`tsumind-org/tsumind-standards`).

### Thêm

- `TsuMindEndpoints`: một chỗ cấu hình tên miền (OIDC issuer, API quyền lợi, QR đăng nhập chéo thiết bị, trang chính
  sách). Mặc định `tsudev.com` tới khi `tsumind.com` phục vụ; thử trước bằng `--dart-define=TSUMIND_DOMAIN=tsumind.com`.
- CI: cổng tên `NAMING_LEGACY=full NAMING_STRICT=1 check-naming.sh`, kiểm cú pháp `allowlist-legacy.txt`, phân tích gói
  tương thích.

Không đổi: khoá lưu cục bộ (`tsu.*`), hành vi, khoá ký.

## [0.9.0] - 26/11/2026

Dữ liệu chỉ ở thiết bị - bỏ đồng bộ đám mây và Pro Q3 (tsudev-standards **v7.0.0**, `PRODUCT_POLICY` v2.0.0; phiếu
`20261125-SYN1`). **Thay đổi phá vỡ** cho app nâng từ 0.8.x.

### Bỏ

- `ProBenefit.cloudSync` (Q3) và chữ quyền lợi tương ứng.
- `ProNotice*`, `maybeShowProNotice`, `ProNoticeController` (PRODUCT_POLICY 7.3 bỏ). App gọi `removeLegacyLocalKeys(store)`
  một lần để xoá khoá `tsu.pro_notice.last_shown`.
- `ProRenewalDecision.cloudDeleteAt`, `ProRenewalPolicy.cloudRetention`, tham số `hasCloudSync`, `cloudSentence`.

### Đổi

- Điều khoản 7.5 (`ProPurchaseStrings.termsTemplate`) và nhắc/báo hết kỳ 7.6 (`ProRenewalStrings`) theo nguyên văn
  PRODUCT_POLICY v2.0.0: hết Pro chỉ tắt huy hiệu + giao diện Pro, mọi tính năng và dữ liệu trên thiết bị giữ nguyên;
  báo hết kỳ không còn ngày xoá. `ProRenewalStrings.body({days, date})` - `date` tuỳ chọn.
- README: JWS cho máy chủ sản phẩm (TsuDEV Sync đã ngừng).
- Đồng bộ bộ quy ước v6.6.0 → v7.1.0. Golden ảnh hộp thoại gia hạn sinh lại bằng Flutter 3.47.8 (bản CI ghim).

## [0.8.0] - 26/11/2026

### Thêm

- Nhắc đăng nhập (tsudev-standards **v7.1.0** `AUTH_AND_ACCOUNT.md` mục 14.4, phiếu `20261126-LG3`):
  `SignInReminderPolicy` (điều kiện R1-R6 qua `SignInReminderConditions`, nhịp 1 lần/phiên → 24 giờ → 3 ngày → 7 ngày,
  "Không nhắc trong 30 ngày", đăng xuất ⇒ 24 giờ, chỉ lưu cục bộ, đồng hồ tiêm được), `TsuSignInReminder` (modal nguyên
  văn vi/en, lối vào của app + Quét mã QR, dòng nhận diện `tsudev.com`, đóng bằng X/Esc/Back/chạm ngoài = Để sau, tiêu
  điểm đầu ở lối vào chính, không có ô nhập), `TsuSignInReminder.maybeShow`. 24 test.

## [0.7.1] - 25/11/2026

### Đổi

- `ProPurchaseStrings.positioning` (vi/en) theo câu định vị mới chủ dự án duyệt 25/11/2026 (tsudev-standards **v6.6.0**,
  `PRODUCT_POLICY` 3.7.3): "Ứng dụng TsuDEV miễn phí; dự án gắn nhãn OPEN công khai mã nguồn trên GitHub. …" / "TsuDEV
  apps are free; projects labelled OPEN publish their source code on GitHub. …" (có dự án PRIVATE - mục 3.7.7).
- Đồng bộ bộ quy ước v6.4.0 → v6.6.0.

## [0.7.0] - 25/11/2026

### Thêm

- Chủ đề Pro (Q2, PRODUCT_POLICY 3.7.1; tsudev-standards **v6.4.0** `DESIGN_SYSTEM.md` mục 1.3; phiếu `20261125-PRO3`):
  `TsuProTheme` (5 chủ đề, `all`, `byId`, tên vi/en), `TsuProPalette` (18 vai trò × Sáng/Tối), `tsuResolveProTheme`
  (cần Pro; tương phản cao thắng; id lạ ⇒ mặc định), `tsuApplyProTheme` (gộp vào `ColorScheme`, giữ `onSurface`/`error`,
  khai đủ `*Container`), `TsuProThemePicker` (Cài đặt → Giao diện, vi/en, ngữ nghĩa nhóm chọn một; chưa Pro vẫn thấy mẫu
  màu, không làm mờ/khoá, chỉ "Mặc định" chọn được + "Tìm hiểu TsuDEV Pro"), `TsuProAvatarFrame` (vòng chuyển sắc, không
  dấu tích).
- `scripts/gen_pro_themes.dart`: sinh `lib/src/pro_theme/tsu_pro_themes.g.dart` từ `.standards/tokens/pro-themes.json`;
  test bắt lệch với bộ quy ước và đo lại WCAG phía Flutter.

### Đổi

- Đồng bộ bộ quy ước v4.2.0 → **v6.4.0** (`.standards/`).
- App đã có Q2 chạy thật mới được truyền `ProBenefit.proTheme` vào `ProPurchaseSheet`.

## [0.6.0] - 25/11/2026

### Thêm

- `ProPurchaseSheet` + `showProPurchaseSheet` + `ProPurchaseStrings` (vi/en) + `ProBenefit` (Q1 huy hiệu, Q2 giao diện
  Pro, Q3 đồng bộ) - màn mua TsuDEV Pro theo PRODUCT_POLICY 3.7.3 (bộ quy ước v6.1.0, phiếu `20261125-PRO3`): câu định
  vị nguyên văn → chỉ quyền lợi app truyền vào (đang chạy thật) → điều khoản 7.5 có giá + liên kết Chính sách thanh
  toán, hoàn tiền và khiếu nại / Điều khoản → ô xác nhận KHÔNG chọn sẵn; nút mua vô hiệu tới khi đánh dấu; nút "Đóng"
  trung tính. Gói không tự thanh toán - app chọn IAP cửa hàng hoặc `proWebUrl`. Test đối chiếu nguyên văn với
  `PRODUCT_POLICY.md` khi có bản sao bộ quy ước cạnh repo.

### Chưa làm

- Chủ đề Pro (Q2): bộ quy ước chưa có token chủ đề Pro - cần thêm ở `tsudev-standards/tokens` trước (3.7.1: "repo không
  tự chế"). App chưa có Q2 thì KHÔNG truyền `ProBenefit.proTheme`.

## [0.5.0] - 24/11/2026

### Thêm

- `TsuXdApprover` + `TsuXdApproveScreen` + `TsuXdStrings` (vi/en) - vai XÁC NHẬN đăng nhập QR trong app (CROSS_DEVICE_LOGIN
  v1.1.0 mục 1, 6.3, 7; phiếu `20261124-QR1` QR2b): app đã đăng nhập quét QR Đ2 ở màn đăng nhập máy tính ⇒ màn Cho phép
  (thiết bị, quốc gia, thời điểm, câu cảnh báo nguyên văn, Từ chối có focus mặc định, hai nút cùng cỡ) ⇒ **mở khoá cục
  bộ bắt buộc** (`unlock`, T8) ⇒ mã khớp + đồng hồ 60 giây. Gọi `POST https://tsudev.com/api/xd/scan|approve|deny` bằng
  access token OIDC scope `tsudev.xd` (client OIDC của app phải được cấp scope này ở IdP). QR Đ1 không bao giờ được gửi lên
  - app mở trình duyệt như QR3.
- Gói KHÔNG kéo `local_auth`: app truyền `unlock` (sinh trắc/PIN/khoá ứng dụng sẵn có) để không bắt mọi app đổi
  `FlutterFragmentActivity`.

## [0.4.0] - 24/11/2026

### Thêm

- `TsuSignInScreen` + `TsuSignInOption` + `TsuSignInStrings` (vi/en): màn đăng nhập/đăng ký/Ủng hộ thống nhất theo
  AUTH_AND_ACCOUNT 13.2 (mẫu Quly Thu Chi + Lark) - lối vào lấy từ app (không gõ cứng nhà cung cấp), nhãn "Lần trước
  bạn dùng cách này", ô đồng ý Điều khoản KHÔNG tích sẵn + bảng "Đồng ý và tiếp tục" (13.4), dải "Thêm tuỳ chọn đăng
  nhập", "Quét để đăng nhập", chế độ khách không bắt tích ô.
- `TsuXdLink.parse` (CROSS_DEVICE_LOGIN v1.1.0 T9): chỉ nhận `https://tsudev.com/x/<id>?f=k|d#<bí mật>`; app mở chính
  URL đó trong trình duyệt hệ thống để đăng nhập bằng QR (Đ1), rồi đăng nhập OIDC như thường - SSO trả mã ngay.

## [0.3.0] - 24/11/2026

### Thêm

- `TsuNavColors`, `tsuNavigationBarTheme`, `tsuNavigationRailTheme`, `tsuCompleteContainers`, `tsuContrast`
  (phiếu `20261124-UI1`, DESIGN_SYSTEM 4.1.0): theme thanh điều hướng ghi đè biểu tượng + nhãn theo `WidgetState`,
  khai đủ cặp `*Container`; `TsuNavColors` ném lỗi khi biểu tượng/nền dưới 3:1. Sửa gốc lỗi biểu tượng trắng trên viên
  chỉ báo nhạt (Sound Db, Quly Thu Chi). Test đo tương phản tại `IconTheme` của biểu tượng thật, đã kiểm đột biến.

### Thêm

- Test fuzz đột biến cho `EntitlementVerifier` (seed cố định, `--dart-define=FUZZ_SEED`): chuỗi JWS bị sửa, claim và
  header ngẫu nhiên có chữ ký hợp lệ chỉ được nhận đúng bản gốc hoặc ném `EntitlementException`.
- `CONTRIBUTING.md` (tiếng Anh), tóm tắt tiếng Anh trong README và SECURITY, hồ sơ OpenSSF Best Practices
  `docs/best-practices.json`.

## [0.2.0] - 20/11/2026

Bộ quy ước **v4.0.0** (PRODUCT_POLICY v1.2.0: Pro 1 năm không tự gia hạn, mục 7.6, kênh trạng thái).

### Thêm

- `ProRenewalDialog`, `ProRenewalController`, `ProRenewalPolicy`, `ProRenewalStrings`, `maybeShowProRenewal`,
  `formatProRenewalDate`: nhắc gia hạn khi còn ≤ 7 ngày (mỗi lần mở app: khởi động mới hoặc quay lại sau ≥ 30 phút ở
  nền, tối đa một lần mỗi lần mở, không chen khi đang nhập liệu) và báo hết kỳ một lần mỗi `pro_until`
  (`tsu.pro_expired.notified_until`), `{ngày_xoá}` = `pro_until` + 90 ngày, bỏ câu đám mây khi `hasCloudSync: false`
  (PRODUCT_POLICY 7.6) - chữ nguyên văn vi/en có test so với `.standards`, đủ 6 test bắt buộc, golden Sáng/Tối.
- `EntitlementsRepository.jwsForServer()`: JWS gửi thẳng lên máy chủ đồng bộ, lấy mới khi `iat` > 23 giờ;
  `sendWithServerJws()` lấy JWS mới và thử lại đúng một lần khi máy chủ trả `401 reason: "stale"`;
  `serverAuthHeaders()` chọn `Bearer` hoặc `DPoP` theo `cnf.jkt`; các lời gọi lấy JWS đồng thời dùng chung một yêu cầu.
- `DpopSigner`, `DpopKey`, `SoftwareDpopKey`, `jwkThumbprint`: bằng chứng DPoP (RFC 9449: `htm`, `htu`, `iat`, `jti`
  128 bit, `ath`, `nonce`) bằng khoá P-256 riêng mỗi cài đặt, thumbprint RFC 7638 - test theo vector tính độc lập.
- `TsudevEntitlementsApi(dpop: ...)`: gửi header `DPoP` khi gọi `/api/me/entitlements`, thử lại một lần khi máy chủ
  đòi `DPoP-Nonce`.
- `Entitlement.confirmationJkt` (`cnf.jkt`); verifier từ chối `cnf`/`cnf.jkt` sai dạng.

### Đổi

- Đồng bộ bộ quy ước v3.9.1 → v4.0.0 (chữ PRODUCT_POLICY 7.3 không đổi).

## [0.1.0] - 20/11/2026

### Thêm

- `TsuBadge`, `TsuNameWithBadge`: huy hiệu Pro / Ủng hộ theo PRODUCT_POLICY 4.2 và `assets/badges/` (bộ quy ước
  v3.9.1) - màu Sáng/Tối, 0,75 × dòng (16-20 px), shimmer 7 giây, tim đập khi rê/chạm, tắt khi Giảm chuyển động,
  nhãn đọc màn hình vi/en.
- `ProNoticeDialog`, `ProNoticeController`, `ProNoticePolicy`, `maybeShowProNotice`: thông báo "nhiều thiết bị chưa
  có Pro" (PRODUCT_POLICY 7.3) - chữ nguyên văn vi/en, chu kỳ 30 ngày ở `tsu.pro_notice.last_shown`, đủ 5 test bắt buộc.
- `EntitlementVerifier`, `EntitlementsRepository`, `DiscoveryJwks`, `StaticJwks`, `TsudevEntitlementsApi`: kiểm JWS
  quyền lợi ES256 + JWKS, đệm ≤ 7 ngày, hết hạn ⇒ miễn phí (PRODUCT_POLICY 7.4).
- `InstallationId`: mã cài đặt 128 bit, header `X-Tsu-Installation` (AUTH_AND_ACCOUNT 14.3).
