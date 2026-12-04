import 'dart:convert';

import '../storage/key_value_store.dart';
import 'tsu_license.dart';
import 'tsu_pro_status.dart';

/// Giữ các `.tsulic` đã nhập trên thiết bị. Không dùng mạng.
///
/// Lưu nguyên chuỗi `.tsulic` và KIỂM LẠI mỗi lần đọc, không tin bản đã lưu.
class TsuLicenseStore {
  TsuLicenseStore({required this.verifier, required this.store});

  static const storageKey = 'tsu.licenses';

  final TsuLicenseVerifier verifier;
  final TsuKeyValueStore store;

  /// Nhập giấy phép từ tệp, chuỗi dán hoặc QR. Không hợp lệ ⇒ ném
  /// [TsuLicenseException] và không lưu gì. Giấy phép đã có ⇒ không thêm lần nữa.
  Future<TsuLicense> add(String text, {required Set<String> revokedIds}) async {
    final license = await verifier.verify(text, revokedIds: revokedIds);
    final saved = await _read();
    final t = text.trim();
    if (!saved.contains(t)) {
      await store.write(storageKey, jsonEncode([...saved, t]));
    }
    return license;
  }

  /// Quyền lợi hiện có. Giấy phép hỏng, giả hoặc bị thu hồi ⇒ bỏ qua (vẫn giữ
  /// trong kho: bản app sau có thể có khoá mới).
  Future<TsuProStatus> status({required Set<String> revokedIds}) async {
    final valid = <TsuLicense>[];
    for (final text in await _read()) {
      try {
        valid.add(await verifier.verify(text, revokedIds: revokedIds));
      } on TsuLicenseException {
        continue;
      }
    }
    return TsuProStatus.fromLicenses(valid);
  }

  /// Xoá mọi giấy phép khỏi thiết bị này.
  Future<void> clear() => store.delete(storageKey);

  Future<List<String>> _read() async {
    final raw = await store.read(storageKey);
    if (raw == null) return const [];
    try {
      final json = jsonDecode(raw);
      return json is List ? json.whereType<String>().toList() : const [];
    } on FormatException {
      return const [];
    }
  }
}
