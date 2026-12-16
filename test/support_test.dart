import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tsumind_ui/tsumind_ui.dart';

/// Chạy hai lần trong CI: mặc định và `--dart-define=TSU_KENH=play` (mẫu mục 3 điểm 9e).
void main() {
  Future<List<Uri>> pumpButton(WidgetTester tester) async {
    final opened = <Uri>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TsuSupportButton(
            ten: 'TsuFiles',
            slug: 'tsufiles',
            launcher: (u) async {
              opened.add(u);
              return true;
            },
          ),
        ),
      ),
    );
    return opened;
  }

  if (!TsuSupport.enabled) {
    testWidgets('bản dựng cửa hàng không có nút Đồng hành', (tester) async {
      await pumpButton(tester);
      expect(find.text('Đồng hành'), findsNothing);
      expect(find.byIcon(Icons.local_cafe_outlined), findsNothing);
    });
    return;
  }

  testWidgets('modal nguyên văn, hai lớp xác nhận, mở đúng URL', (
    tester,
  ) async {
    final opened = await pumpButton(tester);
    await tester.tap(find.text('Đồng hành'));
    await tester.pumpAndSettle();
    for (final s in [
      'Mời tác giả ly cà phê',
      'TsuFiles miễn phí và không quảng cáo. Nếu TsuFiles giúp bạn tiết kiệm thời gian, hãy mời tác giả một ly cà phê '
          'để có thêm động lực duy trì và phát triển TsuFiles.',
      'Đồng hành là tự nguyện và không mở khoá gì thêm: mọi tính năng vẫn miễn phí cho tất cả mọi người.',
      'Kênh đồng hành chỉ được công bố tại tsumind.com.',
      'Đóng',
    ]) {
      expect(find.text(s), findsOneWidget, reason: s);
    }
    expect(find.textContaining('Ủng hộ'), findsNothing);
    expect(find.textContaining('ủng hộ'), findsNothing);

    await tester.tap(find.text('Mở trang đồng hành'));
    await tester.pumpAndSettle();
    expect(find.text('Mở trang đồng hành trên tsumind.com?'), findsOneWidget);
    expect(opened, isEmpty);

    await tester.tap(find.text('Mở trang đồng hành'));
    await tester.pumpAndSettle();
    expect(opened, [Uri.parse('https://tsumind.com/ung-ho?app=tsufiles')]);
  });

  testWidgets('Đóng: không sang modal xác nhận', (tester) async {
    final opened = await pumpButton(tester);
    await tester.tap(find.text('Đồng hành'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đóng'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(opened, isEmpty);
  });

  test('mẫu chữ khớp bộ quy ước đã đồng bộ', () {
    final doc = File('.standards/docs/templates/UNG_HO_VA_MO_NGOAI_APP.md')
        .readAsStringSync();
    for (final s in [
      '| Tiêu đề | Mời tác giả ly cà phê |',
      '| Thân, đoạn 2 | Đồng hành là tự nguyện và không mở khoá gì thêm: mọi tính năng vẫn miễn phí cho tất cả mọi người. |',
      '| Thân, đoạn 3 | Kênh đồng hành chỉ được công bố tại tsumind.com. |',
      '| Nút chính | Mở trang đồng hành |',
    ]) {
      expect(doc, contains(s));
    }
  });

  test('slug lạ bị từ chối', () {
    expect(() => TsuSupport.pageUrl('a&b=1'), throwsArgumentError);
  });
}
