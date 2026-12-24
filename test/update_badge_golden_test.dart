// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tsumind_ui/tsumind_ui.dart';

/// Sinh lại: `flutter test --update-goldens test/update_badge_golden_test.dart` (Linux, Flutter ghim trong CI).
void main() {
  for (final b in Brightness.values) {
    final name = b == Brightness.light ? 'sang' : 'toi';

    testWidgets('huy hiệu bản cũ - $name', (tester) async {
      tester.view.physicalSize = const Size(360, 300);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const key = ValueKey('man');
      Widget badge(int k, double size) => TsuUpdateBadge(
        soBanCham: k,
        size: size,
        child: const DecoratedBox(
          decoration: BoxDecoration(
            color: Color(0xFF4F46E5),
            borderRadius: BorderRadius.all(Radius.circular(8)),
          ),
        ),
      );
      Widget row(bool highContrast) => Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(highContrast: highContrast),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [badge(1, 24), badge(2, 48), badge(1, 96), badge(2, 96)],
          ),
        ),
      );
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(brightness: b),
            home: Scaffold(
              body: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [row(false), row(true)],
              ),
            ),
          ),
        ),
      );
      await tester.runAsync(() async {
        for (final e in find.byType(Image).evaluate()) {
          await precacheImage((e.widget as Image).image, e);
        }
      });
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(key),
        matchesGoldenFile('goldens/huy_hieu_ban_cu_$name.png'),
      );
    });
  }
}
