// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tsumind_ui/tsumind_ui.dart';

/// Bảng ca của mẫu `MO_NGOAI_APP.md` mục 3 điểm 9, cộng ca của riêng gói.
void main() {
  _propertyTests();
  const policy = TsuLinkPolicy(
    applicationId: 'com.tsumind.files',
    microsoftStoreId: '9NBLGGH4NNS1',
  );

  group('danh sách trắng', () {
    for (final url in [
      'https://tsumind.com/hop-tac/x?a=1',
      'HTTPS://TSUMIND.COM/',
      'https://files.tsumind.com/',
      'https://tsumind.com:443/',
      'https://tsumind.com/a%20b',
      'market://details?id=com.tsumind.files',
      'https://play.google.com/store/apps/details?id=com.tsumind.files',
      'ms-windows-store://pdp/?productid=9NBLGGH4NNS1',
      'https://apps.microsoft.com/detail/9NBLGGH4NNS1',
    ]) {
      test('qua: $url', () => expect(policy.isAllowed(url), isTrue));
    }
    for (final url in [
      'http://tsumind.com/',
      'https://tsumind.com.evil.vn/',
      'https://eviltsumind.com/',
      'https://user@tsumind.com/',
      'https://@tsumind.com/',
      'https://:@tsumind.com/',
      'https://tsumind.com:8443/',
      'https://tsumind.com:/',
      'https://tsumind.com./',
      'https://tsumind.com\\@evil.vn/',
      'https://%74sumind.com/',
      'https://a..tsumind.com/',
      'https://.tsumind.com/',
      'https://xn--x.tsumind.com/',
      'https://github.com/tsumind-org/tsufiles',
      'https://github.com/khac/tsufiles',
      'https://github.com/tsumind-orgx/a',
      'https://github.com/tsumind-org/../khac/x',
      'https://github.com.evil.vn/tsumind-org/',
      'https://play.google.com/store/apps/details?id=com.khac.app',
      'https://play.google.com/store/apps/details?id=com.tsumind.files&id=com.khac.app',
      'https://play.google.com/store/apps/details?id=com.tsumind.files#x',
      'https://play.google.com/store/x/../apps/details?id=com.tsumind.files',
      'https://play.google.com/store/apps/%2e/details?id=com.tsumind.files',
      'https://play.google.com/store/apps%2fdetails?id=com.tsumind.files',
      'https://apps.microsoft.com/detail/KHAC',
      'market://details?id=com.khac.app',
      'market://details?id=com.tsumind.files&id=com.khac.app',
      'market://search?q=x',
      'ms-windows-store://pdp/?productid=KHAC',
      'https://xn--tsumnd-x.com/',
      'https://tsumínd.com/',
      'javascript:alert(1)',
      'intent://tsumind.com/',
      'file:///',
      'data:text/html,x',
      ' https://tsumind.com/',
      'https://tsumind.com/a b',
      'https://tsumind.com/\n',
      'https://',
      '//tsumind.com/',
      '',
    ]) {
      test('trượt: $url', () => expect(policy.isAllowed(url), isFalse));
    }
    test('không khai mã cửa hàng thì mọi trang cửa hàng trượt', () {
      const none = TsuLinkPolicy();
      expect(none.isAllowed('market://details?id=null'), isFalse);
      expect(
        none.isAllowed('https://play.google.com/store/apps/details?id=null'),
        isFalse,
      );
      expect(none.isAllowed('https://apps.microsoft.com/detail/null'), isFalse);
    });
  });

  group('modal xác nhận', () {
    late List<Uri> opened;
    late Future<bool> result;

    Future<void> tapExit(WidgetTester tester, String url) async {
      opened = [];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => result = showTsuOpenExternal(
                  context,
                  url,
                  ten: 'TsuFiles',
                  dich: 'trang chủ',
                  policy: policy,
                  launcher: (u) async {
                    opened.add(u);
                    return true;
                  },
                ),
                child: const Text('ra'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('ra'));
      await tester.pumpAndSettle();
    }

    testWidgets('(a) bấm lối ra: modal hiện, chưa mở URL', (tester) async {
      await tapExit(tester, 'https://tsumind.com/');
      expect(find.text('Mở trang chủ trên tsumind.com?'), findsOneWidget);
      expect(
        find.text(
          'TsuFiles sẽ mở trình duyệt của bạn tới địa chỉ dưới đây. '
          'Bạn có thể quay lại TsuFiles bất cứ lúc nào.',
        ),
        findsOneWidget,
      );
      expect(opened, isEmpty);
    });

    testWidgets('(b) Huỷ: không mở', (tester) async {
      await tapExit(tester, 'https://tsumind.com/');
      await tester.tap(find.text('Huỷ'));
      await tester.pumpAndSettle();
      expect(await result, isFalse);
      expect(opened, isEmpty);
    });

    for (final key in [LogicalKeyboardKey.escape, LogicalKeyboardKey.enter]) {
      testWidgets('(b) ${key.keyLabel} khi focus mặc định: không mở', (
        tester,
      ) async {
        await tapExit(tester, 'https://tsumind.com/');
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsNothing);
        expect(await result, isFalse);
        expect(opened, isEmpty);
      });
    }

    testWidgets('(b) nút quay lại của hệ điều hành: không mở', (tester) async {
      await tapExit(tester, 'https://tsumind.com/');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(await result, isFalse);
      expect(opened, isEmpty);
    });

    testWidgets('(b) chạm ra ngoài modal: không mở', (tester) async {
      await tapExit(tester, 'https://tsumind.com/');
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(await result, isFalse);
      expect(opened, isEmpty);
    });

    testWidgets('(c) Mở: đúng một lần, với URL đã tuần tự hoá lại', (
      tester,
    ) async {
      await tapExit(tester, 'HTTPS://TSUMIND.COM:443/a/../b');
      await tester.tap(find.text('Mở trang chủ'));
      await tester.pumpAndSettle();
      expect(await result, isTrue);
      expect(opened.map((u) => u.toString()), ['https://tsumind.com/b']);
    });

    testWidgets('ngoài danh sách trắng: không modal, không mở', (tester) async {
      await tapExit(tester, 'https://evil.vn/');
      expect(find.byType(AlertDialog), findsNothing);
      expect(await result, isFalse);
      expect(opened, isEmpty);
    });

    testWidgets('đích cửa hàng: mô tả nêu tên cửa hàng', (tester) async {
      await tapExit(tester, 'market://details?id=com.tsumind.files');
      expect(find.text('Mở trang chủ trên Google Play?'), findsOneWidget);
      expect(find.textContaining('trình duyệt'), findsNothing);
    });
  });
}

