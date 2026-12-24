// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tsumind_ui/tsumind_ui.dart';

void main() {
  group('demBanCham', () {
    const recent = ['26.12.1501', '26.12.0101', '26.11.2501'];

    test('k = 0 khi đang ở bản mới nhất hoặc mới hơn', () {
      expect(demBanCham(current: '26.12.1501', recent: recent), 0);
      expect(demBanCham(current: '26.12.1601', recent: recent), 0);
    });

    test('k = 1 và k >= 2 theo recent', () {
      expect(demBanCham(current: '26.12.0101', recent: recent), 1);
      expect(demBanCham(current: '26.11.2501', recent: recent), 2);
      expect(demBanCham(current: '26.11.0101', recent: recent), 3);
    });

    test('thiếu recent ⇒ 1 khi cũ hơn latest, không đoán số bản', () {
      expect(demBanCham(current: '26.1.0101', latest: '26.12.1501'), 1);
      expect(
        demBanCham(current: '26.1.0101', latest: '26.12.1501', recent: []),
        1,
      );
      expect(demBanCham(current: '26.12.1501', latest: '26.12.1501'), 0);
    });

    test('so theo số, không theo chuỗi; bản thử cũ hơn bản chính thức', () {
      expect(demBanCham(current: '26.9.0101', latest: '26.10.0101'), 1);
      expect(demBanCham(current: '26.12.1501-beta.2', latest: '26.12.1501'), 1);
      expect(demBanCham(current: '26.12.1501', latest: '26.12.1501-rc.1'), 0);
      expect(demBanCham(current: '26.12.1501+26121501', recent: recent), 0);
    });

    test('dữ liệu hỏng ⇒ không báo, mục trùng chỉ đếm một lần', () {
      expect(demBanCham(current: '26.1.0101'), 0);
      expect(demBanCham(current: 'dev', recent: recent), 0);
      expect(demBanCham(current: '26.1.0101', latest: 'x'), 0);
      expect(
        demBanCham(
          current: '26.1.0101',
          recent: ['26.12.0101', '26.12.101', 'rác', '9' * 40],
        ),
        1,
      );
    });
  });

  group('TsuUpdateBadge', () {
    Future<void> pump(
      WidgetTester tester,
      int k, {
      double size = 48,
      bool highContrast = false,
    }) => tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(highContrast: highContrast),
          child: Center(
            child: TsuUpdateBadge(
              soBanCham: k,
              size: size,
              child: const ColoredBox(color: Colors.blue),
            ),
          ),
        ),
      ),
    );

    String asset(WidgetTester tester) =>
        (tester.widget<Image>(find.byType(Image)).image as AssetImage).keyName;

    testWidgets('k = 0 không huy hiệu', (tester) async {
      await pump(tester, 0);
      expect(find.byType(Image), findsNothing);
      expect(find.byType(Tooltip), findsNothing);
    });

    testWidgets('k = 1 vàng, k >= 2 đỏ, kèm nhãn trợ năng', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(tester, 1);
      expect(asset(tester), endsWith('/warning-small.png'));
      expect(find.bySemanticsLabel(TsuUpdateBadge.nhanCu), findsOneWidget);

      await pump(tester, 5);
      expect(asset(tester), endsWith('/critical-small.png'));
      expect(find.bySemanticsLabel(TsuUpdateBadge.nhanRatCu), findsOneWidget);
      handle.dispose();
    });

    testWidgets('chọn bản theo cỡ và tương phản cao', (tester) async {
      await pump(tester, 1, size: 128);
      expect(asset(tester), endsWith('/warning.png'));
      expect(tester.getSize(find.byType(Image)).width, closeTo(128 * 0.42, .1));

      await pump(tester, 2, highContrast: true);
      expect(asset(tester), endsWith('/critical-hc.png'));

      await pump(tester, 2, size: 16);
      expect(tester.getSize(find.byType(Image)).width, 8);
    });

    testWidgets('mọi tệp ảnh huy hiệu có trong gói', (tester) async {
      for (final level in ['warning', 'critical']) {
        for (final variant in ['', '-small', '-hc']) {
          final data = await tester.runAsync(
            () => rootBundle.load(
              'packages/tsumind_ui/assets/update_badge/$level$variant.png',
            ),
          );
          expect(data!.lengthInBytes, greaterThan(0));
        }
      }
    });
  });
}
