import 'dart:developer' as developer;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'tsu_link_policy.dart';

/// Hàm mở URL đã kiểm ở ứng dụng ngoài. Trả `true` khi hệ điều hành nhận yêu cầu.
typedef TsuLaunchUrl = Future<bool> Function(Uri uri);

Future<bool> _launchExternal(Uri uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);

/// Lối ra ngoài app DUY NHẤT của app TsuMIND: kiểm [url] bằng [policy], hỏi người dùng bằng modal xác nhận, rồi mới mở
/// (PRODUCT_POLICY 3.9, mẫu `MO_NGOAI_APP.md` mục 3).
///
/// [ten] là tên sản phẩm hiển thị, [dich] là tên đích ("trang chủ", "trang sản phẩm"...). [url] nhận chuỗi gốc chứ không
/// nhận `Uri` vì danh sách trắng phải kiểm trước khi phân tích.
///
/// Trả `true` chỉ khi người dùng bấm "Mở" và hệ điều hành nhận yêu cầu. URL ngoài danh sách trắng: không hiện modal.
Future<bool> showTsuOpenExternal(
  BuildContext context,
  String url, {
  required String ten,
  required String dich,
  TsuLinkPolicy policy = const TsuLinkPolicy(),
  TsuLaunchUrl launcher = _launchExternal,
}) async {
  final uri = policy.check(url);
  if (uri == null) {
    developer.log(_describeRejected(url), name: 'tsumind_ui.external');
    return false;
  }
  final ok = await showDialog<bool>(
    context: context,
    builder: (_) => _OpenExternalDialog(uri: uri, ten: ten, dich: dich),
  );
  if (ok != true) return false;
  try {
    return await launcher(uri);
  } on Exception {
    return false;
  }
}

/// Chỉ scheme + host, cắt 100 ký tự: phần còn lại có thể chứa dữ liệu người dùng.
String _describeRejected(String url) {
  final uri = Uri.tryParse(url);
  final s = uri == null ? '?' : '${uri.scheme} ${uri.host}';
  final safe = s.replaceAll(RegExp(r'[^\x20-\x7e]'), '?');
  return safe.length > 100 ? safe.substring(0, 100) : safe;
}

class _OpenExternalDialog extends StatelessWidget {
  const _OpenExternalDialog({
    required this.uri,
    required this.ten,
    required this.dich,
  });

  final Uri uri;
  final String ten;
  final String dich;

  @override
  Widget build(BuildContext context) {
    final store = switch (uri.scheme) {
      'market' => 'Google Play',
      'ms-windows-store' => 'Microsoft Store',
      _ => switch (uri.host) {
        'play.google.com' => 'Google Play',
        'apps.microsoft.com' => 'Microsoft Store',
        _ => null,
      },
    };
    final mien = uri.scheme == 'https' ? uri.host : store!;
    final address = uri.toString();
    final hostAt = uri.scheme == 'https' ? address.indexOf(uri.host) : -1;
    final mono = TextStyle(
      fontFamily: 'monospace',
      fontSize: Theme.of(context).textTheme.bodySmall?.fontSize,
    );
    const target = Size(48, 48);
    return AlertDialog(
      scrollable: true,
      title: Text('Mở $dich trên $mien?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text(
            '$ten sẽ mở ${store ?? 'trình duyệt của bạn'} tới địa chỉ dưới đây. '
            'Bạn có thể quay lại $ten bất cứ lúc nào.',
          ),
          SelectableText.rich(
            hostAt < 0
                ? TextSpan(text: address)
                : TextSpan(
                    children: [
                      TextSpan(text: address.substring(0, hostAt)),
                      TextSpan(
                        text: uri.host,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TextSpan(
                        text: address.substring(hostAt + uri.host.length),
                      ),
                    ],
                  ),
            style: mono,
          ),
        ],
      ),
      actions: [
        TextButton(
          autofocus: true,
          style: TextButton.styleFrom(minimumSize: target),
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Huỷ'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: target),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text('Mở $dich'),
        ),
      ],
    );
  }
}