/// Thuộc tính: với đầu vào đột biến từ các ca "Qua", mọi URL được cho qua phải ở đúng tập đích và tuần tự hoá lại vẫn qua.
void _propertyTests() {
  const policy = TsuLinkPolicy(
    applicationId: 'com.tsumind.files',
    microsoftStoreId: '9NBLGGH4NNS1',
  );
  test('đột biến (seed cố định): đã qua thì đúng đích và ổn định', () {
    final seeds = [
      'https://tsumind.com/hop-tac/x?a=1',
      'market://details?id=com.tsumind.files',
      'https://play.google.com/store/apps/details?id=com.tsumind.files',
      'ms-windows-store://pdp/?productid=9NBLGGH4NNS1',
    ];
    const junk = [
      '@',
      '%',
      '\\',
      ':',
      '..',
      '/',
      '?',
      '#',
      ' ',
      'é',
      '.',
      'xn--',
      '\n',
      '%74',
    ];
    var x = 12345;
    int next(int n) => (x = (x * 1103515245 + 12345) & 0x7fffffff) % n;
    var passed = 0;
    for (var i = 0; i < 20000; i++) {
      var s = seeds[next(seeds.length)];
      for (var k = next(3) + 1; k > 0; k--) {
        final at = next(s.length + 1);
        s = s.substring(0, at) + junk[next(junk.length)] + s.substring(at);
      }
      final u = policy.check(s);
      if (u == null) continue;
      passed++;
      final ok =
          (u.scheme == 'https' &&
              (u.host == 'tsumind.com' ||
                  u.host.endsWith('.tsumind.com') ||
                  u.host == 'play.google.com' ||
                  u.host == 'apps.microsoft.com') &&
              u.userInfo.isEmpty &&
              u.port == 443) ||
          u.scheme == 'market' ||
          u.scheme == 'ms-windows-store';
      expect(ok, isTrue, reason: s);
      expect(policy.check(u.toString()), isNotNull, reason: s);
    }
    expect(passed, greaterThan(0));
  });
  test('mã cửa hàng khai bậy không mở được gì', () {
    const bad = TsuLinkPolicy(microsoftStoreId: '..');
    expect(bad.isAllowed('https://apps.microsoft.com/detail/..'), isFalse);
  });
}
