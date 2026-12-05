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
| `TsuAccountTile`, `TsuAccountStrings` | AUTH_AND_ACCOUNT 2.1, 14.4 (bộ quy ước v10.7.0) | Mục Tài khoản THỤ ĐỘNG trong Cài đặt: "Chưa đăng nhập" / "Phiên đã hết hạn - Đăng nhập lại" + đúng hai loại nút **Đăng nhập trên trình duyệt** và **Mở trang tài khoản** + "Vì sao nên đăng nhập?" + tên miền nhận diện; đã đăng nhập: tên, email, trạng thái `restricted`/`suspended` do máy chủ trả (nhãn + icon + lý do + Khiếu nại), Đăng xuất, Xoá tài khoản. Không tự hiện, không nút tô màu/chấm đỏ, không ô nhập, không gói mạng; vi/en |
| `TsuSignInReminder`, `SignInReminderPolicy` - **ngừng dùng** (v0.11.0) | AUTH_AND_ACCOUNT 14.4 v4.0.0 (LG4) | Modal nhắc đăng nhập tự hiện của LG3 - bị cấm từ bộ quy ước v8.0.0. App gỡ lời gọi, dùng `TsuAccountTile`, gọi `removeLegacyLocalKeys`. Gỡ ở bản MAJOR kế tiếp |
| `TsuProTheme`, `tsuResolveProTheme`, `tsuApplyProTheme`, `TsuProThemePicker`, `TsuProAvatarFrame` | PRODUCT_POLICY 3.7.1 (Q2), DESIGN_SYSTEM 1.3 | Chủ đề Pro: 5 chủ đề sinh từ `.standards/tokens/pro-themes.json` (Hổ phách, Chàm đêm, Rừng thông, Hoa đào, Than chì), gộp vào `ColorScheme` giữ màu chữ/lỗi; tương phản cao và hết Pro ⇒ về mặc định; bộ chọn Cài đặt → Giao diện (chưa Pro vẫn thấy mẫu, chỉ Mặc định chọn được + "Tìm hiểu TsuMIND Pro"); khung ảnh đại diện chuyển sắc |
| `EntitlementVerifier`, `EntitlementsRepository`, `DiscoveryJwks`, `TsuMindEntitlementsApi` | PRODUCT_POLICY 7.4 | Kiểm JWS quyền lợi ES256 bằng JWKS (`iss`, `aud`, `exp`, `typ`, `cnf.jkt`), đệm ≤ 7 ngày, hết hạn ⇒ miễn phí; `jwsForServer()` cho máy chủ sản phẩm (`iat` ≤ 24 giờ, thử lại khi `401 stale`) |
| `TsuLicenseVerifier`, `TsuLicense` | PRODUCT_POLICY 7.4, ADR-0002 | Kiểm giấy phép ngoại tuyến `.tsulic` (Ed25519, không mạng): khoá công khai do app ghim, `product`, `revoked_lic`; quyền Pro theo `isProActive(now)` |
| `TsuLicenseStore`, `TsuProStatus` | PRODUCT_POLICY 3.6, 4.1, 7.4, 7.6; ADR-0008 | Quyền lợi trên thiết bị, không mạng: lưu `.tsulic` đã nhập, kiểm lại mỗi lần đọc, gộp với trạng thái cửa hàng; cấp `isPro` cho chủ đề Pro, `badge()` cho `TsuBadge`, `proUntil` cho `maybeShowProRenewal` |
| `DpopSigner`, `DpopKey`, `SoftwareDpopKey` | PRODUCT_POLICY 7.4, RFC 9449/7638 | Bằng chứng DPoP bằng khoá P-256 riêng mỗi cài đặt; thumbprint `cnf.jkt` |
| `TsuMindEndpoints` | TSUMIND_MIGRATION P4-T01 | Một chỗ cấu hình tên miền (OIDC issuer, API quyền lợi, QR đăng nhập, trang chính sách); mặc định `tsumind.com` (issuer theo host, TM5); tên miền cũ vẫn phục vụ issuer cũ tới TM11, quay về bằng `--dart-define=TSUMIND_DOMAIN` (TMNC-EXCEPTION) |
| `InstallationId` | AUTH_AND_ACCOUNT 14.3 | Mã cài đặt ngẫu nhiên 128 bit, base64url 22 ký tự, header `X-Tsu-Installation` |

Giấy phép: **AGPL-3.0-only** (như bộ hệ TsuMIND). Bộ quy ước: `.standards-version`.

