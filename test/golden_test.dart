@Tags(['golden'])
library;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tsumind_ui/tsumind_ui.dart';

import 'support/fake_link_controller.dart';

/// Golden Sáng/Tối. Sinh lại: `flutter test --update-goldens test/golden_test.dart`
/// (chỉ trên Linux, đúng Flutter ghim trong CI) rồi soát ảnh bằng mắt trước khi commit.
void main() {
  for (final b in Brightness.values) {
    final name = b == Brightness.light ? 'sang' : 'toi';

    testWidgets('Xác nhận mở ngoài app - $name', (tester) async {
      tester.view.physicalSize = const Size(400, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const key = ValueKey('man');
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(brightness: b, fontFamily: 'Roboto'),
            home: Scaffold(
              body: Center(
                child: Builder(
                  builder: (context) => TextButton(
                    onPressed: () => showTsuOpenExternal(
                      context,
                      'https://files.tsumind.com/',
                      ten: 'TsuFiles',
                      dich: 'trang sản phẩm',
                    ),
                    child: const Text('Trang sản phẩm'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Trang sản phẩm'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(key),
        matchesGoldenFile('goldens/open_external_$name.png'),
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
  }
}
