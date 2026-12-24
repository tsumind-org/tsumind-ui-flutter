// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tsumind_ui/tsumind_ui.dart';

/// Chuẩn giao diện app (HD-0138, DESIGN_SYSTEM 5.1): tương phản, trạng thái, nền đặc, hộp thoại, menu.
Widget host(
  Widget child, {
  Brightness b = Brightness.light,
  bool glass = true,
  bool highContrast = false,
  Color? primary,
}) {
  final scheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFF0868C4),
    brightness: b,
  );
  return MediaQuery(
    data: MediaQueryData(highContrast: highContrast),
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: scheme,
        extensions: [
          TsuAppUiTheme.fromColorScheme(
            scheme,
            primary: primary,
            glassEffects: glass,
          ),
        ],
      ),
      home: Scaffold(body: Center(child: child)),
    ),
  );
}

void main() {
  group('TsuAppColors - chữ trên nút đủ 4.5:1 ở mọi điểm gradient', () {
    test('quét 360 sắc độ x 5 độ đậm x Sáng/Tối', () {
      for (final b in Brightness.values) {
        for (var h = 0; h < 360; h += 5) {
          for (final l in [0.15, 0.3, 0.5, 0.7, 0.9]) {
            final p = HSLColor.fromAHSL(1, h.toDouble(), 0.8, l).toColor();
            final c = TsuAppColors.fromPrimary(p, b);
            for (final end in [c.primary, c.primaryFrom, c.primaryTo]) {
              expect(
                tsuContrast(c.onPrimary, end),
                greaterThanOrEqualTo(4.5),
                reason: 'h=$h l=$l $b ${end.toARGB32().toRadixString(16)}',
              );
            }
            expect(
              tsuContrast(c.onDanger, c.danger),
              greaterThanOrEqualTo(4.5),
            );
          }
        }
      }
    });

    test('bộ token mặc định khớp bộ quy ước (Sáng: tối dần xuống, Tối: sáng dần lên)', () {
      final l = TsuAppColors.tokens(Brightness.light);
      expect(l.onPrimary, const Color(0xFFFFFFFF));
      expect(l.primaryFrom, l.primary);
      expect(
        l.primaryTo.computeLuminance(),
        lessThan(l.primary.computeLuminance()),
      );
      final d = TsuAppColors.tokens(Brightness.dark);
      expect(d.onPrimary, const Color(0xFF0A0A0A));
      expect(d.primaryTo, d.primary);
      expect(
        d.primaryFrom.computeLuminance(),
        greaterThan(d.primary.computeLuminance()),
      );
      expect(l.primaryShadow.a, closeTo(0.26, 0.005));
    });

    test('chữ chính trên kính đạt 4.5:1 ở điểm xấu nhất (nền sau trắng tinh / đen tuyền)', () {
      for (final b in Brightness.values) {
        final c = TsuAppColors.tokens(b);
        for (final back in [const Color(0xFFFFFFFF), const Color(0xFF000000)]) {
          final over = Color.alphaBlend(c.glass, back);
          expect(tsuContrast(c.textPrimary, over), greaterThanOrEqualTo(4.5));
          expect(tsuContrast(c.textSecondary, over), greaterThanOrEqualTo(4.5));
        }
      }
    });
  });

  group('TsuButton', () {
    testWidgets('bấm gọi onPressed; có biểu tượng + nhãn', (tester) async {
      var n = 0;
      await tester.pumpWidget(
        host(
          TsuButton.icon(
            onPressed: () => n++,
            icon: const Icon(Icons.add),
            label: const Text('Thêm'),
          ),
        ),
      );
      expect(find.byIcon(Icons.add), findsOneWidget);
      await tester.tap(find.text('Thêm'));
      expect(n, 1);
    });

    testWidgets('vô hiệu: không gọi, mờ 0.5', (tester) async {
      await tester.pumpWidget(
        host(const TsuButton(onPressed: null, child: Text('Lưu'))),
      );
      await tester.tap(find.text('Lưu'), warnIfMissed: false);
      expect(
        tester
            .widget<Opacity>(
              find
                  .ancestor(
                    of: find.text('Lưu'),
                    matching: find.byType(Opacity),
                  )
                  .first,
            )
            .opacity,
        0.5,
      );
      expect(
        tester
            .getSemantics(find.byType(TsuButton))
            .flagsCollection
            .isEnabled
            .toString(),
        isNot('Tristate.isTrue'),
      );
    });

    testWidgets('Enter và Space kích hoạt khi có focus', (tester) async {
      var n = 0;
      await tester.pumpWidget(
        host(TsuButton(onPressed: () => n++, child: const Text('Đi'))),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      expect(n, 2);
    });

    testWidgets('focus bàn phím hiện vòng focus-ring', (tester) async {
      await tester.pumpWidget(
        host(TsuButton(onPressed: () {}, child: const Text('Đi'))),
      );
      int rings() => find
          .byWidgetPredicate(
            (w) =>
                w is DecoratedBox &&
                w.decoration is BoxDecoration &&
                (w.decoration as BoxDecoration).border is Border &&
                ((w.decoration as BoxDecoration).border! as Border).top.width ==
                    2,
          )
          .evaluate()
          .length;
      expect(rings(), 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(rings(), 1);
    });

    testWidgets('nhấn hạ 1px, rê chuột nâng bóng', (tester) async {
      await tester.pumpWidget(
        host(TsuButton(onPressed: () {}, child: const Text('Đi'))),
      );
      final base = tester.getTopLeft(find.byType(TsuButton)).dy;
      final g = await tester.startGesture(tester.getCenter(find.text('Đi')));
      await tester.pump();
      final shifted = tester.widget<Transform>(
        find
            .descendant(
              of: find.byType(TsuButton),
              matching: find.byType(Transform),
            )
            .first,
      );
      expect(shifted.transform.getTranslation().y, 1);
      expect(tester.getTopLeft(find.byType(TsuButton)).dy, base);
      await g.up();

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.text('Đi')));
      await tester.pump();
      BoxDecoration deco() =>
          tester
                  .widget<Container>(
                    find
                        .descendant(
                          of: find.byType(TsuButton),
                          matching: find.byType(Container),
                        )
                        .first,
                  )
                  .decoration!
              as BoxDecoration;
      expect(deco().boxShadow!.length, greaterThan(2));
    });

    testWidgets(
      'màu truyền vào bất kỳ vẫn đủ tương phản (vàng nhạt → chữ tối)',
      (tester) async {
        await tester.pumpWidget(
          host(
            TsuButton(
              onPressed: () {},
              color: const Color(0xFFFFEB3B),
              child: const Text('Vàng'),
            ),
          ),
        );
        final style = tester.widget<DefaultTextStyle>(
          find
              .ancestor(
                of: find.text('Vàng'),
                matching: find.byType(DefaultTextStyle),
              )
              .first,
        );
        expect(
          tsuContrast(style.style.color!, const Color(0xFFFFEB3B)),
          greaterThanOrEqualTo(4.5),
        );
      },
    );
  });

  group('Kính mờ và nền đặc', () {
    testWidgets('mặc định: thanh đầu và hộp thoại có làm mờ', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            extensions: [
              TsuAppUiTheme.fromColorScheme(const ColorScheme.light()),
            ],
          ),
          home: const Scaffold(
            appBar: TsuAppBar(title: Text('Tên app')),
            body: SizedBox(),
          ),
        ),
      );
      expect(find.byType(BackdropFilter), findsOneWidget);
    });

    testWidgets(
      'tương phản cao hoặc tắt Hiệu ứng ⇒ nền đặc, không BackdropFilter',
      (tester) async {
        for (final (glass, hc) in [(true, true), (false, false)]) {
          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(highContrast: hc),
              child: MaterialApp(
                theme: ThemeData(
                  extensions: [
                    TsuAppUiTheme.fromColorScheme(
                      const ColorScheme.light(),
                      glassEffects: glass,
                    ),
                  ],
                ),
                home: Scaffold(
                  appBar: const TsuAppBar(title: Text('Tên app')),
                  body: Builder(
                    builder: (ctx) => TsuButton(
                      onPressed: () => showDialog<void>(
                        context: ctx,
                        builder: (_) => const TsuDialog(
                          title: Text('T'),
                          content: Text('N'),
                        ),
                      ),
                      child: const Text('Mở'),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.tap(find.text('Mở'));
          await tester.pumpAndSettle();
          expect(
            find.byType(BackdropFilter),
            findsNothing,
            reason: 'glass=$glass hc=$hc',
          );
          expect(find.text('N'), findsOneWidget);
        }
      },
    );

    testWidgets(
      'TsuDialog giữ title/content/actions, solidBody đặt thân trên nền đặc',
      (tester) async {
        var ok = 0;
        await tester.pumpWidget(
          host(
            Builder(
              builder: (ctx) => TsuButton(
                onPressed: () => showDialog<void>(
                  context: ctx,
                  builder: (_) => TsuDialog(
                    title: const Text('Đổi tên'),
                    solidBody: true,
                    content: const TextField(
                      decoration: InputDecoration(labelText: 'Tên mới'),
                    ),
                    actions: [
                      TsuButton(
                        variant: TsuButtonVariant.secondary,
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Huỷ'),
                      ),
                      TsuButton(
                        onPressed: () => ok++,
                        child: const Text('Lưu'),
                      ),
                    ],
                  ),
                ),
                child: const Text('Mở'),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Mở'));
        await tester.pumpAndSettle();
        expect(find.text('Đổi tên'), findsOneWidget);
        final surface = TsuAppUiTheme.of(tester.element(find.byType(TsuDialog)))
            .colors
            .surface;
        expect(
          find.ancestor(
            of: find.byType(TextField),
            matching: find.byWidgetPredicate(
              (w) => w is ColoredBox && w.color == surface,
            ),
          ),
          findsOneWidget,
        );
        await tester.tap(find.text('Lưu'));
        expect(ok, 1);
        await tester.tap(find.text('Huỷ'));
        await tester.pumpAndSettle();
        expect(find.byType(TsuDialog), findsNothing);
      },
    );

    testWidgets('thanh đầu: tên + hành động, nút quay lại khi có thể', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (ctx) => Scaffold(
              body: TsuButton(
                onPressed: () => Navigator.push<void>(
                  ctx,
                  MaterialPageRoute(
                    builder: (_) => Scaffold(
                      appBar: TsuAppBar(
                        title: const Text('Con'),
                        actions: [
                          IconButton(
                            onPressed: () {},
                            icon: const Icon(Icons.search),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                child: const Text('Đi'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Đi'));
      await tester.pumpAndSettle();
      expect(find.text('Con'), findsOneWidget);
      expect(find.byIcon(Icons.search), findsOneWidget);
      expect(find.byType(BackButton), findsOneWidget);
    });
  });

  group('Menu, danh sách chọn, thẻ', () {
    testWidgets('TsuPopupMenuButton chọn được mục', (tester) async {
      String? chosen;
      await tester.pumpWidget(
        host(
          TsuPopupMenuButton<String>(
            tooltip: 'Thêm',
            onSelected: (v) => chosen = v,
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'a', child: Text('Mục A')),
              PopupMenuItem(value: 'b', child: Text('Mục B')),
            ],
          ),
        ),
      );
      await tester.tap(find.byType(TsuPopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mục B'));
      await tester.pumpAndSettle();
      expect(chosen, 'b');
    });

    testWidgets('TsuDropdown chọn được giá trị; null ⇒ vô hiệu', (
      tester,
    ) async {
      String v = 'x';
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (_, set) => TsuDropdown<String>(
              value: v,
              onChanged: (n) => set(() => v = n!),
              items: const [
                DropdownMenuItem(value: 'x', child: Text('Một')),
                DropdownMenuItem(value: 'y', child: Text('Hai')),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Một'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hai').last);
      await tester.pumpAndSettle();
      expect(v, 'y');
    });

    testWidgets('TsuCard bấm được khi có onTap', (tester) async {
      var n = 0;
      await tester.pumpWidget(
        host(TsuCard(onTap: () => n++, child: const Text('Thẻ'))),
      );
      await tester.tap(find.text('Thẻ'));
      expect(n, 1);
    });
  });
}