## Cài

Không đăng pub.dev. Ghim tag trong `pubspec.yaml` của app:

```yaml
dependencies:
  tsumind_ui:
    git:
      url: https://github.com/tsumind-org/tsumind-ui-flutter.git
      ref: v0.17.0
```

**Đổi tên từ `tsudev_ui` (v0.10.0, TM7):** gói nay là `tsumind_ui`; đổi khoá phụ thuộc + `import 'package:tsumind_ui/tsumind_ui.dart';`,
`TsudevEntitlementsApi` → `TsuMindEntitlementsApi`. App chưa kịp đổi import ghim gói tương thích (chỉ re-export, bỏ ở TM11):

```yaml
  tsudev_ui:   # TMNC-EXCEPTION: gói tương thích tạm thời
    git:
      url: https://github.com/tsumind-org/tsumind-ui-flutter.git
      ref: v0.17.0
      path: compat/tsudev_ui
```

## Dùng

```dart
import 'package:http/http.dart' as http;
import 'package:tsumind_ui/tsumind_ui.dart';

// 1. Nối kho cài đặt của app (ví dụ shared_preferences) vào TsuKeyValueStore.
final TsuKeyValueStore store = MyPrefsStore();

// 2. Quyền lợi: lấy JWS khi mở app / đăng nhập; lỗi mạng ⇒ tự rơi về đệm còn hạn, hết hạn ⇒ miễn phí.
final client = http.Client();
final repo = EntitlementsRepository(
  verifier: EntitlementVerifier(
    clientId: 'qulythuchi-app',
    jwks: DiscoveryJwks(client: client, store: store),
  ),
  store: store,
  fetchJws: TsuMindEntitlementsApi(
    client: client,
    accessToken: () => auth.accessToken(),          // scope tsumind.entitlements (tsudev.* cũ vẫn nhận tới TM11 - TMNC-EXCEPTION)
    installationId: () => InstallationId.getOrCreate(store),
  ).fetch,
);
final state = await repo.refresh();                  // chỉ gọi khi ĐÃ đăng nhập
final isPro = state.isPro(DateTime.now());           // chỉ để ẩn/hiện nút; máy chủ tự kiểm (N4)

// 3. Huy hiệu cạnh tên: tên tự cắt "…", huy hiệu giữ nguyên.
TsuNameWithBadge(name: user.displayName, badge: state.badge, style: theme.textTheme.titleMedium);

// 4. Nhắc gia hạn / báo hết kỳ (7.6): MỘT controller cho cả tiến trình, nối vòng đời app.
final renewal = ProRenewalController(store: store);
final lifecycle = AppLifecycleListener(onStateChange: renewal.handleAppLifecycleState);
// Mỗi lần mở app / quay lại (sau khi refresh quyền lợi):
await maybeShowProRenewal(
  context,
  controller: renewal,
  state: state,
  onRenew: () => isPlayBuild ? startPlayBilling('tsudev_pro', 'nam') : launchUrl(proWebUrl('qulythuchi-app')),
);

// 6. Màn mua Pro (3.7.3) - chỉ mở từ Tài khoản/Cài đặt, Giới thiệu, hoặc nút của hộp thoại 7.3/7.6.
if (await showProPurchaseSheet(
  context,
  benefits: {ProBenefit.badge, ProBenefit.proTheme},   // CHỈ quyền lợi đang chạy thật trong app
  price: isPlayBuild ? playPrice : '490.000 ₫',          // web: giá đã gồm thuế; Play: giá cửa hàng trả về
  onOpenPaymentPolicy: () => launchUrl(Uri.parse(TsuMindEndpoints.paymentPolicy)),
  onOpenTerms: () => launchUrl(Uri.parse(TsuMindEndpoints.terms)),
)) {
  isPlayBuild ? startPlayBilling('tsudev_pro', 'nam') : launchUrl(proWebUrl('qulythuchi-app'));
}
```

### Quyền lợi trên thiết bị, không tài khoản (từ v0.14.0, ADR-0008)

Thay cho JWS ở trên (lịch sử, PRODUCT_POLICY 7.4.1). Không gọi mạng.

```dart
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
TsuNameWithBadge(name: deviceName, badge: status.badge(now, display: savedBadgeChoice), style: titleStyle);
final pro = tsuResolveProTheme(selectedId: savedThemeId, hasPro: status.isPro(now), highContrast: hc);
await maybeShowProRenewal(context, controller: renewal, state: status, onRenew: openRenew);
```

