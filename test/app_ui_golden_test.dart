@Tags(['golden'])
library;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tsumind_ui/tsumind_ui.dart';

/// Golden chuẩn giao diện app (HD-0138): HAI sản phẩm (màu chính của `lotus` và `sounddb`, lấy từ
/// `.standards/tokens/products/*.json`) x Sáng/Tối. Hai app chỉ khác màu chính; bố cục, bo góc, bóng, kính giống hệt.
/// Sinh lại: `flutter test --update-goldens test/app_ui_golden_test.dart` (Linux, đúng Flutter ghim), soát ảnh trước khi commit.
const _products = {
  'lotus': (Color(0xFFA03BB6), Color(0xFFE47DFB)),
  'sounddb': (Color(0xFF4B7403), Color(0xFF7DB530)),
};

Widget _app(Brightness b, Color primary) {
  final scheme = ColorScheme.fromSeed(seedColor: primary, brightness: b);
  final colors = TsuAppColors.fromPrimary(primary, b);
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: scheme.copyWith(surface: colors.surface),
      scaffoldBackgroundColor: b == Brightness.light
          ? const Color(0xFFEEF1F5)
          : const Color(0xFF0A0A0A),
      fontFamily: 'Roboto',
      extensions: [TsuAppUiTheme(colors: colors)],
    ),
    home: Builder(
      builder: (context) => Scaffold(
        extendBodyBehindAppBar: true,
        appBar: TsuAppBar(
          title: const Text('Tên sản phẩm'),
          actions: [
            TsuPopupMenuButton<int>(
              itemBuilder: (_) => const [
                PopupMenuItem(value: 1, child: Text('Cài đặt')),
              ],
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 80, 16, 16),
          children: [
            TsuCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sổ thu chi tháng 12',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  const Text('Thẻ nền đặc, viền 1px, bóng nhẹ.'),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      TsuButton(
                        onPressed: () {},
                        child: const Text('Thêm mới'),
                      ),
                      TsuButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.file_download_outlined),
                        label: const Text('Nhập Excel'),
                        variant: TsuButtonVariant.secondary,
                      ),
                      TsuButton(
                        onPressed: () {},
                        variant: TsuButtonVariant.danger,
                        child: const Text('Xoá'),
                      ),
                      const TsuButton(onPressed: null, child: Text('Vô hiệu')),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TsuDropdown<String>(
                    value: 'a',
                    isExpanded: true,
                    onChanged: (_) {},
                    items: const [
                      DropdownMenuItem(value: 'a', child: Text('Tháng này')),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TsuButton(
              expand: true,
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => TsuDialog(
                  title: const Text('Xoá khoản chi?'),
                  content: const Text(
                    'Khoản chi sẽ bị xoá khỏi sổ. Không hoàn tác được.',
                  ),
                  actions: [
                    TsuButton(
                      variant: TsuButtonVariant.secondary,
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Huỷ'),
                    ),
                    TsuButton(
                      variant: TsuButtonVariant.danger,
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Xoá'),
                    ),
                  ],
                ),
              ),
              child: const Text('Mở hộp thoại'),
            ),
          ],
        ),
      ),
    ),
  );
}

void main() {
  for (final MapEntry(key: id, value: (light, dark)) in _products.entries) {
    for (final b in Brightness.values) {
      final name = '${id}_${b == Brightness.light ? 'sang' : 'toi'}';
      testWidgets('Chuẩn giao diện app - $name', (tester) async {
        tester.view.physicalSize = const Size(400, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        const key = ValueKey('man');
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: _app(b, b == Brightness.light ? light : dark),
          ),
        );
        await tester.pumpAndSettle();
        await expectLater(
          find.byKey(key),
          matchesGoldenFile('goldens/app_ui_$name.png'),
        );
        await tester.tap(find.text('Mở hộp thoại'));
        await tester.pumpAndSettle();
        await expectLater(
          find.byKey(key),
          matchesGoldenFile('goldens/app_ui_dialog_$name.png'),
        );
      });
    }
  }
}
