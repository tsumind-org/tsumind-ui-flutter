import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tsumind_ui/tsumind_ui.dart' show TsuButton, TsuUpdateBadge;
import 'package:tsumind_update_gate/tsumind_update_gate.dart';

import 'support.dart';

class _Duong extends RouterDelegate<Object>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<Object> {
  _Duong(this.navigatorKey);
  @override
  final GlobalKey<NavigatorState> navigatorKey;
  @override
  Widget build(BuildContext context) => Navigator(
    key: navigatorKey,
    onGenerateRoute: (_) =>
        MaterialPageRoute<void>(builder: (_) => const Text('Màn gốc')),
  );
  @override
  Future<void> setNewRoutePath(Object configuration) async {}
}

void main() {
  late NguoiKy k;
  late TsuSignedManifest coMoi, khongMoi;
  setUpAll(() async {
    k = await NguoiKy.tao();
    coMoi = await k.ky(
      banKe({
        'github': {'latest': '26.12.2501'},
      }),
    );
    khongMoi = await k.ky(banKe({}));
  });

  var bamApp = 0;
  Widget app(
    TsuUpdateGate g, {
    TsuGateAction? capNhat,
    TsuGateAction? xuat,
    TsuGateAction? taiChinhThuc,
    DateTime Function()? now,
    bool appLocked = false,
    Widget? logo,
    TsuTaskbarDraw? taskbar,
  }) => MaterialApp(
    builder: (_, child) => TsuUpdateGateView(
      gate: g,
      onUpdate: capNhat ?? (_) {},
      onExport: xuat ?? (_) {},
      onDownloadOfficial: taiChinhThuc,
      now: now,
      appLocked: appLocked,
      logo: logo,
      drawTaskbar: taskbar ?? (_, _) async {},
      child: child!,
    ),
    home: Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: TextButton(
          autofocus: true,
          onPressed: () => bamApp++,
          child: const Text('Chức năng app'),
        ),
      ),
    ),
  );

  Future<void> cho(WidgetTester t, TsuUpdateGate g) async {
    await t.runAsync(g.check);
    await t.pumpAndSettle();
  }

  setUp(() => bamApp = 0);

  testWidgets('có bản mới: khoá, chỉ hai nút, không có nút bỏ qua', (t) async {
    final g = cong(k, NguonGia(() async => coMoi));
    await t.pumpWidget(app(g));
    await cho(t, g);
    expect(find.text('Cần cập nhật ứng dụng'), findsOneWidget);
    expect(
      find.text(
        'Đã có phiên bản 26.12.2501. Để bảo vệ an toàn cho bạn và hệ thống, phiên bản 26.12.2401 '
        'không còn được sử dụng. Vui lòng cập nhật lên phiên bản mới nhất.',
      ),
      findsOneWidget,
    );
    final nut = t
        .widgetList<TsuButton>(find.byType(TsuButton))
        .map((b) => (b.child as Text).data);
    expect(nut, unorderedEquals(['Cập nhật ngay', 'Xuất dữ liệu']));

    // Chuột, bàn phím, phím Esc và nút Quay lại đều không mở lại được chức năng.
    await t.tapAt(const Offset(30, 20));
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    for (var i = 0; i < 6; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      expect(
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<TextButton>(),
        isNull,
      );
    }
    expect(bamApp, 0);
    expect(find.text('Cần cập nhật ứng dụng'), findsOneWidget);
  });

  testWidgets('trình đọc màn hình chỉ thấy hộp thoại', (t) async {
    final h = t.ensureSemantics();
    final g = cong(k, NguonGia(() async => coMoi));
    await t.pumpWidget(app(g));
    expect(find.semantics.byLabel('Chức năng app'), findsOneWidget);
    await cho(t, g);
    expect(find.semantics.byLabel('Chức năng app'), findsNothing);
    expect(find.semantics.byLabel('Cập nhật ngay'), findsOneWidget);
    h.dispose();
  });

  testWidgets('huy hiệu bản cũ ở hộp thoại và thanh tác vụ', (t) async {
    final ve = <(String?, String)>[];
    Future<void> taskbar(String? icon, String nhan) async =>
        ve.add((icon?.split('/').last, nhan));
    Future<TsuSignedManifest> muc(List<String> recent) => k.ky(
      banKe({
        'github': {'latest': recent.first, 'recent': recent},
      }),
    );
    final mot = (await t.runAsync(() => muc(['26.12.2501'])))!;
    final hai = (await t.runAsync(() => muc(['26.12.2502', '26.12.2501'])))!;
    var tra = mot;
    final g = cong(k, NguonGia(() async => tra));
    await t.pumpWidget(app(g, logo: const FlutterLogo(), taskbar: taskbar));
    await cho(t, g);
    expect(t.widget<TsuUpdateBadge>(find.byType(TsuUpdateBadge)).soBanCham, 1);
    expect(ve.last, ('badge-update-warning.ico', TsuUpdateBadge.nhanCu));

    tra = hai;
    await cho(t, g);
    expect(t.widget<TsuUpdateBadge>(find.byType(TsuUpdateBadge)).soBanCham, 2);
    expect(ve.last, ('badge-update-critical.ico', TsuUpdateBadge.nhanRatCu));

    // Chỉ mất tiêu điểm: không vẽ. Cửa sổ ẩn rồi hiện: Windows bỏ huy hiệu, phải vẽ lại.
    final lan = ve.length;
    void doi(List<AppLifecycleState> ds) =>
        ds.forEach(t.binding.handleAppLifecycleStateChanged);
    doi([AppLifecycleState.inactive, AppLifecycleState.resumed]);
    expect(ve.length, lan);
    doi([
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]);
    expect(ve.length, lan + 1);

    tra = khongMoi;
    await cho(t, g);
    expect(find.byType(TsuUpdateBadge), findsNothing);
    expect(ve.last.$1, isNull, reason: 'hết chậm thì gỡ huy hiệu');
  });

  testWidgets('cổng kiểm xong trước khi dựng giao diện: vẫn vẽ huy hiệu', (
    t,
  ) async {
    final ve = <String?>[];
    final g = cong(k, NguonGia(() async => coMoi));
    await t.runAsync(g.check);
    await t.pumpWidget(app(g, taskbar: (icon, _) async => ve.add(icon)));
    expect(ve, hasLength(1));
    expect(ve.single, isNotNull);
  });

  group('phiên bản không chính thức (APP_INTEGRITY 2.3)', () {
    final khoa = 'ab' * 32;
    final la = 'cd' * 32;
    TsuUpdateGate goi(
      TsuSignerReader doc, {
      String platform = 'android',
      TsuSignedManifest? ke,
    }) => cong(
      k,
      NguonGia(() async => ke ?? khongMoi),
      platform: platform,
      officialCerts: khoa.toUpperCase(),
      readSigners: doc,
    );

    testWidgets('chữ ký khớp: không khoá', (t) async {
      final g = goi(() async => [khoa]);
      await t.pumpWidget(app(g));
      await cho(t, g);
      expect((g.isUnofficial, g.isLocked), (false, false));
      expect(find.text('Phiên bản không chính thức'), findsNothing);
    });

    testWidgets('chữ ký khác: khoá, đúng câu chữ, đúng hai nút', (t) async {
      final viec = <String>[];
      final truoc = bamApp;
      final g = goi(() async => [la], ke: coMoi);
      await t.pumpWidget(
        app(
          g,
          capNhat: (_) => viec.add('cập nhật'),
          xuat: (_) => viec.add('xuất'),
          taiChinhThuc: (_) => viec.add('tải'),
        ),
      );
      await cho(t, g);
      expect(find.text('Phiên bản không chính thức'), findsOneWidget);
      expect(find.text('Cần cập nhật ứng dụng'), findsNothing);
      expect(
        find.text(
          'Ứng dụng này đã bị sửa đổi hoặc không được tải từ nguồn chính thức nên không thể kết nối với hệ thống '
          'TsuMIND. Hãy tải bản chính thức tại tsumind.com.',
        ),
        findsOneWidget,
      );
      expect(find.byType(TsuButton), findsNWidgets(2));
      await t.tap(find.text('Chức năng app'), warnIfMissed: false);
      expect(bamApp, truoc);
      await t.tap(find.text('Tải bản chính thức'));
      await t.pumpAndSettle();
      await t.tap(find.text('Xuất dữ liệu'));
      await t.pumpAndSettle();
      expect(viec, ['tải', 'xuất']);
    });

    test('không đọc được, không có, hoặc thừa người ký: khoá', () async {
      for (final doc in <TsuSignerReader>[
        () async => throw PlatformException(code: 'signers'),
        () async => const [],
        () async => [khoa, la],
      ]) {
        final g = goi(doc);
        await g.check();
        expect(g.isUnofficial, isTrue);
      }
    });

    test('đọc lỗi tạm thời: khoá, lượt sau đọc được thì mở', () async {
      var loi = true;
      var luot = 0;
      final g = goi(() async {
        luot++;
        return loi ? throw PlatformException(code: 'signers') : [khoa];
      });
      await g.check();
      expect(g.isLocked, isTrue);
      loi = false;
      await g.check();
      expect(g.isLocked, isFalse);
      await g.check();
      expect(luot, 2, reason: 'đọc được rồi thì không đọc nữa');
    });

    test('không ghim vân tay, hoặc không phải Android: không kiểm', () async {
      for (final g in [
        cong(k, NguonGia(() async => khongMoi), platform: 'android'),
        goi(() async => fail('đã đọc chữ ký'), platform: 'windows'),
      ]) {
        await g.check();
        expect(g.isLocked, isFalse);
      }
    });
  });

  testWidgets('không có bản mới: app dùng bình thường', (t) async {
    final g = cong(k, NguonGia(() async => khongMoi));
    await t.pumpWidget(app(g));
    await cho(t, g);
    await t.tap(find.text('Chức năng app'));
    expect((bamApp, find.text('Cập nhật ngay').evaluate().length), (1, 0));
  });

  testWidgets('hai nút gọi đúng việc; lỗi thì báo và cho thử lại', (t) async {
    final goi = <String>[];
    final g = cong(k, NguonGia(() async => coMoi));
    await t.pumpWidget(
      app(
        g,
        capNhat: (_) => goi.add('cập nhật'),
        xuat: (_) {
          goi.add('xuất');
          throw StateError('ổ đầy');
        },
      ),
    );
    await cho(t, g);
    await t.tap(find.text('Cập nhật ngay'));
    await t.pumpAndSettle();
    await t.tap(find.text('Xuất dữ liệu'));
    await t.pumpAndSettle();
    expect(find.textContaining('Chưa xuất được dữ liệu'), findsOneWidget);
    await t.tap(find.text('Xuất dữ liệu'));
    await t.pumpAndSettle();
    expect(goi, ['cập nhật', 'xuất', 'xuất']);
  });

  testWidgets('hộp thoại của nút Xuất dữ liệu hiện trên lớp khoá', (t) async {
    String? matKhau;
    var capNhat = 0;
    final g = cong(k, NguonGia(() async => coMoi));
    await t.pumpWidget(
      app(
        g,
        capNhat: (_) => capNhat++,
        xuat: (c) async => matKhau = await showDialog<String>(
          context: c,
          builder: (d) => SimpleDialog(
            children: [
              TextButton(
                onPressed: () => Navigator.pop(d, 'đã nhập'),
                child: const Text('Nhập mật khẩu'),
              ),
            ],
          ),
        ),
      ),
    );
    await cho(t, g);
    await t.tap(find.text('Xuất dữ liệu'));
    await t.pumpAndSettle();
    // Đang xuất vẫn không tắt nút Cập nhật ngay.
    final nut = t.widget<TsuButton>(
      find.ancestor(
        of: find.text('Cập nhật ngay'),
        matching: find.byType(TsuButton),
      ),
    );
    expect(nut.onPressed, isNotNull);
    await t.tap(find.text('Nhập mật khẩu'));
    await t.pumpAndSettle();
    expect(matKhau, 'đã nhập');
    await t.tap(find.text('Cập nhật ngay'));
    await t.pumpAndSettle();
    expect(capNhat, 1);
    expect(find.text('Cần cập nhật ứng dụng'), findsOneWidget);
  });

  testWidgets('nút Quay lại đóng hộp thoại của lớp khoá, không đụng app', (
    t,
  ) async {
    final g = cong(k, NguonGia(() async => coMoi));
    final appNav = GlobalKey<NavigatorState>();
    await t.pumpWidget(
      MaterialApp.router(
        theme: ThemeData(scaffoldBackgroundColor: Colors.transparent),
        backButtonDispatcher: TsuGateBackButtonDispatcher(g),
        routerDelegate: _Duong(appNav),
        builder: (_, child) => TsuUpdateGateView(
          gate: g,
          onUpdate: (_) {},
          onExport: (c) => showDialog<void>(
            context: c,
            builder: (_) => const Text('Hỏi mật khẩu'),
          ),
          child: child!,
        ),
      ),
    );
    unawaited(
      appNav.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => const Text('Biểu mẫu dở')),
      ),
    );
    await cho(t, g);
    expect(
      t.widget<Scaffold>(find.byType(Scaffold).last).backgroundColor!.a,
      1,
    );
    await t.tap(find.text('Xuất dữ liệu'));
    await t.pumpAndSettle();
    expect(await t.binding.handlePopRoute(), isTrue);
    await t.pumpAndSettle();
    expect(find.text('Hỏi mật khẩu'), findsNothing);
    expect(appNav.currentState!.canPop(), isTrue);
    expect(await t.binding.handlePopRoute(), isFalse, reason: 'ẩn app');
    expect(appNav.currentState!.canPop(), isTrue);
    expect(find.text('Cần cập nhật ứng dụng'), findsOneWidget);
  });

  testWidgets('MaterialApp thường: nút Quay lại không đóng màn của app', (
    t,
  ) async {
    final g = cong(k, NguonGia(() async => coMoi));
    final nghe = TsuGateBackObserver(g)..attach();
    addTearDown(() => WidgetsBinding.instance.removeObserver(nghe));
    final he = <String>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (c) async {
        he.add(c.method);
        return null;
      },
    );
    addTearDown(
      () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await t.pumpWidget(
      app(
        g,
        xuat: (c) => showDialog<void>(
          context: c,
          builder: (_) => const Text('Hỏi mật khẩu'),
        ),
      ),
    );
    final nav = t.state<NavigatorState>(find.byType(Navigator).first);
    unawaited(
      nav.push(
        MaterialPageRoute<void>(builder: (_) => const Text('Biểu mẫu dở')),
      ),
    );
    await cho(t, g);
    await t.tap(find.text('Xuất dữ liệu'));
    await t.pumpAndSettle();
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.text('Hỏi mật khẩu'), findsNothing);
    expect(he, isNot(contains('SystemNavigator.pop')));
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(he, contains('SystemNavigator.pop'));
    expect(nav.canPop(), isTrue, reason: 'màn đang nhập dở còn nguyên');
    expect(find.text('Cần cập nhật ứng dụng'), findsOneWidget);
  });

  testWidgets('app đang khoá PIN: chờ mở khoá rồi mới phủ', (t) async {
    final g = cong(k, NguonGia(() async => coMoi));
    await t.pumpWidget(app(g, appLocked: true));
    await cho(t, g);
    expect(g.isLocked, isTrue);
    expect(find.text('Xuất dữ liệu'), findsNothing);
    await t.pumpWidget(app(g));
    await t.pumpAndSettle();
    expect(find.text('Xuất dữ liệu'), findsOneWidget);
    await t.pumpWidget(app(g, appLocked: true));
    await t.pumpAndSettle();
    expect(find.text('Xuất dữ liệu'), findsNothing);
  });

  testWidgets('kiểm lại sau 30 phút ở nền và mỗi 6 giờ', (t) async {
    var luc = gio;
    final n = NguonGia(() async => khongMoi);
    final g = cong(k, n);
    await t.pumpWidget(app(g, now: () => luc));
    await cho(t, g);
    Future<void> nen(Duration d) async {
      for (final s in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        t.binding.handleAppLifecycleStateChanged(s);
      }
      luc = luc.add(d);
      for (final s in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        t.binding.handleAppLifecycleStateChanged(s);
      }
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await t.pump();
    }

    final dau = n.luot;
    await nen(const Duration(minutes: 29));
    expect(n.luot, dau);
    await nen(const Duration(minutes: 30));
    expect(n.luot, dau + 1);
    await t.pump(TsuUpdateGateView.recheckEvery);
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    expect(n.luot, dau + 2);
  });

  testWidgets('màn hẹp và chữ to gấp đôi không tràn', (t) async {
    t.view.physicalSize = const Size(320, 480);
    t.view.devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    final g = cong(k, NguonGia(() async => coMoi));
    await t.pumpWidget(app(g, logo: const FlutterLogo()));
    await cho(t, g);
    expect(t.takeException(), isNull);
    await t.ensureVisible(find.text('Cập nhật ngay'));
    await t.pumpAndSettle();
    expect(find.text('Cập nhật ngay').hitTestable(), findsOneWidget);
  });
}