- Lựa chọn hiện/ẩn huy hiệu (`savedBadgeChoice`, PRODUCT_POLICY 4.1) do app lưu cục bộ.
- Khoá lưu cục bộ: `tsu.licenses` (danh sách chuỗi `.tsulic`).
- Đường mạng (`network-egress.json`): phần `.tsulic` không dùng mạng. Gói chỉ còn ba đường cũ, chỉ chạy khi app tự gọi: lấy JWS quyền lợi,
  tải JWKS, xác nhận đăng nhập máy khác. Cả ba ngoài E1-E5 (ADR-0008), sẽ gỡ ở bản MAJOR. App mới không gọi chúng.

### Màn "Đồng bộ thiết bị" (từ v0.15.0, LOCAL_SYNC.md mục 8, ADR-0003)

Màn chung cho mọi app có đồng bộ trong mạng nội bộ: máy này, danh sách thiết bị đã ghép đôi (nút **Đồng bộ** + tiến độ trên dòng),
nút **Thêm thiết bị** (Hiện mã QR / Quét mã QR / So mã số), hộp thoại so 6 chữ số. Màn mở cổng đồng bộ khi hiện và đóng khi rời màn,
khi app chạy nền hoặc sau 10 phút không thao tác (L4).

`tsumind_ui` chỉ có giao diện `TsuLinkController` (thuần Dart). App dùng plugin Dart `tsulink` thêm gói con cùng tag:

```yaml
  tsumind_ui_link:
    git:
      url: https://github.com/tsumind-org/tsumind-ui-flutter.git
      ref: v0.17.0
      path: packages/tsumind_ui_link   # kéo tsulink v0.12.0
```

Ghim theo SHA thay tên thẻ thì dùng SHA **commit** của thẻ (`git rev-parse v0.17.0^{}`), KHÔNG dùng SHA đối tượng thẻ
(`git rev-parse v0.17.0`): `tsumind_ui` và `tsumind_ui_link` (phụ thuộc `path: ../..`) phải cùng một `ref`, lệch dạng SHA ⇒ pub báo xung đột.

```dart
await RustLib.init();
// Kho mã hoá (tsulink v0.12.0, ADR-0007): khoá 32 byte từ `generateStorageKey()`, cất trong kho khoá hệ điều hành.
final node = await LinkNode.openEncrypted(
    dataDir: dir, app: 'qulythuchi', alias: tenMay, schemaVersion: 3, identity: id, storageKey: khoaKho);
Navigator.push(context, MaterialPageRoute(builder: (_) => TsuLinkSyncScreen(
  controller: LinkNodeController(node: node, alias: tenMay),
  scanQr: (ctx) => moManQuetQr(ctx), // camera của app; bỏ trống ⇒ ẩn "Quét mã QR"
)));
```

App có lõi Rust riêng (liên kết crate `tsulink` thẳng) tự cài `TsuLinkController` và dùng cùng màn. Lỗi mang `TsuLinkException.code`
khớp `LinkErrorCode` của `tsulink`.

Quyền GHI theo thiết bị (từ v0.17.0, tsulink v0.12.0, ADR-0003 mục 5): `LinkNodeController` cài `TsuLinkAccessControl` ⇒ menu ⋮ của
mỗi thiết bị có "Quyền của thiết bị" (Đọc và ghi / Chỉ đọc / Giới hạn). Muốn có "Giới hạn" thì khai mục chọn được bằng tên dễ hiểu:

```dart
TsuLinkSyncScreen(
  controller: LinkNodeController(node: node, alias: tenMay),
  accessItems: const [
    TsuLinkAccessItem.table('giao_dich', 'Sổ thu chi'),
    TsuLinkAccessItem.doc('ghi_chu', 'Ghi chú'),
  ],
);
```

App tự cài controller thì cài thêm `TsuLinkAccessControl` để có mục này; không cài ⇒ màn ẩn mục, không lỗi.

### DPoP và JWS cho máy chủ sản phẩm

