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
  group('TsuAppColors - chữ trên nút đủ 4.5:1 ở mọi trạng thái', () {
    test('quét 360 sắc độ x 5 độ đậm x Sáng/Tối', () {
      for (final b in Brightness.values) {
        for (var h = 0; h < 360; h += 5) {
          for (final l in [0.15, 0.3, 0.5, 0.7, 0.9]) {
            final p = HSLColor.fromAHSL(1, h.toDouble(), 0.8, l).toColor();
            final c = TsuAppColors.fromPrimary(p, b);
            for (final end in [c.primary, c.primaryHover, c.primaryActive]) {
              expect(
                tsuContrast(c.onPrimary, end),
                greaterThanOrEqualTo(4.5),
                reason: 'h=$h l=$l $b ${end.toARGB32().toRadixString(16)}',
              );
            }
            for (final bg in [c.danger, c.dangerHover, c.dangerActive]) {
              expect(tsuContrast(c.onDanger, bg), greaterThanOrEqualTo(4.5));
            }
          }
        }
      }
    });

    test('bộ token mặc định: phẳng, rê chuột và nhấn đổi dần một chiều', () {
      final l = TsuAppColors.tokens(Brightness.light);
      expect(l.onPrimary, const Color(0xFFFFFFFF));
      final d = TsuAppColors.tokens(Brightness.dark);
      expect(d.onPrimary, const Color(0xFF0A0A0A));
      double lum(Color c) => c.computeLuminance();
      expect(lum(l.primaryHover), lessThan(lum(l.primary)));
      expect(lum(l.primaryActive), lessThan(lum(l.primaryHover)));
      expect(lum(d.primaryHover), greaterThan(lum(d.primary)));
      expect(lum(d.primaryActive), greaterThan(lum(d.primaryHover)));
      for (final c in [l, d]) {
        expect([c.primaryFrom, c.primaryTo], [c.primary, c.primary]);
        expect([...c.shadowSm, ...c.shadowMd, ...c.shadowLg], isEmpty);
        expect(c.glass, c.surface);
        for (final bg in [c.surface, c.surfaceHover, c.surfaceActive]) {
          expect(tsuContrast(c.textPrimary, bg), greaterThanOrEqualTo(7));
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

    testWidgets('rê chuột, nhấn đổi màu nền; nút không xê dịch, không bóng', (
      tester,
    ) async {
      // Test chạy ở nền Android (chế độ chạm); máy tính có chuột thì Flutter hiện trạng thái rê chuột.
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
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
      for (final v in TsuButtonVariant.values) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          host(
            TsuButton(variant: v, onPressed: () {}, child: const Text('Đi')),
          ),
        );
        final c = TsuAppUiTheme.of(tester.element(find.byType(TsuButton)))
            .colors;
        final (rest, hover, down) = switch (v) {
          TsuButtonVariant.primary => (
            c.primary,
            c.primaryHover,
            c.primaryActive,
          ),
          TsuButtonVariant.secondary => (
            c.surface,
            c.surfaceHover,
            c.surfaceActive,
          ),
          TsuButtonVariant.danger => (c.danger, c.dangerHover, c.dangerActive),
        };
        expect({rest, hover, down}, hasLength(3));
        final at = tester.getTopLeft(find.text('Đi'));
        expect(deco().color, rest);

        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        await mouse.moveTo(tester.getCenter(find.text('Đi')));
        await tester.pump();
        expect(deco().color, hover);
        await mouse.down(tester.getCenter(find.text('Đi')));
        await tester.pump(const Duration(milliseconds: 150));
        expect(deco().color, down);
        expect(tester.getTopLeft(find.text('Đi')), at);
        expect(deco().boxShadow, isNull);
        expect(deco().gradient, isNull);
        await mouse.up();
        await mouse.removePointer();
      }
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

  group('Bề mặt phẳng', () {
    testWidgets(
      'thanh đầu, hộp thoại nền đặc, không làm mờ, kể cả khi app cũ bật Hiệu ứng',
      (tester) async {
        for (final (glass, hc) in [
          (true, false),
          (true, true),
          (false, false),
        ]) {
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
