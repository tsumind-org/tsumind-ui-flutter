import 'package:flutter_test/flutter_test.dart';
import 'package:tsumind_ui/tsumind_ui.dart';

void main() {
  group('TsuXdLink.parse (CROSS_DEVICE_LOGIN T9)', () {
    const id = 'AbCdEfGhIjKlMnOpQrStUv';
    const k = 'k1234567890123456789012345678901234567890AB';

    test('nhận đúng hai dạng QR trên đúng hai tiền tố (mục 4.0)', () {
      expect(TsuXdLink.hosts, {'tsudev.com', 'tsumind.com'}); // TMNC-EXCEPTION
      for (final h in TsuXdLink.hosts) {
        expect(
          TsuXdLink.parse('https://$h/x/$id?f=k#$k')?.flow,
          TsuXdFlow.pull,
          reason: h,
        );
        expect(
          TsuXdLink.parse('https://$h/x/$id?f=d#$k')?.flow,
          TsuXdFlow.push,
          reason: h,
        );
      }
    });

    test('từ chối tên miền giả, http, cổng, userinfo, đường dẫn lạ, thiếu bí mật', () {
      for (final bad in [
        'https://${TsuMindEndpoints.domain}.evil.io/x/$id?f=k#$k',
        'https://evil.io/${TsuMindEndpoints.domain}/x/$id?f=k#$k',
        'http://${TsuMindEndpoints.domain}/x/$id?f=k#$k',
        'https://${TsuMindEndpoints.domain}:444/x/$id?f=k#$k',
        'https://a@${TsuMindEndpoints.domain}/x/$id?f=k#$k',
        'https://${TsuMindEndpoints.domain}/y/$id?f=k#$k',
        'https://${TsuMindEndpoints.domain}/x/$id?f=z#$k',
        'https://${TsuMindEndpoints.domain}/x/$id?f=k&next=https://evil.io#$k',
        'https://${TsuMindEndpoints.domain}/x/$id?f=k',
        'https://${TsuMindEndpoints.domain}/x/short?f=k#$k',
        'không phải url',
        // Danh sách đóng: không subdomain, không endsWith/contains, không host khác (T9, 4.0).
        for (final h in TsuXdLink.hosts) ...[
          'https://id.$h/x/$id?f=k#$k',
          'https://www.$h/x/$id?f=k#$k',
          'https://$h.evil.io/x/$id?f=k#$k',
          'https://evil$h/x/$id?f=k#$k',
          'https://$h:8443/x/$id?f=k#$k',
          'http://$h/x/$id?f=k#$k',
        ],
        'https://tsumind.net/x/$id?f=k#$k',
      ]) {
        expect(TsuXdLink.parse(bad), isNull, reason: bad);
      }
    });
  });
}
