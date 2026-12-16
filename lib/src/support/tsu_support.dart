import 'package:flutter/material.dart';

import '../external/tsu_open_external.dart';

/// Lối vào "Đồng hành" (PRODUCT_POLICY 3.7, mẫu `UNG_HO_VA_MO_NGOAI_APP.md` mục 1-2).
abstract final class TsuSupport {
  /// `false` ở bản dựng `--dart-define=TSU_KENH=play` hoặc `appstore`: cửa hàng không cho có nút này.
  ///
  /// Là hằng lúc biên dịch: app bọc mục Cài đặt bằng `if (TsuSupport.enabled)` thì nút và chuỗi bị bỏ khỏi bản dựng.
  static const enabled = !_storeBuild;

  static const _storeBuild =
      String.fromEnvironment('TSU_KENH') == 'play' ||
      String.fromEnvironment('TSU_KENH') == 'appstore';

  static final _slug = RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$');

  /// Trang đồng hành của sản phẩm [slug]; không kèm tham số nào khác.
  static String pageUrl(String slug) {
    if (!_slug.hasMatch(slug)) {
      throw ArgumentError.value(slug, 'slug', 'không phải mã sản phẩm');
    }
    return 'https://tsumind.com/ung-ho?app=$slug';
  }
}

/// Nút "Đồng hành", chỉ đặt ở Cài đặt và màn Giới thiệu. Bản dựng cửa hàng ([TsuSupport.enabled] sai) không vẽ gì.
class TsuSupportButton extends StatelessWidget {
  const TsuSupportButton({
    super.key,
    required this.ten,
    required this.slug,
    this.launcher,
  });

  /// Tên sản phẩm hiển thị, vd. `TsuFiles`.
  final String ten;

  /// Mã sản phẩm trong `tokens/products/<id>.json`.
  final String slug;

  /// Thay cách mở URL (test).
  final TsuLaunchUrl? launcher;

  @override
  Widget build(BuildContext context) {
    if (!TsuSupport.enabled) return const SizedBox.shrink();
    return TextButton.icon(
      style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
      icon: const Icon(Icons.local_cafe_outlined),
      label: const Text('Đồng hành'),
      onPressed: () => TsuSupportDialog.show(
        context,
        ten: ten,
        slug: slug,
        launcher: launcher,
      ),
    );
  }
}

/// Modal "Mời tác giả ly cà phê", chữ nguyên văn mẫu mục 2.
class TsuSupportDialog extends StatelessWidget {
  const TsuSupportDialog({super.key, required this.ten});

  /// Tên sản phẩm hiển thị.
  final String ten;

  /// Hiện modal; bấm nút chính thì qua tiếp modal xác nhận ([showTsuOpenExternal]).
  ///
  /// Trả `true` khi trang đồng hành đã được mở. Bản dựng cửa hàng: không làm gì.
  static Future<bool> show(
    BuildContext context, {
    required String ten,
    required String slug,
    TsuLaunchUrl? launcher,
  }) async {
    if (!TsuSupport.enabled) return false;
    final url = TsuSupport.pageUrl(slug);
    final go = await showDialog<bool>(
      context: context,
      builder: (_) => TsuSupportDialog(ten: ten),
    );
    if (go != true || !context.mounted) return false;
    const dich = 'trang đồng hành';
    return launcher == null
        ? showTsuOpenExternal(context, url, ten: ten, dich: dich)
        : showTsuOpenExternal(
            context,
            url,
            ten: ten,
            dich: dich,
            launcher: launcher,
          );
  }

  @override
  Widget build(BuildContext context) {
    const target = Size(48, 48);
    return AlertDialog(
      scrollable: true,
      icon: const Icon(Icons.local_cafe_outlined),
      title: const Text('Mời tác giả ly cà phê'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text(
            '$ten miễn phí và không quảng cáo. Nếu $ten giúp bạn tiết kiệm thời gian, hãy mời tác giả một ly cà phê '
            'để có thêm động lực duy trì và phát triển $ten.',
          ),
          const Text(
            'Đồng hành là tự nguyện và không mở khoá gì thêm: mọi tính năng vẫn miễn phí cho tất cả mọi người.',
          ),
          const Text('Kênh đồng hành chỉ được công bố tại tsumind.com.'),
        ],
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(minimumSize: target),
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Đóng'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: target),
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Mở trang đồng hành'),
        ),
      ],
    );
  }
}
