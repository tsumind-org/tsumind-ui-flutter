import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tsumind_ui/tsumind_ui.dart';

/// Fuzz `TsuLinkPolicy.check` (LANGUAGE_SELECTION 5.2: mã đọc dữ liệu không tin cậy phải fuzz). Hạt giống cố định để
/// lặp lại được. Bất biến: không ném ngoại lệ; `Uri` trả về luôn nằm trong danh sách trắng.
void main() {
  const policy = TsuLinkPolicy(
    applicationId: 'com.tsumind.demo',
    microsoftStoreId: '9NTEST',
  );
  const pieces = [
    'https', 'market', 'ms-windows-store', 'http', 'intent', 'javascript', //
    '://', ':', '/', '//', '?', '#', '@', '%', '%74', '%2e', '..', '.', '-', //
    'tsumind.com', 'evil.example', 'play.google.com', 'apps.microsoft.com', //
    'xn--', ':443', ':80', ' ', '\\', '\u0000', 'é', 'id=', 'details', //
    'com.tsumind.demo', '9NTEST', '/store/apps/details', '/detail/', 'a', 'Z',
  ];

  test(
    '100 000 chuỗi ngẫu nhiên: không ném, không lọt ra ngoài danh sách trắng',
    () {
      final r = Random(20261217);
      var accepted = 0;
      for (var i = 0; i < 100000; i++) {
        final buf = StringBuffer(i.isEven ? 'https://' : '');
        for (var n = r.nextInt(10); n >= 0; n--) {
          buf.write(
            r.nextInt(8) == 0
                ? String.fromCharCode(r.nextInt(0x250))
                : pieces[r.nextInt(pieces.length)],
          );
        }
        final raw = buf.toString();
        final uri = policy.check(raw);
        if (uri == null) continue;
        accepted++;
        expect(uri.userInfo, isEmpty, reason: raw);
        switch (uri.scheme) {
          case 'https':
            expect(uri.port, 443, reason: raw);
            expect(
              uri.host == 'tsumind.com' ||
                  uri.host.endsWith('.tsumind.com') ||
                  uri.host == 'play.google.com' ||
                  uri.host == 'apps.microsoft.com',
              isTrue,
              reason: raw,
            );
          case 'market' || 'ms-windows-store':
            break;
          default:
            fail('scheme ngoài danh sách: $raw');
        }
      }
      expect(accepted, greaterThan(0));
    },
  );
}
