import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';
import 'package:flutter_test/flutter_test.dart' show fail;
import 'package:tsumind_ui/tsumind_ui.dart' show InMemoryKeyValueStore;
import 'package:tsumind_update_gate/tsumind_update_gate.dart';

const kid = 'khoa-thu';
final gio = DateTime.utc(2026, 12, 25, 8);

String b64(List<int> b) => base64Url.encode(b).replaceAll('=', '');

class NguoiKy {
  NguoiKy._(this._cap, this.keys);

  static Future<NguoiKy> tao() async {
    final cap = await DartEd25519().newKeyPair();
    final cong = await cap.extractPublicKey();
    return NguoiKy._(cap, {kid: b64(cong.bytes)});
  }

  final SimpleKeyPair _cap;
  final Map<String, String> keys;

  Future<TsuSignedManifest> ky(
    Map<String, Object?> m, {
    Map<String, Object?> header = const {'alg': 'EdDSA', 'kid': kid},
  }) async {
    final p = Uint8List.fromList(utf8.encode(jsonEncode(m)));
    final h = b64(utf8.encode(jsonEncode(header)));
    final s = await DartEd25519().sign(
      ascii.encode('$h.${b64(p)}'),
      keyPair: _cap,
    );
    return (payload: p, signature: '$h..${b64(s.bytes)}');
  }
}

/// Bản kê có một sản phẩm `app` với các kênh cho trước.
Map<String, Object?> banKe(
  Map<String, Object?> kenh, {
  DateTime? luc,
  Duration han = const Duration(days: 7),
}) {
  final t = luc ?? gio.subtract(const Duration(hours: 1));
  return {
    'v': 1,
    'issued_at': t.millisecondsSinceEpoch ~/ 1000,
    'expires_at': t.add(han).millisecondsSinceEpoch ~/ 1000,
    'products': {
      'app': {'channels': kenh},
    },
  };
}

class NguonGia implements TsuManifestSource {
  NguonGia(this.tra);
  Future<TsuSignedManifest> Function() tra;
  int luot = 0;
  @override
  Future<TsuSignedManifest> fetch() {
    luot++;
    return tra();
  }
}

TsuUpdateGate cong(
  NguoiKy k,
  TsuManifestSource nguon, {
  InMemoryKeyValueStore? kho,
  String version = '26.12.2401',
  String channel = 'github',
  String platform = 'windows',
  DateTime? luc,
  String officialCerts = '',
  TsuSignerReader? readSigners,
}) => TsuUpdateGate(
  product: 'app',
  channel: channel,
  platform: platform,
  version: version,
  store: kho ?? InMemoryKeyValueStore(),
  source: nguon,
  keys: k.keys,
  now: () => luc ?? gio,
  officialCerts: officialCerts,
  readSigners: readSigners ?? () async => fail('không được đọc chữ ký'),
);
