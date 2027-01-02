# tsumind_ui

[![CI](https://github.com/tsumind-org/tsumind-ui-flutter/actions/workflows/ci.yml/badge.svg)](https://github.com/tsumind-org/tsumind-ui-flutter/actions/workflows/ci.yml)
[![OpenSSF Scorecard](https://api.securityscorecards.dev/projects/github.com/tsumind-org/tsumind-ui-flutter/badge)](https://securityscorecards.dev/viewer/?uri=github.com/tsumind-org/tsumind-ui-flutter)
[![OpenSSF Best Practices](https://www.bestpractices.dev/projects/16948/badge)](https://www.bestpractices.dev/projects/16948)

Thành phần giao diện dùng chung của các app Flutter trong hệ TsuMIND. Gói `tsumind_ui` không gọi mạng ngoài (ADR-0008); riêng gói con `packages/tsumind_update_gate` tải bản kê phiên bản ở `tsumind.com` (E1) và chỉ có tiếng Việt (ADR-0021).

| Thành phần | Chuẩn | Việc |
| --- | --- | --- |
| `showTsuOpenExternal`, `TsuLinkPolicy` | PRODUCT_POLICY 3.9 | Lối ra ngoài app: danh sách trắng URL ghim trong mã + modal xác nhận, rồi mở bằng `url_launcher` |
| `TsuLinkSyncScreen`, `TsuLinkController`, `TsuQrView` | LOCAL_SYNC mục 8, ADR-0003 | Màn "Đồng bộ thiết bị"; cài đặt bọc `tsulink` ở gói con `packages/tsumind_ui_link` |
| `TsuUpdateGate`, `TsuUpdateGateView` | APP_INTEGRITY 2.1, 2.2, ADR-0004 | Cổng bắt buộc cập nhật, ở gói con `packages/tsumind_update_gate` |
| `TsuNavColors` | ACCESSIBILITY | Màu thanh điều hướng đủ tương phản |
| `TsuMindEndpoints` | NAMING_CONVENTION 3.4 | Tên miền của hệ, liên kết điều khoản |
| `TsuKeyValueStore`, `removeLegacyLocalKeys` | - | Xoá dữ liệu cục bộ của tính năng đã bỏ (Pro, tài khoản, nhắc đăng nhập) |

## Cài đặt

Ghim **SHA commit của thẻ** (`git ls-remote <repo> 'refs/tags/v1.0.0^{}'`), không ghim tên thẻ:

```yaml
dependencies:
  tsumind_ui:
    git:
      url: https://github.com/tsumind-org/tsumind-ui-flutter.git
      ref: <SHA commit của v1.0.0>
```

Nâng từ 0.x: đọc mục 1.0.0 trong [CHANGELOG.md](CHANGELOG.md) (bản phá vỡ).

## Mở liên kết ngoài app

Mọi lối ra ngoài app đi qua một hàm. URL truyền dạng **chuỗi gốc**: danh sách trắng phải kiểm trước khi `Uri.parse` chuẩn hoá nó.

```dart
final opened = await showTsuOpenExternal(
  context,
  'https://files.tsumind.com/',
  ten: 'TsuFiles',
  dich: 'trang sản phẩm',
);
```

Cho qua: `https` tới `tsumind.com` và `*.tsumind.com`. Trang cửa hàng của chính app cần khai mã:

```dart
const policy = TsuLinkPolicy(applicationId: 'com.tsumind.files', microsoftStoreId: '<mã Store>');
await showTsuOpenExternal(context, 'market://details?id=com.tsumind.files',
    ten: 'TsuFiles', dich: 'trang cửa hàng', policy: policy);
```

URL ngoài danh sách trắng: hàm trả `false`, không hiện modal, không mở. App không gọi `launchUrl` trực tiếp.
Trên Android và iOS, app tự khai phần cấu hình mà [`url_launcher`](https://pub.dev/packages/url_launcher) yêu cầu.

## Chuẩn giao diện app (`DESIGN_SYSTEM.md` mục 5.1)

Kiểu phẳng hoàn toàn (ADR-0074): nền một màu, nút một màu, không gradient, không bóng, không kính mờ. Dùng widget của gói, không tự vẽ. Gắn một lần vào theme:

```dart
final scheme = ColorScheme.fromSeed(seedColor: myColor, brightness: brightness);
ThemeData(
  colorScheme: scheme,
  extensions: [TsuAppUiTheme.fromColorScheme(scheme)],
);
```

| Thay | Bằng |
| --- | --- |
| `FilledButton`, `FilledButton.icon`, `OutlinedButton` | `TsuButton`, `TsuButton.icon` (`variant`: `primary`, `secondary`, `danger`) |
| `AppBar` | `TsuAppBar` (truyền logo + tên ở `title`) |
| `AlertDialog` | `TsuDialog` (`title`/`content`/`actions` giữ nguyên; `solidBody: true` khi có ô nhập hoặc chữ màu trạng thái) |
| `PopupMenuButton`, `DropdownButton` | `TsuPopupMenuButton`, `TsuDropdown` |
| `Card` | `TsuCard` |

`glassEffects` và các trường bóng, kính, gradient chỉ còn để mã cũ biên dịch được, không còn tác dụng. Màu chính bất kỳ vẫn đủ tương phản chữ trên nút.

## Huy hiệu "bản cũ" (`APP_INTEGRITY.md` mục 2.6)

```dart
// recent/latest lấy từ bản kê ĐÃ kiểm chữ ký; không gọi thêm lượt mạng.
final k = demBanCham(current: phienBan, recent: banKe.recent, latest: banKe.latest);

TsuUpdateBadge(soBanCham: k, size: 48, child: Image.asset('assets/icon.png'))
```

`k` = 0 không huy hiệu, 1 vàng, từ 2 đỏ; tự dùng bản nhỏ (huy hiệu ≤ 24) và bản tương phản cao, kèm tooltip + nhãn trợ năng tiếng Việt.
Huy hiệu không thay modal khoá mục 2.2. Ảnh trong `assets/update_badge/` lấy từ `.standards/templates/update-badge/` (bản `-small` là
SVG dùng chung dựng ở 72 px). Biểu tượng khay, thanh tác vụ, ảnh lớn thông báo vẫn do app tự ghép bằng `ghep-huy-hieu.mjs`.

## Đồng bộ thiết bị

`tsumind_ui` chỉ chứa giao diện và kiểu Dart thuần; app dùng plugin `tsulink` thêm gói con (cùng SHA):

```yaml
  tsumind_ui_link:
    git:
      url: https://github.com/tsumind-org/tsumind-ui-flutter.git
      ref: <SHA commit của v1.0.0>
      path: packages/tsumind_ui_link
```

```dart
// Kho mã hoá của tsulink; khoá do app giữ trong kho bí mật của nền tảng.
final node = await LinkNode.openEncrypted(/* ... */);
Navigator.of(context).push(MaterialPageRoute<void>(
  builder: (_) => TsuLinkSyncScreen(
    controller: LinkNodeController(node: node /* ... */),
    scanQr: scanWithYourCamera,
    accessItems: const [TsuLinkAccessItem(id: 'so', label: 'Sổ thu chi')],
  ),
));
```

Màn mở cổng khi hiện, đóng khi rời màn, app chạy nền hoặc 10 phút không thao tác. Controller cài thêm `TsuLinkAccessControl`
thì màn hiện quyền ghi theo thiết bị.

## Cổng bắt buộc cập nhật

Thêm gói con `tsumind_update_gate` (git, `path: packages/tsumind_update_gate`, cùng tag), rồi bọc app:

```dart
final gate = TsuUpdateGate(
  product: 'qulythuchi', // mã trong bản kê
  channel: 'github', // kênh biết lúc dựng
  platform: 'android',
  version: phienBanApp, // YY.M.DDNN, lấy từ gói cài
  store: khoCaiDat, // TsuKeyValueStore của app
);

MaterialApp(
  builder: (_, child) => TsuUpdateGateView(
    gate: gate,
    onUpdate: moTrangTai, // (context) => ..., context nằm trên lớp khoá
    onExport: xuatDuLieu,
    appLocked: dangKhoaPin,
    child: child!,
  ),
);
```

App khai `tsumind.com` ở `update_hosts` của `network-egress.json`.

- Android: bản phát hành dựng với `--dart-define=TSU_APK_CERT_SHA256=<vân tay SHA-256 chứng thư ký>` (nhiều vân tay cách nhau dấu phẩy: khoá APK và khoá
  Play App Signing). Bản dựng thử không truyền. App có kênh cửa hàng truyền `onDownloadOfficial` mở trang tải ở `tsumind.com`. App tự dừng việc chạy nền theo
  `gate.isLocked`, không theo `requiredVersion`.
  - Ghim sai hoặc thiếu là khoá mọi người dùng: bước phát hành MUST so vân tay ghim với `apksigner verify --print-certs` của chính APK vừa dựng, và dừng khi
    thiếu biến. Bản cho Google Play ghim khoá ký app của Play, không ghim khoá upload.
  - Xoay khoá: ghim cả khoá cũ lẫn khoá mới, vì máy Android cũ vẫn thấy khoá cũ.
  - Gọi `gate.check()` sau `WidgetsFlutterBinding.ensureInitialized()`; gọi trước thì đọc chữ ký bị lỗi.
- App có màn khoá PIN đặt `appLocked: true` khi màn đó đang hiện, để nút "Xuất dữ liệu" không vượt PIN.
- App dùng `MaterialApp.router` truyền `backButtonDispatcher: TsuGateBackButtonDispatcher(gate)`, để nút Quay lại của Android tác động vào lớp
  khoá chứ không đóng màn đang mở của app phía dưới. App dùng `routerConfig:` thì tách thành `routerDelegate`, `routeInformationParser`,
  `routeInformationProvider`, vì Flutter không cho truyền `routerConfig` cùng `backButtonDispatcher`.
- App dùng `MaterialApp` không có router gọi `TsuGateBackObserver(gate).attach()` trước `runApp`.
- Phiên bản sai khuôn (`v26.12.2401`, `26.12.2401+7`) làm cổng tắt: test phát hành của app `MUST` kiểm `gate.isActive`.
- App tự vẽ thanh tiêu đề thì đặt thanh đó NGOÀI cổng, để vẫn thu nhỏ và đóng được cửa sổ.
- App có dịch vụ nền thì nghe `gate` (là `ChangeNotifier`) và dừng dịch vụ khi `gate.isLocked`.
- Truyền `logo:` (vuông) để hộp thoại khoá hiện logo kèm huy hiệu bản cũ (mục 2.6). Trên Windows, gói tự vẽ huy hiệu ở nút thanh tác vụ. App có khay
  thì tự đổi biểu tượng khay theo `gate.soBanCham`.
- Gói chưa gồm hộp thoại "Phiên bản không chính thức" (mục 2.3).

## Phát triển

```bash
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze --fatal-infos
flutter test                                                  # gồm golden Sáng/Tối (Linux + Flutter ghim trong CI)
```

## English summary

`tsumind_ui` is the shared Flutter UI package of the TsuMIND apps:

- **External links** (`showTsuOpenExternal`, `TsuLinkPolicy`): a hard-coded URL allowlist checked on the raw string, plus a
  confirmation dialog before the app opens anything outside itself.
- **Device sync screen** (`TsuLinkSyncScreen`): pairing and syncing over the local network, backed by `tsulink` through the
  `packages/tsumind_ui_link` sub-package.

The package makes no internet requests. User-facing text is Vietnamese only. Licence: see [LICENSE](LICENSE).
