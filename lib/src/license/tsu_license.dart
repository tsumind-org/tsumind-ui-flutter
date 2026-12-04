import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart'
    show KeyPairType, Signature, SimplePublicKey;
import 'package:cryptography/dart.dart' show DartEd25519, DartSha512;

import '../entitlements/base64url.dart';

/// Loại giấy phép (`kind`).
enum TsuLicenseKind { pro, donor }

/// Nội dung `.tsulic` đã kiểm chữ ký, `product` và danh sách thu hồi.
class TsuLicense {
  const TsuLicense({
    required this.id,
    required this.kind,
    required this.product,
    required this.issuedAt,
    required this.proUntil,
  });

  /// `lic_id`: 128 bit ngẫu nhiên, base64url không đệm (22 ký tự).
  final String id;
  final TsuLicenseKind kind;

  /// Mã sản phẩm hoặc `*` (mọi sản phẩm).
  final String product;
  final DateTime issuedAt;

  /// `null` khi `pro_until` = 0.
  final DateTime? proUntil;

  /// Giấy phép Pro còn hạn. Giấy phép hết hạn vẫn được [TsuLicenseVerifier]
  /// trả về (để nhắc gia hạn) ⇒ app `MUST` hỏi hàm này trước khi mở Pro.
  bool isProActive(DateTime now) =>
      kind == TsuLicenseKind.pro &&
      proUntil != null &&
      proUntil!.isAfter(now.toUtc());
}

/// Lý do `.tsulic` bị từ chối. Mọi lỗi đều dẫn tới trạng thái miễn phí.
enum TsuLicenseError {
  malformed,
  unknownKey,
  badSignature,
  unsupportedVersion,
  invalidPayload,
  wrongProduct,
  revoked,
}

class TsuLicenseException implements Exception {
  const TsuLicenseException(this.error, [this.detail]);

  final TsuLicenseError error;
  final String? detail;

  @override
  String toString() =>
      'TsuLicenseException(${error.name}${detail == null ? '' : ': $detail'})';
}

/// Kiểm giấy phép ngoại tuyến `.tsulic` (PRODUCT_POLICY 7.4, ADR-0002).
///
/// `base64url(payload).base64url(sig).kid`; chữ ký Ed25519 tính trên byte của
/// `payload` (JSON chuẩn hoá), KHÔNG phải trên chuỗi base64url - cách tính này
/// TẠM THỜI, chờ phiếu HD-0008; chưa phát hành. Không dùng mạng.
class TsuLicenseVerifier {
  /// [publicKeys]: `kid` (`tsu-lic-<năm>`) → khoá công khai Ed25519 32 byte, app
  /// ghim lúc dựng. Khoá sai độ dài hoặc bậc nhỏ (kể cả 32 byte 0 giữ chỗ - ai
  /// cũng giả được chữ ký) ⇒ [ArgumentError].
  TsuLicenseVerifier({
    required this.product,
    required Map<String, List<int>> publicKeys,
  }) : _keys = {
         for (final e in publicKeys.entries) e.key: _checkedKey(e.key, e.value),
       } {
    if (!_productPattern.hasMatch(product)) {
      throw ArgumentError.value(product, 'product');
    }
  }

  /// Chuỗi dài hơn bị từ chối trước khi giải mã (giấy phép thật < 350 ký tự).
  static const maxLength = 1024;

  static final _productPattern = RegExp(r'^[a-z0-9][a-z0-9._-]{0,63}$');
  static final _kidPattern = RegExp(r'^tsu-lic-[0-9]{4}$');
  static const _fields = {
    'v', 'product', 'kind', 'pro_until', 'issued_at', 'lic_id', //
  };

  /// 31/12/9999 23:59:59 UTC.
  static const _maxSeconds = 253402300799;

  /// Mã sản phẩm của app.
  final String product;
  final Map<String, SimplePublicKey> _keys;

  // SHA-512 thuần Dart: kết quả như nhau ở mọi nền tảng.
  final _ed25519 = DartEd25519(sha512: const DartSha512());