```dart
// Khoá P-256 của cài đặt này. Tốt nhất: cài DpopKey bằng kho khoá phần cứng (Keystore/Secure Enclave);
// dự phòng: SoftwareDpopKey lưu trong kho BÍ MẬT của hệ điều hành (không phải shared_preferences).
final dpop = DpopSigner(await SoftwareDpopKey.getOrCreate(secureStore));
final api = TsuMindEntitlementsApi(client: client, accessToken: ..., installationId: ..., dpop: dpop);
final repo = EntitlementsRepository(verifier: ..., store: store, fetchJws: api.fetch, dpop: dpop);

// Gọi máy chủ sản phẩm nhận JWS làm thẻ (TsuMIND Sync đã ngừng từ v7.0.0): JWS > 23 giờ tự lấy mới; 401 stale ⇒ lấy mới, thử lại 1 lần.
final url = Uri.parse('https://api.<san-pham>.${TsuMindEndpoints.domain}/v1/...');
final res = await repo.sendWithServerJws(
  (jws) async => client.get(url, headers: await repo.serverAuthHeaders(jws, 'GET', url)),
);
if (res == null) { /* chưa có JWS dùng được: hoãn tính năng cần máy chủ */ }
else if (res.statusCode == 402) { /* pro_required: hiện màn Pro, không thử lại */ }
```

- Bản Google Play: `onSeePro` `MUST` mở Play Billing, `MUST NOT` mở trang thanh toán web (PRODUCT_POLICY 4.3).
- Đăng xuất và xoá dữ liệu cục bộ: `repo.clear()` + `InstallationId.clear(store)`.
- Mỗi lần khởi động (gọi lại vô hại): `removeLegacyLocalKeys(store)` - xoá khoá ProNotice cũ (PRODUCT_POLICY 7.3) và
  `tsu.signin_reminder.*` của lời nhắc LG3 (AUTH_AND_ACCOUNT 14.4.2 điểm 6, từ v0.11.0).
- Khoá lưu cục bộ: `tsu.installation_id`, `tsu.entitlements.jws`, `tsu.entitlements.jwks`, `tsu.pro_expired.notified_until` (7.6), `tsu.pro_renewal.seen_pro_until` (nội bộ: thiết bị từng thấy Pro còn hạn);
  kho bí mật: `tsu.dpop.key` (chỉ khi dùng `SoftwareDpopKey`).

### Mục Tài khoản trong Cài đặt (từ v0.11.0, AUTH_AND_ACCOUNT 14.4)

```dart
TsuAccountTile(
  state: session == null
      ? (sessionExpired ? TsuAccountState.sessionExpired : TsuAccountState.signedOut)
      : TsuAccountState.signedIn,
  displayName: session?.name,
  email: session?.email,
  status: session?.status ?? TsuAccountStatus.active, // do IdP trả, KHÔNG tự suy luận
  statusReason: session?.statusReason,
  onAppeal: () => openInSystemBrowser(appealUrl),
  onSignIn: startOidcInSystemBrowser, // PKCE S256 + state + nonce, KHÔNG WebView
  onOpenAccountPage: () => openInSystemBrowser(accountPageUrl),
  onOpenWhy: () => openInSystemBrowser(TsuAccountStrings.whyUrl),
  onSignOut: signOut,
  onDeleteAccount: requestAccountDeletion,
)
```

- Chỉ đặt trong Cài đặt (hoặc sau biểu tượng người dùng). `MUST NOT` tự mở bất kỳ bề mặt mời đăng nhập nào (N1-N6).
- Chức năng cần tài khoản (mua Pro, Ủng hộ, hồ sơ, báo cáo gắn tài khoản) gọi thẳng `startOidcInSystemBrowser` khi người
  dùng bấm chức năng đó (14.4.2 điểm 2); app không dựng màn/hộp chọn lối vào (mục 2.1).

### Màn đăng nhập thống nhất + quét QR (từ v0.4.0) - **ngừng dùng** từ v0.11.0

> AUTH_AND_ACCOUNT 2.1 (bộ quy ước v9.0.0+): màn chọn lối vào chỉ cổng vẽ; app `MUST NOT` dùng `TsuSignInScreen`. Phần
> dưới giữ cho app chưa gỡ.

```dart
TsuSignInScreen(
  logo: Image.asset('assets/brand/logo.png'),
  title: 'Chào mừng tới Quly Thu Chi',
  tagline: 'Dữ liệu được mã hoá ngay trên thiết bị.',
  primary: [googleOption, githubOption, tsumindEmailOption], // chỉ lối vào IdP đang bật
  more: [passkeyOption],
  lastUsedId: prefs.lastSignIn,
  onScanToSignIn: () async {
    final link = TsuXdLink.parse(await scanQr()); // null ⇒ "Mã QR này không phải của TsuMIND."
    if (link != null) await openInSystemBrowser(link.uri); // rồi bắt đầu đăng nhập OIDC như thường
  },
  guestLabel: 'Dùng ngay, không cần tài khoản',
  onGuest: startGuest,
  onOpenTerms: () => launch(TsuMindEndpoints.terms),
  onOpenPrivacy: () => launch('${TsuMindEndpoints.origin}/privacy'),
);
```

