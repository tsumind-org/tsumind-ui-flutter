import 'package:flutter_test/flutter_test.dart';
import 'package:tsumind_ui/tsumind_ui.dart';

void main() {
  test(
    'removeLegacyLocalKeys xoá khoá của tính năng đã bỏ, giữ khoá khác',
    () async {
      final store = InMemoryKeyValueStore({
        'tsu.entitlements.jws': 'x',
        'tsu.entitlements.jwks': 'x',
        'tsu.installation_id': 'x',
        'tsu.pro_notice.last_shown': 'x',
        'tsu.signin_reminder.next_at': 'x',
        'tsu.signin_reminder.dismiss_count': 'x',
        TsuLicenseStore.storageKey: '[]',
      });
      await removeLegacyLocalKeys(store);
      await removeLegacyLocalKeys(store); // gọi lại vô hại
      expect(store.snapshot.keys, [TsuLicenseStore.storageKey]);
    },
  );
}
