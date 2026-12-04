import 'package:flutter_test/flutter_test.dart';
import 'package:tsumind_ui/tsumind_ui.dart';

void main() {
  test('mặc định tsumind.com, liên kết chính sách dựng từ domain', () {
    expect(TsuMindEndpoints.domain, TsuMindEndpoints.nextDomain);
    expect(
      TsuMindEndpoints.paymentPolicy,
      'https://tsumind.com/chinh-sach-thanh-toan',
    );
    expect(TsuMindEndpoints.terms, 'https://tsumind.com/terms');
  });
}
