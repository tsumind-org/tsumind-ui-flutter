// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tsumind_ui/tsumind_ui.dart';

import 'support/fake_link_controller.dart';

void main() {
  const s = TsuLinkSyncStrings.vi;

  Future<void> pumpScreen(
    WidgetTester tester,
    TsuLinkController c, {
    TsuQrScanner? scanQr,
    List<TsuLinkAccessItem> accessItems = const [],
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: TsuLinkSyncScreen(
          controller: c,
          scanQr: scanQr,
          accessItems: accessItems,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Rời màn (gỡ cây) để huỷ hẹn giờ 10 phút trước khi test kết thúc.
  Future<void> leave(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  }

  Future<void> openAdd(WidgetTester tester) async {
    await tester.tap(find.text(s.addDevice));
    await tester.pumpAndSettle();
  }

  testWidgets('máy này + danh sách thiết bị, open() khi hiện', (tester) async {
    final c = FakeLinkController(devices: List.of(sampleDevices));
    await pumpScreen(tester, c);

    expect(c.openCount, 1);
    expect(find.text(s.title), findsOneWidget);
    expect(find.text('Máy tính văn phòng'), findsOneWidget);
    expect(
      find.text('${s.fingerprintPrefix}A1B2 C3D4 E5F6 0718'),
      findsOneWidget,
    );
    expect(find.text('Điện thoại của An'), findsOneWidget);
    expect(find.text('Máy tính bảng'), findsOneWidget);
    expect(find.text(s.neverSynced), findsOneWidget);
    expect(find.textContaining(s.lastSyncPrefix), findsOneWidget);
    expect(find.text(s.sync), findsNWidgets(2));
    await leave(tester);
  });

  testWidgets('danh sách rỗng ⇒ hướng dẫn', (tester) async {
    final c = FakeLinkController();
    await pumpScreen(tester, c);
    expect(find.text(s.noDevices), findsOneWidget);
    await leave(tester);
  });

  testWidgets('L4: rời màn ⇒ close(), huỷ đồng bộ đang chạy', (tester) async {
    final c = FakeLinkController(devices: List.of(sampleDevices));
    await pumpScreen(tester, c);
    await tester.tap(find.text(s.sync).first);
    await tester.pump();
    expect(c.calls, contains('sync:aa11'));

    await leave(tester);
    expect(c.closeCount, 1);
    expect(c.isOpen, isFalse);
    expect(c.calls, contains('sync:cancel:aa11'));
  });

  testWidgets('L4: 10 phút không hoạt động ⇒ close(), Tiếp tục ⇒ open() lại', (
    tester,
  ) async {
    final c = FakeLinkController(devices: List.of(sampleDevices));
    await pumpScreen(tester, c);

    await tester.pump(const Duration(minutes: 9));
    expect(c.closeCount, 0);
    // Chạm ⇒ đặt lại hạn.
    await tester.tap(find.text('Máy tính văn phòng'));
    await tester.pump(const Duration(minutes: 9));
    expect(c.closeCount, 0);

    await tester.pump(const Duration(minutes: 1, seconds: 1));
    expect(c.closeCount, 1);
    expect(c.isOpen, isFalse);
    expect(find.text(s.idlePaused), findsOneWidget);
    final sync = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, s.sync).first,
    );
    expect(sync.onPressed, isNull);

    await tester.tap(find.text(s.resume));
    await tester.pumpAndSettle();
    expect(c.openCount, 2);
    expect(c.isOpen, isTrue);
    expect(find.text(s.idlePaused), findsNothing);
    await leave(tester);
  });

  testWidgets('L4: app chạy nền ⇒ close(), quay lại ⇒ open()', (tester) async {
    final c = FakeLinkController();
    await pumpScreen(tester, c);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(c.closeCount, 1);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(c.openCount, 2);
    await leave(tester);
  });

  testWidgets('đồng bộ: tiến độ trên dòng, xong ⇒ báo, Huỷ ⇒ huỷ thẻ', (
    tester,
  ) async {
    final c = FakeLinkController(devices: List.of(sampleDevices));
    await pumpScreen(tester, c);
    await tester.tap(find.text(s.sync).first);
    await tester.pump();

    c.syncCtl['aa11']!.add(
      const TsuLinkProgress(item: 'rows', done: 3, total: 4),
    );
    await tester.pump();
    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, 0.75);

    await c.syncCtl['aa11']!.close();
    await tester.pump();
    expect(find.text('${s.syncedWith}Điện thoại của An'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);

    await tester.tap(find.text(s.sync).last);
    await tester.pump();
    await tester.tap(find.byTooltip(s.cancel));
    await tester.pump();
    expect(c.calls, contains('sync:cancel:bb22'));
    expect(find.byType(LinearProgressIndicator), findsNothing);
    await leave(tester);
  });

  testWidgets('lỗi lược đồ khác ⇒ nhắc cập nhật app (L5)', (tester) async {
    final c = FakeLinkController(devices: List.of(sampleDevices));
    await pumpScreen(tester, c);
    await tester.tap(find.text(s.sync).first);
    await tester.pump();
    c.syncCtl['aa11']!.addError(
      const TsuLinkException(TsuLinkException.schemaMismatch),
    );
    await tester.pump();
    expect(find.text(s.errSchema), findsOneWidget);
    await leave(tester);
  });

  testWidgets(
    'hiện mã QR: QR + đếm ngược, máy kia quét ⇒ ghép đôi, cổng ghép đôi đóng',
    (tester) async {
      final c = FakeLinkController();
      await pumpScreen(tester, c);
      await openAdd(tester);
      expect(find.text(s.showQr), findsOneWidget);
      expect(find.text(s.scanQr), findsNothing); // app không truyền scanQr
      expect(find.text(s.compareCode), findsOneWidget);

      await tester.tap(find.text(s.showQr));
      await tester.pump();
      await tester.pump();
      expect(find.byType(TsuQrView), findsOneWidget);
      expect(find.textContaining(s.qrExpiresIn), findsOneWidget);

      final paired = TsuLinkDevice(
        fingerprint: 'cc33',
        alias: 'Laptop',
        pairedAt: DateTime.utc(2026, 12, 4),
      );
      c.deviceList.add(paired);
      c.host!.acceptQrResult.complete(paired);
      await tester.pumpAndSettle();
      expect(find.byType(TsuQrView), findsNothing);
      expect(find.text('${s.pairedWith}Laptop'), findsOneWidget);
      expect(find.text('Laptop'), findsOneWidget);
      expect(c.host!.closed, isTrue);
      await leave(tester);
    },
  );

  testWidgets('hiện mã QR rồi "Dùng mã số": chờ máy kia, so 6 chữ số, Khớp', (
    tester,
  ) async {
    final c = FakeLinkController();
    await pumpScreen(tester, c);
    await openAdd(tester);
    await tester.tap(find.text(s.showQr));
    await tester.pump();
    await tester.pump();

    await tester.tap(find.text(s.useCodeInstead));
    await tester.pump();
    expect(c.host!.qrCancel!.isCancelled, isTrue);
    expect(find.text(s.waitingForCode), findsOneWidget);

    final sas = FakeSas();
    c.host!.acceptSasResult.complete(sas);
    await tester.pumpAndSettle();
    expect(find.text('482 913'), findsOneWidget);
    expect(
      c.host!.closed,
      isFalse,
      reason: 'giữ cổng ghép đôi tới khi so xong',
    );

    await tester.tap(find.text(s.match));
    await tester.pumpAndSettle();
    expect(sas.confirmed, isTrue);
    expect(c.host!.closed, isTrue);
    expect(find.text('${s.pairedWith}Điện thoại của An'), findsOneWidget);
    await leave(tester);
  });

  testWidgets(
    'So mã số: tìm máy chưa ghép, chọn, Không khớp ⇒ không ghép, không báo lỗi',
    (tester) async {
      final c = FakeLinkController();
      await pumpScreen(tester, c);
      await openAdd(tester);
      await tester.tap(find.text(s.compareCode));
      await tester.pump();
      expect(find.textContaining(s.noPeers), findsOneWidget);

      c.discoverCtl.add(
        const TsuLinkPeer(
          fingerprint: 'dd44',
          alias: 'Máy cũ',
          addr: '192.168.1.5:7000',
          paired: true,
        ),
      );
      c.discoverCtl.add(
        const TsuLinkPeer(
          fingerprint: 'ee55',
          alias: 'Máy mới',
          addr: '192.168.1.6:7000',
          paired: false,
        ),
      );
      await tester.pump();
      expect(find.text('Máy cũ'), findsNothing);
      await tester.tap(find.text('Máy mới'));
      await tester.pump();
      expect(c.calls, contains('joinSas:ee55'));

      final sas = FakeSas(code: '105377', peerAlias: 'Máy mới');
      c.joinSasResult.complete(sas);
      await tester.pumpAndSettle();
      expect(c.calls, contains('discover:cancel'));
      expect(find.text('105 377'), findsOneWidget);
      expect(find.text('${s.sasBody}Máy mới?'), findsOneWidget);

      await tester.tap(find.text(s.noMatch));
      await tester.pumpAndSettle();
      expect(sas.confirmed, isFalse);
      expect(find.byType(SnackBar), findsNothing);
      await leave(tester);
    },
  );

  testWidgets('Quét mã QR qua scanQr của app ⇒ joinQr; khoá 10 phút ⇒ báo', (
    tester,
  ) async {
    final c = FakeLinkController();
    await pumpScreen(tester, c, scanQr: (_) async => 'tsulink://pair?x');
    await openAdd(tester);
    await tester.tap(find.text(s.scanQr));
    await tester.pump();
    expect(c.calls, contains('joinQr:tsulink://pair?x'));
    c.joinQrResult.completeError(
      const TsuLinkException(TsuLinkException.locked),
    );
    await tester.pumpAndSettle();
    expect(find.text(s.errLocked), findsOneWidget);
    await leave(tester);
  });

  testWidgets('gỡ thiết bị cần xác nhận', (tester) async {
    final c = FakeLinkController(devices: List.of(sampleDevices));
    await pumpScreen(tester, c);
    await tester.tap(find.byType(PopupMenuButton<void>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(s.removeDevice));
    await tester.pumpAndSettle();
    await tester.tap(find.text(s.remove));
    await tester.pumpAndSettle();
    expect(c.calls, contains('remove:aa11'));
    expect(find.text('Điện thoại của An'), findsNothing);
    await leave(tester);
  });

  Future<void> openAccess(WidgetTester tester, String alias) async {
    final row = find.ancestor(
      of: find.text(alias),
      matching: find.byType(ListTile),
    );
    await tester.tap(
      find.descendant(of: row, matching: find.byType(PopupMenuButton<void>)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(s.deviceAccess));
    await tester.pumpAndSettle();
  }

  testWidgets('quyền: dòng chỉ ghi nhãn khi khác "Đọc và ghi"', (tester) async {
    final c = FakeLinkController(devices: List.of(sampleDevices));
    await pumpScreen(tester, c);
    expect(find.text(s.accessReadOnly), findsOneWidget);
    expect(find.text(s.accessReadWrite), findsNothing);
    await leave(tester);
  });

  testWidgets('quyền: đổi sang Chỉ đọc ⇒ setDeviceAccess + báo + nhãn', (
    tester,
  ) async {
    final c = FakeLinkController(devices: List.of(sampleDevices));
    await pumpScreen(tester, c);
    await openAccess(tester, 'Điện thoại của An');
    // Không khai mục ⇒ không có "Giới hạn".
    expect(find.text(s.accessLimited), findsNothing);
    await tester.tap(find.text(s.accessReadOnlyHint));
    await tester.pumpAndSettle();
    await tester.tap(find.text(s.save));
    await tester.pumpAndSettle();
    expect(c.calls, contains('access:aa11:readOnly::'));
    expect(
      find.text('${s.accessSavedPrefix}Điện thoại của An.'),
      findsOneWidget,
    );
    expect(find.text(s.accessReadOnly), findsNWidgets(2));
    await leave(tester);
  });

  testWidgets('quyền: Giới hạn cần chọn ít nhất một mục; Huỷ không đổi', (
    tester,
  ) async {
    final c = FakeLinkController(devices: List.of(sampleDevices));
    await pumpScreen(tester, c, accessItems: sampleAccessItems);
    await openAccess(tester, 'Điện thoại của An');
    await tester.tap(find.text(s.accessLimitedHint));
    await tester.pumpAndSettle();
    final save = find.widgetWithText(FilledButton, s.save);
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
    await tester.tap(find.text('Sổ thu chi'));
    await tester.tap(find.text('Ghi chú'));
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(save).onPressed, isNotNull);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(c.calls, contains('access:aa11:limited:giao_dich:ghi_chu'));
    expect(
      find.text('${s.accessLimitedPrefix}Sổ thu chi, Ghi chú'),
      findsOneWidget,
    );

    // Mở lại: giữ lựa chọn; Huỷ ⇒ không gọi thêm.
    c.calls.clear();
    await openAccess(tester, 'Điện thoại của An');
    final box = find.widgetWithText(CheckboxListTile, 'Sổ thu chi');
    expect(tester.widget<CheckboxListTile>(box).value, isTrue);
    await tester.tap(find.text(s.cancel));
    await tester.pumpAndSettle();
    expect(c.calls.where((x) => x.startsWith('access:')), isEmpty);
    await leave(tester);
  });

  testWidgets('quyền: controller không cài TsuLinkAccessControl ⇒ ẩn mục', (
    tester,
  ) async {
    final c = _NoAccessController(
      FakeLinkController(devices: List.of(sampleDevices)),
    );
    await pumpScreen(tester, c);
    await tester.tap(find.byType(PopupMenuButton<void>).first);
    await tester.pumpAndSettle();
    expect(find.text(s.deviceAccess), findsNothing);
    expect(find.text(s.removeDevice), findsOneWidget);
    await leave(tester);
  });

  testWidgets('open() lỗi ⇒ thông báo + Thử lại', (tester) async {
    final c = FakeLinkController()
      ..openError = const TsuLinkException(TsuLinkException.storageKey);
    await pumpScreen(tester, c);
    expect(find.text(s.errStorage), findsOneWidget);
    c.openError = null;
    await tester.tap(find.text(s.retry));
    await tester.pumpAndSettle();
    expect(find.text('Máy tính văn phòng'), findsOneWidget);
    await leave(tester);
  });

  test('mã lỗi khớp LinkErrorCode của tsulink v0.11.0', () {
    const codes = {
      4: TsuLinkErrorKind.expired,
      9: TsuLinkErrorKind.timeout,
      10: TsuLinkErrorKind.idleTimeout,
      14: TsuLinkErrorKind.locked,
      15: TsuLinkErrorKind.rejected,
      17: TsuLinkErrorKind.schemaMismatch,
      18: TsuLinkErrorKind.clockSkew,
      20: TsuLinkErrorKind.cancelled,
      21: TsuLinkErrorKind.invalidInput,
      24: TsuLinkErrorKind.storage,
      25: TsuLinkErrorKind.storage,
      99: TsuLinkErrorKind.other,
    };
    codes.forEach(
      (code, kind) =>
          expect(TsuLinkException(code).kind, kind, reason: '$code'),
    );
    expect(s.error(const TsuLinkException(TsuLinkException.cancelled)), isNull);
    expect(s.error(StateError('x')), s.errOther);
  });

  test('TsuLinkCancel gọi người nghe một lần, kể cả đăng ký sau khi huỷ', () {
    var n = 0;
    final t = TsuLinkCancel()..onCancel(() => n++);
    t
      ..cancel()
      ..cancel();
    t.onCancel(() => n++);
    expect(n, 2);
    expect(t.isCancelled, isTrue);
  });
}

/// Controller cũ không đặt được quyền (chỉ cài [TsuLinkController]).
class _NoAccessController implements TsuLinkController {
  _NoAccessController(this._f);

  final FakeLinkController _f;

  @override
  Future<TsuLinkSelf> open() => _f.open();
  @override
  Future<void> close() => _f.close();
  @override
  Stream<void> get changes => _f.changes;
  @override
  Future<List<TsuLinkDevice>> devices() => _f.devices();
  @override
  Future<bool> removeDevice(String fingerprint) => _f.removeDevice(fingerprint);
  @override
  Future<TsuLinkHost> startHost() => _f.startHost();
  @override
  Future<TsuLinkDevice> joinQr(String uri, {TsuLinkCancel? cancel}) =>
      _f.joinQr(uri, cancel: cancel);
  @override
  Stream<TsuLinkPeer> discover({TsuLinkCancel? cancel}) =>
      _f.discover(cancel: cancel);
  @override
  Future<TsuLinkSas> joinSas(TsuLinkPeer peer, {TsuLinkCancel? cancel}) =>
      _f.joinSas(peer, cancel: cancel);
  @override
  Stream<TsuLinkProgress> sync(String fingerprint, {TsuLinkCancel? cancel}) =>
      _f.sync(fingerprint, cancel: cancel);
}
