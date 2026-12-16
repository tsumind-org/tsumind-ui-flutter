/// Kho khoá-giá trị cục bộ để dọn dữ liệu của các tính năng đã bỏ.
///
/// App tự nối vào kho cài đặt của mình (ví dụ `shared_preferences`) - gói không
/// kéo plugin nền tảng nào để repo sản phẩm giữ toàn quyền chọn chỗ lưu.
abstract interface class TsuKeyValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

/// Kho trong bộ nhớ: cho test và cho app chưa nối kho thật.
class InMemoryKeyValueStore implements TsuKeyValueStore {
  InMemoryKeyValueStore([Map<String, String>? initial]) : _data = {...?initial};

  final Map<String, String> _data;

  /// Ảnh chụp chỉ-đọc, để test kiểm nội dung đã ghi.
  Map<String, String> get snapshot => Map.unmodifiable(_data);

  @override
  Future<String?> read(String key) async => _data[key];

  @override
  Future<void> write(String key, String value) async => _data[key] = value;

  @override
  Future<void> delete(String key) async => _data.remove(key);
}

/// Khoá của thông báo "nhiều thiết bị chưa có Pro" (PRODUCT_POLICY 7.3) - bỏ từ bộ quy ước v7.0.0.
const legacyProNoticeKey = 'tsu.pro_notice.last_shown';

/// Khoá nhịp của lời nhắc đăng nhập LG3 - bỏ từ bộ quy ước v8.0.0 (AUTH_AND_ACCOUNT 14.4.2 điểm 6).
const legacySignInReminderKeys = [
  'tsu.signin_reminder.next_at',
  'tsu.signin_reminder.dismiss_count',
];

/// Khoá của JWS quyền lợi đệm, JWKS đệm và mã cài đặt - bỏ từ bản 1.0.0 (ADR-0008: không tài khoản, không máy chủ quyền lợi).
const legacyAccountKeys = [
  'tsu.entitlements.jws',
  'tsu.entitlements.jwks',
  'tsu.installation_id',
];

/// Khoá DPoP cũ - bỏ từ bản 1.0.0 (ADR-0008).
const legacyDpopKeys = ['tsu.dpop.key'];

/// Khoá của TsuMIND Pro (giấy phép đã nhập, mốc nhắc gia hạn) - bỏ từ bản 1.0.0 (ADR-0030 bộ quy ước).
const legacyProKeys = [
  'tsu.licenses',
  'tsu.pro_expired.notified_until',
  'tsu.pro_renewal.seen_pro_until',
];

/// Xoá dữ liệu cục bộ của các tính năng đã bỏ - gọi ở lần chạy đầu của bản mới (gọi lại vô hại):
/// [legacyProNoticeKey], [legacySignInReminderKeys], [legacyAccountKeys], [legacyDpopKeys] và [legacyProKeys].
Future<void> removeLegacyLocalKeys(TsuKeyValueStore store) async {
  for (final k in [
    legacyProNoticeKey,
    ...legacySignInReminderKeys,
    ...legacyAccountKeys,
    ...legacyDpopKeys,
    ...legacyProKeys,
  ]) {
    await store.delete(k);
  }
}
