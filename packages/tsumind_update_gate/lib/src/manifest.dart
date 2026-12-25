import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart' show DartEd25519;

import 'app_version.dart';

/// Khoá công khai ký bản kê, ghim lúc dựng (`kid` → khoá Ed25519 dạng base64url).
const tsuVersionKeys = {
  'tsu-versions-2026b': '6WL-wocmhJK_ULIwy9UUcedAKT5jJZ3tEIliytVk4q0',
};

/// Bản kê hỏng, sai chữ ký hoặc hết hạn. App bỏ qua bản kê đó, không khoá vì nó.
class TsuManifestException implements Exception {
  const TsuManifestException(this.message);
  final String message;
  @override
  String toString() => 'TsuManifestException: $message';
}

/// Bản kê đã qua kiểm chữ ký và hạn dùng.
class TsuVersionManifest {
  const TsuVersionManifest._(this.issuedAt, this._products);

  static const maxBytes = 256 * 1024;
  static const _maxLifetime = Duration(days: 7);
  static const _clockSkew = Duration(hours: 1);

  final DateTime issuedAt;
  final Map<String, Object?> _products;

  /// Kiểm chữ ký TRƯỚC khi đọc nội dung (APP_INTEGRITY 2.1). Ném [TsuManifestException] khi có gì sai.
  static Future<TsuVersionManifest> verify(
    Uint8List payload,
    String signature, {
    required DateTime now,
    Map<String, String> keys = tsuVersionKeys,
  }) async {
    if (payload.length > maxBytes) {
      throw const TsuManifestException('bản kê quá lớn');
    }
    final parts = signature.trim().split('.');
    if (signature.length > 1024 || parts.length != 3 || parts[1].isNotEmpty) {
      throw const TsuManifestException('chữ ký sai khuôn');
    }
    final header = _object(_json(_b64(parts[0])));
    final key = keys[header['kid']];
    if (header.length != 2 || header['alg'] != 'EdDSA' || key == null) {
      throw const TsuManifestException('khoá hoặc thuật toán lạ');
    }
    final body = base64Url.encode(payload).replaceAll('=', '');
    final sig = _b64(parts[2]);
    final dung =
        sig.length == 64 &&
        await DartEd25519().verify(
          ascii.encode('${parts[0]}.$body'),
          signature: Signature(
            sig,
            publicKey: SimplePublicKey(_b64(key), type: KeyPairType.ed25519),
          ),
        );
    if (!dung) throw const TsuManifestException('chữ ký sai');

    final m = _object(_json(payload));
    final iat = m['issued_at'], exp = m['expires_at'];
    if (m['v'] != 1 || iat is! int || exp is! int) {
      throw const TsuManifestException('định dạng không hỗ trợ');
    }
    final issued = _time(iat), expires = _time(exp);
    if (expires.difference(issued) > _maxLifetime ||
        !expires.isAfter(now) ||
        issued.isAfter(now.add(_clockSkew))) {
      throw const TsuManifestException('bản kê hết hạn hoặc sai thời gian');
    }
    return TsuVersionManifest._(issued, _object(m['products']));
  }

  /// Bản mới hơn [current] trên đúng kênh và nền tảng của app, hoặc `null`.
  ///
  /// Có `platforms.<nền tảng>` thì chỉ xét mục đó: nâng Windows không khoá Android (2.1.1). Nền tảng `paused` không có bản thử mới
  /// để cập nhật nên bỏ qua `latest_pre` của kênh.
  TsuAppVersion? newerThan(
    TsuAppVersion current, {
    required String product,
    required String channel,
    required String platform,
  }) {
    final c = _at(_at(_at(_products, product), 'channels'), channel);
    if (c == null) return null;
    final p = _at(_at(c, 'platforms'), platform);
    final ung = [
      TsuAppVersion.tryParse(_text((p ?? c)['latest'])),
      if (current.isPrerelease && p?['paused'] != true)
        TsuAppVersion.tryParse(_text((p?['latest_pre']) ?? c['latest_pre'])),
    ].nonNulls.where((v) => v.compareTo(current) > 0).toList()..sort();
    return ung.isEmpty ? null : ung.last;
  }

  /// Các bản đã phát hành trên đúng kênh và nền tảng, dùng đếm số bản chậm (2.6). Bỏ phần tử không phải chuỗi.
  List<String> recent({
    required String product,
    required String channel,
    required String platform,
  }) {
    final c = _at(_at(_at(_products, product), 'channels'), channel);
    final p = _at(_at(c, 'platforms'), platform);
    final r = p?['recent'] ?? c?['recent'];
    return r is List<Object?> ? r.whereType<String>().toList() : const [];
  }

  static Map<String, Object?>? _at(Map<String, Object?>? m, String k) {
    final v = m?[k];
    return v is Map<String, Object?> ? v : null;
  }

  static String? _text(Object? v) => v is String ? v : null;

  static DateTime _time(int s) {
    if (s < 0 || s > 4102444800) {
      throw const TsuManifestException('thời gian ngoài miền');
    }
    return DateTime.fromMillisecondsSinceEpoch(s * 1000, isUtc: true);
  }

  static Map<String, Object?> _object(Object? v) => v is Map<String, Object?>
      ? v
      : throw const TsuManifestException('không phải object');

  static Object? _json(List<int> b) {
    try {
      return jsonDecode(utf8.decode(b));
    } on FormatException {
      throw const TsuManifestException('JSON hỏng');
    }
  }

  static Uint8List _b64(String s) {
    try {
      return base64Url.decode(base64Url.normalize(s));
    } on FormatException {
      throw const TsuManifestException('base64url hỏng');
    }
  }
}
