@Tags(['golden'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tsumind_ui/tsumind_ui.dart';

import 'support/fake_link_controller.dart';

/// Golden Sáng/Tối. Sinh lại: `flutter test --update-goldens test/golden_test.dart`
/// (chỉ trên Linux, đúng Flutter ghim trong CI) rồi soát ảnh bằng mắt trước khi commit.
void main() {
  Widget sheet(Brightness b) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(brightness: b, fontFamily: 'Roboto'),
    home: MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              for (final locale in const [Locale('vi'), Locale('en')])
                for (final k in TsuBadgeKind.values)
                  TsuNameWithBadge(
                    name: 'Trần Văn An (${k.name}, ${locale.languageCode})',
                    badge: k,
                    locale: locale,
                    style: const TextStyle(fontSize: 16, height: 1.5),
                  ),
              const SizedBox(
                width: 220,
                child: TsuNameWithBadge(
                  name: 'Nguyễn Thị Phương Thảo Trang',
                  badge: TsuBadgeKind.both,
                  style: TextStyle(fontSize: 14, height: 1.43),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  // Giữa trưa UTC ⇒ ngày theo giờ máy giống nhau ở mọi múi giờ ±11 giờ.
  final until = DateTime.utc(2026, 11, 26, 12);
  final renewals = {
    'nhac': ProRenewalDecision.reminder(proUntil: until, daysLeft: 7),
    'het_ky': ProRenewalDecision.expired(proUntil: until),
  };

  Widget renewal(Brightness b, ProRenewalDecision d) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(brightness: b, fontFamily: 'Roboto'),
    home: Scaffold(
      body: ProRenewalDialog(decision: d, locale: const Locale('vi')),
    ),
  );

  for (final b in Brightness.values) {
    final name = b == Brightness.light ? 'sang' : 'toi';

    for (final MapEntry(key: kind, value: d) in renewals.entries) {
      for (final (label, size) in [
        ('hep', const Size(360, 640)),
        ('rong', const Size(1024, 640)),
      ]) {
        testWidgets('ProRenewal $kind - $name - $label', (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(renewal(b, d));
          await expectLater(
            find.byType(Scaffold),
            matchesGoldenFile('goldens/pro_renewal_${kind}_${name}_$label.png'),
          );
        });
      }
    }

    testWidgets('huy hiệu - $name', (tester) async {
      tester.view.physicalSize = const Size(420, 520);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(sheet(b));
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/tsu_badge_$name.png'),
      );
    });

    // Màn "Đồng bộ thiết bị" (TL3, ADR-0003): một dòng đang đồng bộ 40 %, rồi hộp thoại so 6 chữ số.
    testWidgets('Đồng bộ thiết bị - $name', (tester) async {
      tester.view.physicalSize = const Size(400, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const key = ValueKey('man');
      final c = FakeLinkController(devices: List.of(sampleDevices));
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(brightness: b, fontFamily: 'Roboto'),
            home: TsuLinkSyncScreen(controller: c),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(TsuLinkSyncStrings.vi.sync).first);
      await tester.pump();
      c.syncCtl['aa11']!.add(
        const TsuLinkProgress(item: 'rows', done: 2, total: 5),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(key),
        matchesGoldenFile('goldens/device_sync_$name.png'),
      );

      await tester.tap(find.text(TsuLinkSyncStrings.vi.addDevice));
      await tester.pumpAndSettle();
      await tester.tap(find.text(TsuLinkSyncStrings.vi.showQr));
      await tester.pump();
      await tester.pump();
      await tester.tap(find.text(TsuLinkSyncStrings.vi.useCodeInstead));
      await tester.pump();
      c.host!.acceptSasResult.complete(FakeSas());
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(key),
        matchesGoldenFile('goldens/device_sync_so_ma_$name.png'),
      );
      await tester.pumpWidget(const SizedBox());
    });

    // Bảng "Quyền của thiết bị" (TL5, quyền GHI theo thiết bị của tsulink): Giới hạn, đã chọn hai mục.
    testWidgets('Quyền của thiết bị - $name', (tester) async {
      tester.view.physicalSize = const Size(400, 820);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const key = ValueKey('man');
      final c = FakeLinkController(devices: List.of(sampleDevices));
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(brightness: b, fontFamily: 'Roboto'),
            home: TsuLinkSyncScreen(
              controller: c,
              accessItems: sampleAccessItems,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(PopupMenuButton<void>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(TsuLinkSyncStrings.vi.deviceAccess));
      await tester.pumpAndSettle();
      await tester.tap(find.text(TsuLinkSyncStrings.vi.accessLimitedHint));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sổ thu chi'));
      await tester.tap(find.text('Ghi chú'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(key),
        matchesGoldenFile('goldens/device_access_$name.png'),
      );
      await tester.pumpWidget(const SizedBox());
    });

    // Mục Tài khoản thụ động (AUTH_AND_ACCOUNT 14.4.2): chưa đăng nhập, hết phiên, đã đăng nhập bị tạm khoá.
    testWidgets('mục Tài khoản - $name', (tester) async {
      tester.view.physicalSize = const Size(360, 820);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Widget tile(TsuAccountState st, {TsuAccountStatus? status}) =>
          TsuAccountTile(
            state: st,
            displayName: 'Trần Văn An',
            email: 'an@example.com',
            status: status ?? TsuAccountStatus.active,
            statusReason: status == null ? null : 'Lý do do máy chủ trả.',
            onAppeal: () {},
            onSignOut: () {},
            onDeleteAccount: () {},
            onSignIn: () {},
            onOpenAccountPage: () {},
            onOpenWhy: () {},
            locale: const Locale('vi'),
          );
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(brightness: b, fontFamily: 'Roboto'),
          home: Scaffold(
            body: ListView(
              children: [
                tile(TsuAccountState.signedOut),
                const Divider(),
                tile(TsuAccountState.sessionExpired),
                const Divider(),
                tile(
                  TsuAccountState.signedIn,
                  status: TsuAccountStatus.suspended,
                ),
              ],
            ),
          ),
        ),
      );
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/tsu_account_tile_$name.png'),
      );
    });
  }
}