  /// Ném [TsuLicenseException] khi không nhận. [revokedIds] là `revoked_lic`
  /// trong bản kê phiên bản ĐÃ kiểm chữ ký mà app lưu gần nhất.
  Future<TsuLicense> verify(
    String text, {
    Set<String> revokedIds = const {},
  }) async {
    if (text.length > maxLength) _fail(TsuLicenseError.malformed, 'độ dài');
    final parts = text.trim().split('.');
    if (parts.length != 3) _fail(TsuLicenseError.malformed, '3 phần');
    final payload = tryDecodeBase64Url(parts[0]);
    final sig = tryDecodeBase64Url(parts[1]);
    if (payload == null || sig == null) {
      _fail(TsuLicenseError.malformed, 'base64url');
    }
    final key = _keys[parts[2]];
    if (key == null) _fail(TsuLicenseError.unknownKey);
    if (sig.length != 64 ||
        !await _ed25519.verify(
          payload,
          signature: Signature(sig, publicKey: key),
        )) {
      _fail(TsuLicenseError.badSignature);
    }

    final license = _parse(payload);
    if (license.product != '*' && license.product != product) {
      _fail(TsuLicenseError.wrongProduct);
    }
    if (revokedIds.contains(license.id)) _fail(TsuLicenseError.revoked);
    return license;
  }

  static TsuLicense _parse(Uint8List bytes) {
    final Object? json;
    final String source;
    try {
      source = utf8.decode(bytes);
      json = jsonDecode(source);
    } on FormatException {
      _fail(TsuLicenseError.invalidPayload, 'JSON');
    }
    if (json is! Map<String, Object?>) {
      _fail(TsuLicenseError.invalidPayload, 'không phải object');
    }
    if (json['v'] != 1) _fail(TsuLicenseError.unsupportedVersion);
    if (json.length != _fields.length || !json.keys.every(_fields.contains)) {
      _fail(TsuLicenseError.invalidPayload, 'trường');
    }
    // Dạng chuẩn hoá duy nhất ⇒ loại khoá trùng, khoảng trắng, số viết khác.
    final sorted = {for (final k in json.keys.toList()..sort()) k: json[k]};
    if (jsonEncode(sorted) != source) {
      _fail(TsuLicenseError.invalidPayload, 'chưa chuẩn hoá');
    }

    final kind = switch (json['kind']) {
      'pro' => TsuLicenseKind.pro,
      'donor' => TsuLicenseKind.donor,
      _ => _fail(TsuLicenseError.invalidPayload, 'kind'),
    };
    final product = json['product'];
    if (product is! String ||
        (product != '*' && !_productPattern.hasMatch(product))) {
      _fail(TsuLicenseError.invalidPayload, 'product');
    }
    final id = json['lic_id'];
    if (id is! String ||
        id.length != 22 ||
        tryDecodeBase64Url(id)?.length != 16) {
      _fail(TsuLicenseError.invalidPayload, 'lic_id');
    }
    final proUntil = _seconds(json['pro_until'], 'pro_until');
    return TsuLicense(
      id: id,
      kind: kind,
      product: product,
      issuedAt: _time(_seconds(json['issued_at'], 'issued_at')),
      proUntil: proUntil == 0 ? null : _time(proUntil),
    );
  }

  static int _seconds(Object? raw, String name) {
    if (raw is! int || raw < 0 || raw > _maxSeconds) {
      _fail(TsuLicenseError.invalidPayload, name);
    }
    return raw;
  }

  static DateTime _time(int s) =>
      DateTime.fromMillisecondsSinceEpoch(s * 1000, isUtc: true);

  static SimplePublicKey _checkedKey(String kid, List<int> bytes) {
    if (!_kidPattern.hasMatch(kid)) throw ArgumentError.value(kid, 'kid');
    if (bytes.length != 32 || _smallOrder.contains(_yHex(bytes))) {
      throw ArgumentError('Khoá công khai $kid không hợp lệ');
    }
    return SimplePublicKey(List.of(bytes), type: KeyPairType.ed25519);
  }

  /// Toạ độ y dạng hex, bỏ bit dấu của x.
  static String _yHex(List<int> b) => [
    for (var i = 0; i < 32; i++)
      (i == 31 ? b[i] & 0x7f : b[i]).toRadixString(16).padLeft(2, '0'),
  ].join();

  /// Mọi cách mã hoá y của điểm bậc ≤ 8 trên edwards25519.
  static final _smallOrder = {
    '00' * 32,
    '01${'00' * 31}',
    '26e8958fc2b227b045c3f489f2ef98f0d5dfac05d3c63339b13802886d53fc05',
    'c7176a703d4dd84fba3c0b760d10670f2a2053fa2c39ccc64ec7fd7792ac037a',
    'ec${'ff' * 30}7f',
    'ed${'ff' * 30}7f',
    'ee${'ff' * 30}7f',
  };

  static Never _fail(TsuLicenseError e, [String? detail]) =>
      throw TsuLicenseException(e, detail);
}
