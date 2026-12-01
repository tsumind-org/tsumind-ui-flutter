import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tsumind_ui/tsumind_ui.dart';

/// Ghi lại mọi lần mở kết nối HTTP - ca 17 đòi 0 gói mạng trước khi người dùng bấm lối vào.
class _NoNetwork extends HttpOverrides {
  int attempts = 0;

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    attempts++;
    throw StateError('Không được gửi gói mạng trước khi người dùng bấm');
  }
}

const _locales = [Locale('vi'), Locale('en')];

Widget _host(Widget child, {Locale locale = const Locale('vi')}) => MaterialApp(
  locale: locale,
  supportedLocales: _locales,
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  home: Scaffold(body: ListView(children: [child])),
);

/// Mọi bề mặt N1/N2 mà gói có thể dựng.
void _expectNoPromptSurface() {
  for (final t in [
    Dialog,
    AlertDialog,
    BottomSheet,
    SnackBar,
    MaterialBanner,
    Badge,
  ]) {
    expect(find.byType(t), findsNothing, reason: '$t không được tự hiện');
  }
}

void main() {
  group('AUTH_AND_ACCOUNT 14.4.2 - mục Tài khoản thụ động', () {
    testWidgets('chưa đăng nhập: trạng thái trung tính + đúng hai loại nút '
        '(mục 2.1) + "Vì sao nên đăng nhập?" + tên miền nhận diện', (
      tester,
    ) async {
      var signIn = 0, account = 0, why = 0;
      await tester.pumpWidget(
        _host(
          TsuAccountTile(
            state: TsuAccountState.signedOut,
            onSignIn: () => signIn++,
            onOpenAccountPage: () => account++,
            onOpenWhy: () => why++,
          ),
        ),
      );
      const s = TsuAccountStrings.vi;
      expect(find.text(s.title), findsOneWidget);
      expect(find.text(s.signedOut), findsOneWidget);
      expect(find.text(s.signInWithBrowser), findsOneWidget);
      expect(find.text(s.openAccountPage), findsOneWidget);
      expect(
        find.textContaining(TsuMindEndpoints.domain, findRichText: true),
        findsOneWidget,
      );
      expect(
        TsuAccountStrings.whyUrl.toString(),
        TsuMindEndpoints.privacySignIn,
      );
      expect(TsuAccountStrings.whyUrl.fragment, 'dang-nhap');

      // 14.4.3: không ô nhập, không màn chọn lối vào/nút nhà cung cấp.
      expect(find.byType(EditableText), findsNothing);
      for (final p in ['Google', 'GitHub', 'Apple']) {
        expect(find.textContaining(p), findsNothing);
      }
      // N4: không nút tô màu, không tự lấy tiêu điểm, không huy hiệu/chấm đỏ.
      expect(find.byType(FilledButton), findsNothing);
      expect(find.byType(ElevatedButton), findsNothing);
      expect(
        FocusManager.instance.primaryFocus?.context?.widget,
        isNot(isA<ButtonStyleButton>()),
      );
      _expectNoPromptSurface();

      await tester.tap(find.text(s.signInWithBrowser));
      await tester.tap(find.text(s.openAccountPage));
      await tester.tap(find.text(s.why));
      await tester.pumpAndSettle();
      expect((signIn, account, why), (1, 1, 1));
      // Bấm chỉ gọi callback của app - gói không tự mở hộp thoại nào.
      _expectNoPromptSurface();
    });

    testWidgets('phiên ngoại tuyến hết hạn: dòng trạng thái, không hộp thoại', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          TsuAccountTile(
            state: TsuAccountState.sessionExpired,
            onSignIn: () {},
            onOpenAccountPage: () {},
            onOpenWhy: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(TsuAccountStrings.vi.sessionExpired), findsOneWidget);
      expect(find.text(TsuAccountStrings.vi.signInWithBrowser), findsOneWidget);
      _expectNoPromptSurface();
    });

    testWidgets('tiếng Anh', (tester) async {
      await tester.pumpWidget(
        _host(
          TsuAccountTile(
            state: TsuAccountState.signedOut,
            onSignIn: () {},
            onOpenAccountPage: () {},
            onOpenWhy: () {},
          ),
          locale: const Locale('en'),
        ),
      );
      expect(find.text(TsuAccountStrings.en.signedOut), findsOneWidget);
      expect(find.text(TsuAccountStrings.en.signInWithBrowser), findsOneWidget);
      expect(find.text(TsuAccountStrings.en.why), findsOneWidget);
    });

    testWidgets('đã đăng nhập: tên + email, không nút đăng nhập; đăng xuất và '
        'xoá tài khoản khi app cung cấp', (tester) async {
      var out = 0, del = 0;
      await tester.pumpWidget(
        _host(
          TsuAccountTile(
            state: TsuAccountState.signedIn,
            displayName: 'Trần Văn An',
            email: 'an@example.com',
            onSignIn: () {},
            onOpenAccountPage: () {},
            onOpenWhy: () {},
            onSignOut: () => out++,
            onDeleteAccount: () => del++,
          ),
        ),
      );
      const s = TsuAccountStrings.vi;
      expect(find.text('Trần Văn An'), findsOneWidget);
      expect(find.text('an@example.com'), findsOneWidget);
      expect(find.text(s.signInWithBrowser), findsNothing);
      expect(find.text(s.why), findsNothing);
      expect(find.text(s.openAccountPage), findsOneWidget);
      await tester.tap(find.text(s.signOut));
      await tester.tap(find.text(s.deleteAccount));
      expect((out, del), (1, 1));
      expect(find.text(s.suspended), findsNothing);
    });

    for (final (status, label) in [
      (TsuAccountStatus.suspended, TsuAccountStrings.vi.suspended),
      (TsuAccountStatus.restricted, TsuAccountStrings.vi.restricted),
    ]) {
      testWidgets('14.4.3 trạng thái do máy chủ trả: ${status.name} ⇒ nhãn + '
          'icon + lý do + khiếu nại trong mục Tài khoản', (tester) async {
        var appeal = 0;
        await tester.pumpWidget(
          _host(
            TsuAccountTile(
              state: TsuAccountState.signedIn,
              email: 'an@example.com',
              status: status,
              statusReason: 'Lý do từ máy chủ',
              onAppeal: () => appeal++,
              onSignIn: () {},
              onOpenAccountPage: () {},
              onOpenWhy: () {},
            ),
          ),
        );
        expect(find.text(label), findsOneWidget);
        expect(
          find.byIcon(
            status == TsuAccountStatus.suspended
                ? Icons.block
                : Icons.error_outline,
          ),
          findsOneWidget,
        );
        expect(find.text('Lý do từ máy chủ'), findsOneWidget);
        await tester.tap(find.text(TsuAccountStrings.vi.appeal));
        expect(appeal, 1);
        _expectNoPromptSurface();
      });
    }
  });

  group('AUTH_AND_ACCOUNT 16 ca 17 - không nhắc đăng nhập tự động', () {
    testWidgets('chưa đăng nhập, 5 phiên, đồng hồ qua 30 ngày ⇒ 0 bề mặt '
        'N1-N4, 0 gói mạng trước khi bấm; bấm ⇒ đúng một lần gọi luồng của '
        'app, không hỏi lại', (tester) async {
      final net = _NoNetwork();
      final previous = HttpOverrides.current;
      HttpOverrides.global = net;
      addTearDown(() => HttpOverrides.global = previous);
      {
        final store = InMemoryKeyValueStore();
        var signIn = 0;
        for (var session = 0; session < 5; session++) {
          await removeLegacyLocalKeys(store);
          await tester.pumpWidget(
            MaterialApp(
              key: ValueKey(session),
              locale: const Locale('vi'),
              supportedLocales: _locales,
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              home: Scaffold(
                appBar: AppBar(title: const Text('Cài đặt')),
                body: ListView(
                  children: [
                    TsuAccountTile(
                      state: TsuAccountState.signedOut,
                      onSignIn: () => signIn++,
                      onOpenAccountPage: () {},
                      onOpenWhy: () {},
                    ),
                  ],
                ),
              ),
            ),
          );
          // Mỗi phiên cách nhau 6 ngày (tổng 30 ngày), chạy hết hẹn giờ.
          await tester.pump(const Duration(days: 6));
          await tester.pumpAndSettle();
          _expectNoPromptSurface();
        }
        expect(net.attempts, 0);
        expect(signIn, 0);
        expect(store.snapshot, isEmpty);

        await tester.tap(find.text(TsuAccountStrings.vi.signInWithBrowser));
        await tester.pumpAndSettle();
        expect(signIn, 1);
        _expectNoPromptSurface();
        expect(net.attempts, 0);
      }
    });

    test('14.4.2 điểm 6: removeLegacyLocalKeys xoá tsu.signin_reminder.* và '
        'tsu.pro_notice.last_shown, giữ khoá khác', () async {
      final store = InMemoryKeyValueStore({
        'tsu.signin_reminder.next_at': '2026-11-27T08:00:00.000Z',
        'tsu.signin_reminder.dismiss_count': '2',
        'tsu.pro_notice.last_shown': '2026-11-20T00:00:00.000Z',
        'tsu.installation_id': 'giu-nguyen',
      });
      await removeLegacyLocalKeys(store);
      expect(store.snapshot, {'tsu.installation_id': 'giu-nguyen'});
      await removeLegacyLocalKeys(store); // gọi lại vô hại
      expect(store.snapshot, {'tsu.installation_id': 'giu-nguyen'});
      expect(legacySignInReminderKeys, [
        'tsu.signin_reminder.next_at',
        'tsu.signin_reminder.dismiss_count',
      ]);
    });
  });
}