### Xác nhận đăng nhập máy khác bằng QR - vai xác nhận Đ2 (từ v0.5.0)

App ĐÃ đăng nhập quét QR ở màn đăng nhập `TsuMindEndpoints.domain` trên máy tính. Client OIDC của app cần scope `tsumind.xd` (xin IdP
cấp - phiếu điều phối) và app xin scope đó lúc đăng nhập. Từ 01/12/2026 IdP công bố `tsumind.entitlements`/`tsumind.xd`
song song tên cũ `tsudev.*` tới TM11 (TMNC-EXCEPTION: tên scope do IdP quy định), cùng quyền; client có một tên xin được
tên kia. App mới xin tên `tsumind.*`; JSON 403 vẫn trả tên cũ trong `scope`, `WWW-Authenticate` liệt kê cả hai.

Từ v0.12.0 `TsuXdLink.parse` nhận đúng hai tiền tố viết cứng `TsuXdLink.hosts` - tên miền cũ và `tsumind.com`
(CROSS_DEVICE_LOGIN 4.0, giai đoạn chuyển D-15), không phụ thuộc `--dart-define`; subdomain, cổng khác, host lạ bị từ chối.
`TsuXdLink.host` ngừng dùng.

```dart
final link = TsuXdLink.parse(await scanQr());
if (link == null) return showError('Mã QR này không phải của TsuMIND.');
if (link.flow == TsuXdFlow.push) return openInSystemBrowser(link.uri); // Đ1: app là thiết bị mới
Navigator.push(context, MaterialPageRoute(builder: (_) => TsuXdApproveScreen(
  link: link,
  approver: TsuXdApprover(accessToken: auth.freshAccessToken), // scope tsumind.xd
  unlock: () => appLock.authenticate(reason: 'Xác nhận đăng nhập máy khác'), // BẮT BUỘC (T8)
)));
```

`unlock` trả `true` chỉ khi người dùng mở khoá được (vd. `local_auth` hay khoá ứng dụng sẵn có). Gói không tự kéo
`local_auth`.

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
flutter test                    # 173 test, gồm golden Sáng/Tối, khổ hẹp/rộng và fuzz bộ kiểm JWS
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
- **Account tile** (`TsuAccountTile`): the passive Settings › Account entry - neutral "Not signed in" status, a "Sign in
  with browser" button and "Open account page", "Why sign in?", server-provided `restricted`/`suspended` status. It never
  shows itself. The old sign-in reminder (`TsuSignInReminder`, `SignInReminderPolicy`) and `TsuSignInScreen` are
  deprecated since 0.11.0 and will be removed in the next major version.
- **Pro purchase sheet** (`ProPurchaseSheet`, `showProPurchaseSheet`): TsuMIND apps are free and projects labelled OPEN
  publish their source code; Pro is an optional plan to support the author. The sheet shows the positioning sentence, the benefits that actually work in
  the app, the 1-year non-renewing terms and an unticked confirmation box that enables the buy button.
- **Pro themes** (`TsuProTheme`, `TsuProThemePicker`, `TsuProAvatarFrame`): the five Pro colour themes generated from
  the standards' `pro-themes.json` (WCAG-checked), a Settings → Appearance picker and a gradient avatar frame. High
  contrast always wins; without Pro the app keeps its default colours.
- **Entitlements** (`EntitlementVerifier`, `EntitlementsRepository`): verifies the ES256-signed entitlement JWS from
  the TsuMIND IdP (`TsuMindEndpoints`) against its JWKS (`iss`, `aud`, `exp`, `typ`, `cnf.jkt`), caches it for at most 7 days and falls back
  to the free tier on any error; `jwsForServer()` for product servers.
- **DPoP** (`DpopSigner`, RFC 9449 / RFC 7638) with a per-installation P-256 key, and a random 128-bit
  **installation id**.

Install by pinning a git tag in the app's `pubspec.yaml` (see *Cài* above). Build and test with `flutter pub get`,
`flutter analyze --fatal-infos` and `flutter test`; details in [CONTRIBUTING.md](CONTRIBUTING.md). Report
vulnerabilities privately as described in [SECURITY.md](SECURITY.md). Changes are listed in
[CHANGELOG.md](CHANGELOG.md).
