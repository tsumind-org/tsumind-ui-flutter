# tsumind_ui

[![CI](https://github.com/tsumind-org/tsumind-ui-flutter/actions/workflows/ci.yml/badge.svg)](https://github.com/tsumind-org/tsumind-ui-flutter/actions/workflows/ci.yml)
[![OpenSSF Scorecard](https://api.securityscorecards.dev/projects/github.com/tsumind-org/tsumind-ui-flutter/badge)](https://securityscorecards.dev/viewer/?uri=github.com/tsumind-org/tsumind-ui-flutter)
[![OpenSSF Best Practices](https://www.bestpractices.dev/projects/16948/badge)](https://www.bestpractices.dev/projects/16948)

Thành phần giao diện dùng chung của các app Flutter trong hệ TsuMIND. Gói không gọi mạng ngoài (ADR-0008) và chỉ có tiếng Việt (ADR-0021).

| Thành phần | Chuẩn | Việc |
| --- | --- | --- |
| `TsuSupportButton`, `TsuSupportDialog`, `TsuSupport` | PRODUCT_POLICY 3.7, mẫu `UNG_HO_VA_MO_NGOAI_APP.md` | Nút "Đồng hành" + modal "Mời tác giả ly cà phê", chữ nguyên văn; bản dựng `play`/`appstore` không có nút |
| `showTsuOpenExternal`, `TsuLinkPolicy` | PRODUCT_POLICY 3.9 | Lối ra ngoài app: danh sách trắng URL ghim trong mã + modal xác nhận, rồi mở bằng `url_launcher` |
| `TsuLinkSyncScreen`, `TsuLinkController`, `TsuQrView` | LOCAL_SYNC mục 8, ADR-0003 | Màn "Đồng bộ thiết bị"; cài đặt bọc `tsulink` ở gói con `packages/tsumind_ui_link` |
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

## Nút "Đồng hành"

Chỉ đặt ở Cài đặt và màn Giới thiệu:

```dart
if (TsuSupport.enabled) const TsuSupportButton(ten: 'TsuFiles', slug: 'tsufiles'),
```

Bản Google Play / App Store dựng với `--dart-define=TSU_KENH=play` hoặc `appstore`. `TsuSupport.enabled` là hằng lúc biên dịch,
nên `if` như trên bỏ nút và chuỗi khỏi bản dựng.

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

Repo app KHÔNG tự đặt gradient, bóng, độ mờ: dùng widget của gói. Gắn một lần vào theme:

```dart
final scheme = ColorScheme.fromSeed(seedColor: myColor, brightness: brightness);
ThemeData(
  colorScheme: scheme,
  extensions: [TsuAppUiTheme.fromColorScheme(scheme, glassEffects: effectsOn)],
);
```

| Thay | Bằng |
| --- | --- |
| `FilledButton`, `FilledButton.icon`, `OutlinedButton` | `TsuButton`, `TsuButton.icon` (`variant`: `primary`, `secondary`, `danger`) |
| `AppBar` | `TsuAppBar` (kính; truyền logo + tên ở `title`) |
| `AlertDialog` | `TsuDialog` (`title`/`content`/`actions` giữ nguyên; `solidBody: true` khi có ô nhập hoặc chữ màu trạng thái) |
| `PopupMenuButton`, `DropdownButton` | `TsuPopupMenuButton`, `TsuDropdown` |
| `Card` | `TsuCard` |

`MediaQuery.highContrast` hoặc `glassEffects: false` ⇒ nền đặc, không làm mờ. Màu chính bất kỳ vẫn đủ tương phản chữ trên nút.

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

## Phát triển

```bash
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze --fatal-infos
flutter test                                                  # gồm golden Sáng/Tối (Linux + Flutter ghim trong CI)
flutter test --dart-define=TSU_KENH=play test/support_test.dart
```

## English summary

`tsumind_ui` is the shared Flutter UI package of the TsuMIND apps:

- **Support entry** (`TsuSupportButton`): a voluntary "buy the author a coffee" button and dialog; absent from Play / App Store builds.
- **External links** (`showTsuOpenExternal`, `TsuLinkPolicy`): a hard-coded URL allowlist checked on the raw string, plus a
  confirmation dialog before the app opens anything outside itself.
- **Device sync screen** (`TsuLinkSyncScreen`): pairing and syncing over the local network, backed by `tsulink` through the
  `packages/tsumind_ui_link` sub-package.

The package makes no internet requests. User-facing text is Vietnamese only. Licence: see [LICENSE](LICENSE).
