import 'package:flutter_test/flutter_test.dart';
import 'package:tsumind_ui/tsumind_ui.dart';

void main() {
  test(
    'mặc định tsumind.com, mọi URL dựng từ domain (TM7b, issuer theo host)',
    () {
      expect(TsuMindEndpoints.domain, TsuMindEndpoints.nextDomain);
      expect(TsuMindEndpoints.oidcIssuer, 'https://tsumind.com/oidc');
      expect(
        TsuMindEndpoints.entitlements,
        'https://tsumind.com/api/me/entitlements',
      );
      // Bộ quét QR vẫn nhận tên miền cũ (QR in sẵn, máy cũ) - không phụ thuộc domain.
      expect(TsuXdLink.hosts, contains(TsuMindEndpoints.legacyDomain));
    },
  );
}
