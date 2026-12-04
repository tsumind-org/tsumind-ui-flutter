# tsumind-ui-flutter - gói `tsumind_ui`

[![OpenSSF Best Practices](https://www.bestpractices.dev/projects/16948/badge)](https://www.bestpractices.dev/projects/16948)
[![OpenSSF Scorecard](https://api.securityscorecards.dev/projects/github.com/tsumind-org/tsumind-ui-flutter/badge)](https://scorecard.dev/viewer/?uri=github.com/tsumind-org/tsumind-ui-flutter)

Thành phần dùng chung của hệ TsuMIND cho Flutter, viết một lần để mọi app Flutter (qulythuchi, tsuscan, sound-db,
app-la-ban, lotus-share) dùng đúng một bản:

| Thành phần | Theo | Việc |
| --- | --- | --- |
| `TsuBadge`, `TsuNameWithBadge` | PRODUCT_POLICY 4.2, `assets/badges/` | Huy hiệu Pro / Ủng hộ cạnh tên: 0,75 × dòng (16-20 px), shimmer 7 giây, tim đập khi rê/chạm, tắt khi Giảm chuyển động, nhãn đọc màn hình vi/en |
| `ProRenewal*`, `maybeShowProRenewal` | PRODUCT_POLICY 7.6 | Nhắc gia hạn 7 ngày cuối (mỗi lần mở app) + báo hết kỳ một lần mỗi `pro_until`: chữ nguyên văn vi/en |
| `ProPurchaseSheet`, `showProPurchaseSheet`, `ProBenefit` | PRODUCT_POLICY 3.7.3, 7.5 | Màn mua Pro: câu định vị nguyên văn → quyền lợi đang chạy thật (Q1-Q2) → điều khoản 7.5 + liên kết Chính sách thanh toán / Điều khoản → ô xác nhận KHÔNG chọn sẵn; nút mua vô hiệu tới khi đánh dấu; vi/en |
| `TsuProTheme`, `tsuResolveProTheme`, `tsuApplyProTheme`, `TsuProThemePicker`, `TsuProAvatarFrame` | PRODUCT_POLICY 3.7.1 (Q2), DESIGN_SYSTEM 1.3 | Chủ đề Pro: 5 chủ đề sinh từ `.standards/tokens/pro-themes.json` (Hổ phách, Chàm đêm, Rừng thông, Hoa đào, Than chì), gộp vào `ColorScheme` giữ màu chữ/lỗi; tương phản cao và hết Pro ⇒ về mặc định; bộ chọn Cài đặt → Giao diện (chưa Pro vẫn thấy mẫu, chỉ Mặc định chọn được + "Tìm hiểu TsuMIND Pro"); khung ảnh đại diện chuyển sắc |
| `TsuLicenseVerifier`, `TsuLicense` | PRODUCT_POLICY 7.4, ADR-0002 | Kiểm giấy phép ngoại tuyến `.tsulic` (Ed25519, không mạng): khoá công khai do app ghim, `product`, `revoked_lic`; quyền Pro theo `isProActive(now)` |
| `TsuLicenseStore`, `TsuProStatus`, `TsuProTerm` | PRODUCT_POLICY 3.6, 4.1, 7.4, 7.6; ADR-0008 | Quyền lợi trên thiết bị, không mạng: lưu `.tsulic` đã nhập, kiểm lại mỗi lần đọc, gộp với trạng thái cửa hàng; cấp `isPro` cho chủ đề Pro, `badge()` cho `TsuBadge`, `proUntil` cho `maybeShowProRenewal` |
| `TsuMindEndpoints` | TSUMIND_MIGRATION P4-T01 | Liên kết trang chính sách (thanh toán, điều khoản) mở bằng trình duyệt; mặc định `tsumind.com`, đổi bằng `--dart-define=TSUMIND_DOMAIN` |

Gói **không gọi mạng** (ADR-0008, `network-egress.json`): không tài khoản, không máy chủ quyền lợi, không mã cài đặt.

Giấy phép: **AGPL-3.0-only** (như bộ hệ TsuMIND). Bộ quy ước: `.standards-version`.

## Cài

Không đăng pub.dev. Ghim tag trong `pubspec.yaml` của app:

```yaml
dependencies:
  tsumind_ui:
    git:
      url: https://github.com/tsumind-org/tsumind-ui-flutter.git
      ref: v0.14.0
```

**Nâng lên v1.0.0 (PHÁ VỠ):** bỏ gói tương thích `compat/tsudev_ui` (TM11) và mọi phần tài khoản/máy chủ (ADR-0008). App phải chuyển
quyền lợi sang `TsuLicenseStore` + `TsuProStatus` (có từ v0.14.0) và gỡ đăng nhập trước khi nâng - danh sách API đã bỏ ở `CHANGELOG.md`.

## Dùng

```dart
import 'package:tsumind_ui/tsumind_ui.dart';

// 1. Nối kho cài đặt của app (ví dụ shared_preferences) vào TsuKeyValueStore.
final TsuKeyValueStore store = MyPrefsStore();

// 2. Mỗi lần khởi động (gọi lại vô hại): xoá khoá của tính năng đã bỏ.
await removeLegacyLocalKeys(store);

// 3. Quyền lợi trên thiết bị từ `.tsulic` (PRODUCT_POLICY 7.4, ADR-0008). Không gọi mạng.
final licenses = TsuLicenseStore(
  verifier: TsuLicenseVerifier(
    product: 'qulythuchi',
    publicKeys: {'tsu-lic-2026': kLicensePublicKey},   // khoá công khai THẬT ghim lúc dựng, không dùng khoá mẫu
  ),
  store: store,
);
final revoked = manifest.revokedLic;                    // `revoked_lic` của bản kê phiên bản ĐÃ kiểm chữ ký, lưu gần nhất

// Nhập từ tệp / chuỗi dán / QR: lỗi ⇒ TsuLicenseException, không lưu gì.
await licenses.add(text, revokedIds: revoked);

// Mỗi lần mở app. Cửa hàng (Play Billing) không cho ngày hết hạn phía app ⇒ activeNow (có Pro, không nhắc gia hạn).
var status = await licenses.status(revokedIds: revoked);
if (playHasActivePro) status = status.merge(const TsuProStatus.activeNow());
final now = DateTime.now();

// 4. Huy hiệu cạnh tên (tên tự cắt "…", huy hiệu giữ nguyên) và chủ đề Pro.
TsuNameWithBadge(name: deviceName, badge: status.badge(now, display: savedBadgeChoice), style: titleStyle);
final pro = tsuResolveProTheme(selectedId: savedThemeId, hasPro: status.isPro(now), highContrast: hc);

// 5. Nhắc gia hạn / báo hết kỳ (7.6): MỘT controller cho cả tiến trình, nối vòng đời app.
final renewal = ProRenewalController(store: store);
final lifecycle = AppLifecycleListener(onStateChange: renewal.handleAppLifecycleState);
await maybeShowProRenewal(context, controller: renewal, state: status, onRenew: openRenew);

// 6. Màn mua Pro (3.7.3) - chỉ mở từ Cài đặt, Giới thiệu, hoặc nút của hộp thoại 7.6.
if (await showProPurchaseSheet(
  context,
  benefits: {ProBenefit.badge, ProBenefit.proTheme},   // CHỈ quyền lợi đang chạy thật trong app
  price: isPlayBuild ? playPrice : '490.000 ₫',          // web: giá đã gồm thuế; Play: giá cửa hàng trả về
  onOpenPaymentPolicy: () => launchUrl(Uri.parse(TsuMindEndpoints.paymentPolicy)),
  onOpenTerms: () => launchUrl(Uri.parse(TsuMindEndpoints.terms)),
)) {
  openBuy();
}
```

- Lựa chọn hiện/ẩn huy hiệu (`savedBadgeChoice`, PRODUCT_POLICY 4.1) do app lưu cục bộ.
- Bản Google Play: `onRenew`/mua `MUST` mở Play Billing, `MUST NOT` mở trang thanh toán web (PRODUCT_POLICY 4.3).
- `removeLegacyLocalKeys(store)` xoá: `tsu.pro_notice.last_shown` (7.3), `tsu.signin_reminder.*` (AUTH_AND_ACCOUNT 14.4.2 điểm 6),
  `tsu.entitlements.jws`, `tsu.entitlements.jwks`, `tsu.installation_id` (ADR-0008, từ v1.0.0). Khoá `tsu.dpop.key` ở kho bí mật của
  hệ điều hành (chỉ có khi app từng dùng `SoftwareDpopKey`) do app tự xoá.
- Khoá lưu cục bộ: `tsu.licenses` (danh sách chuỗi `.tsulic`), `tsu.pro_expired.notified_until` (7.6), `tsu.pro_renewal.seen_pro_until`
  (nội bộ: thiết bị từng thấy Pro còn hạn).

### Thanh điều hướng không bị biểu tượng trắng (từ v0.3.0)

```dart
final nav = TsuNavColors(
  background: p.bgSurface,
  indicator: p.primary.withValues(alpha: 0.14),
  selected: p.primary,
  unselected: p.iconNav,
  selectedLabel: p.textPrimary,
  unselectedLabel: p.textSecondary,
); // ném ArgumentError nếu biểu tượng/nền < 3:1
ThemeData(
  colorScheme: tsuCompleteContainers(scheme, accent: p.primary, surface: p.bgSurface, onSurface: p.textPrimary),
  navigationBarTheme: tsuNavigationBarTheme(nav),
  navigationRailTheme: tsuNavigationRailTheme(nav),
);
```

## Phát triển

```bash
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze --fatal-infos
dart run scripts/gen_pro_themes.dart   # sinh lại chủ đề Pro sau khi sync bộ quy ước (test bắt lệch)
flutter test                    # gồm golden Sáng/Tối, khổ hẹp/rộng và fuzz bộ kiểm `.tsulic`
```

Golden chỉ khớp trên Linux với đúng Flutter ghim trong CI (`3.47.8`); phông Roboto lấy từ Flutter SDK lúc test.
Quyết định thiết kế: [`docs/adr/0001-thu-vien-dung-chung-quyen-loi-huy-hieu.md`](docs/adr/0001-thu-vien-dung-chung-quyen-loi-huy-hieu.md).
Báo lỗ hổng: [`SECURITY.md`](SECURITY.md). Đóng góp: [`CONTRIBUTING.md`](CONTRIBUTING.md). Hồ sơ OpenSSF Best
Practices: [`docs/best-practices.json`](docs/best-practices.json).

## English summary

`tsumind_ui` (formerly `tsudev_ui`) is the shared Flutter package of the TsuMIND apps (AGPL-3.0-only). It provides:

- **Badges** (`TsuBadge`, `TsuNameWithBadge`): Pro / Supporter badges next to a user name, light/dark, reduced-motion
  aware, with screen reader labels in Vietnamese and English.
- **Pro renewal** (`ProRenewal*`): the Pro renewal / expiry reminders, with the exact policy texts in Vietnamese and
  English.
- **Pro purchase sheet** (`ProPurchaseSheet`, `showProPurchaseSheet`): TsuMIND apps are free and projects labelled OPEN
  publish their source code; Pro is an optional plan to support the author. The sheet shows the positioning sentence, the benefits that actually work in
  the app, the 1-year non-renewing terms and an unticked confirmation box that enables the buy button.
- **Pro themes** (`TsuProTheme`, `TsuProThemePicker`, `TsuProAvatarFrame`): the five Pro colour themes generated from
  the standards' `pro-themes.json` (WCAG-checked), a Settings → Appearance picker and a gradient avatar frame. High
  contrast always wins; without Pro the app keeps its default colours.
- **On-device entitlements** (`TsuLicenseVerifier`, `TsuLicenseStore`, `TsuProStatus`): offline Ed25519 `.tsulic`
  licences checked against public keys pinned by the app, merged with the store state. No network, no account, no
  installation id (ADR-0008). The former JWS/JWKS, DPoP, installation id, cross-device sign-in and account tile were
  removed in 1.0.0.

Install by pinning a git tag in the app's `pubspec.yaml` (see *Cài* above). Build and test with `flutter pub get`,
`flutter analyze --fatal-infos` and `flutter test`; details in [CONTRIBUTING.md](CONTRIBUTING.md). Report
vulnerabilities privately as described in [SECURITY.md](SECURITY.md). Changes are listed in
[CHANGELOG.md](CHANGELOG.md).
