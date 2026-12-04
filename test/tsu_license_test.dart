import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tsumind_ui/tsumind_ui.dart';

import 'support/jws_fixture.dart' show b64, secs, testNow;
import 'support/rfc8032_vectors.dart';

const _kid = 'tsu-lic-2026';
const _product = 'qulythuchi';
final _licId = b64(List.generate(16, (i) => i));
final _ed = DartEd25519(sha512: const DartSha512());

// Khoá GIẢ sinh từ hạt giống cố định, không liên quan khoá ký thật.
Future<SimpleKeyPair> _fakeKey(int fill) =>
    _ed.newKeyPairFromSeed(List.filled(32, fill));

Map<String, Object?> _payload([Map<String, Object?> change = const {}]) => {
  'issued_at': secs(testNow),
  'kind': 'pro',
  'lic_id': _licId,
  'pro_until': secs(testNow.add(const Duration(days: 365))),
  'product': _product,
  'v': 1,
  ...change,
};

Uint8List _hex(String s) => Uint8List.fromList([
  for (var i = 0; i < s.length; i += 2)
    int.parse(s.substring(i, i + 2), radix: 16),
]);

void main() {
  late SimpleKeyPair key;
  late TsuLicenseVerifier verifier;

  Future<String> signRaw(String json, {SimpleKeyPair? by, String kid = _kid}) =>
      _ed
          .sign(utf8.encode(json), keyPair: by ?? key)
          .then((s) => '${b64(utf8.encode(json))}.${b64(s.bytes)}.$kid');

  Future<String> sign([Map<String, Object?> change = const {}]) =>
      signRaw(jsonEncode(_payload(change)));

  Matcher rejects(TsuLicenseError e) =>
      throwsA(isA<TsuLicenseException>().having((x) => x.error, 'error', e));

  setUpAll(() async {
    key = await _fakeKey(7);
    verifier = TsuLicenseVerifier(
      product: _product,
      publicKeys: {_kid: (await key.extractPublicKey()).bytes},
    );
  });

  group('RFC 8032', () {
    for (final v in rfc8032Vectors) {
      test('vector ${v.name}; từ chối dị bản S + L', () async {
        final pk = SimplePublicKey(
          _hex(v.publicKey),
          type: KeyPairType.ed25519,
        );
        final message = _hex(v.message);
        final sig = _hex(v.signature);
        Future<bool> ok(List<int> s) =>
            _ed.verify(message, signature: Signature(s, publicKey: pk));
        expect(await ok(sig), isTrue);

        final l =
            (BigInt.one << 252) +
            BigInt.parse('27742317777372353535851937790883648493');
        var s = l;
        for (var i = 0; i < 32; i++) {
          s += BigInt.from(sig[32 + i]) << (8 * i);
        }
        final forged = Uint8List.fromList(sig);
        for (var i = 0; i < 32; i++) {
          forged[32 + i] = ((s >> (8 * i)) & BigInt.from(0xff)).toInt();
        }
        expect(await ok(forged), isFalse);
      });
    }
  });

  test('giấy phép Pro hợp lệ, kể cả có khoảng trắng hai đầu', () async {
    final lic = await verifier.verify(' ${await sign()}\n');
    expect(lic.id, _licId);
    expect(lic.kind, TsuLicenseKind.pro);
    expect(lic.issuedAt, testNow);
    expect(lic.isProActive(testNow), isTrue);
  });

  test(
    'pro_until: hết hạn đúng giây đó; vẫn đọc được để nhắc gia hạn',
    () async {
      final lic = await verifier.verify(await sign());
      final end = lic.proUntil!;
      expect(lic.isProActive(end.subtract(const Duration(seconds: 1))), isTrue);
      expect(lic.isProActive(end), isFalse);
      final none = await verifier.verify(await sign({'pro_until': 0}));
      expect(none.proUntil, isNull);
      expect(none.isProActive(testNow), isFalse);
    },
  );

  test('donor không mở Pro dù có pro_until', () async {
    final lic = await verifier.verify(await sign({'kind': 'donor'}));
    expect(lic.kind, TsuLicenseKind.donor);
    expect(lic.isProActive(testNow), isFalse);
  });

  test('product: nhận * và đúng mã, từ chối mã khác', () async {
    expect((await verifier.verify(await sign({'product': '*'}))).product, '*');
    await expectLater(
      verifier.verify(await sign({'product': 'tsuscan'})),
      rejects(TsuLicenseError.wrongProduct),
    );
  });

  test('revoked_lic', () async {
    final text = await sign();
    await expectLater(
      verifier.verify(text, revokedIds: {_licId}),
      rejects(TsuLicenseError.revoked),
    );
    await verifier.verify(text, revokedIds: {'khac'});
  });

  test('khoá lạ, khoá khác ký, sửa nội dung', () async {
    final json = jsonEncode(_payload());
    await expectLater(
      verifier.verify(await signRaw(json, kid: 'tsu-lic-2027')),
      rejects(TsuLicenseError.unknownKey),
    );
    await expectLater(
      verifier.verify(await signRaw(json, by: await _fakeKey(8))),
      rejects(TsuLicenseError.badSignature),
    );
    final parts = (await sign()).split('.');
    final forged = b64(utf8.encode(jsonEncode(_payload({'product': '*'}))));
    await expectLater(
      verifier.verify('$forged.${parts[1]}.$_kid'),
      rejects(TsuLicenseError.badSignature),
    );
  });

  test('nội dung ký đúng nhưng sai lược đồ', () async {
    for (final bad in <Map<String, Object?>>[
      {'kind': 'vip'},
      {'product': 5},
      {'product': ''},
      {'lic_id': 'ngan'},
      {'pro_until': -1},
      {'pro_until': 1 << 50},
      {'pro_until': '1'},
      {'issued_at': null},
      {'x': 1},
    ]) {
      await expectLater(
        verifier.verify(await sign(bad)),
        rejects(TsuLicenseError.invalidPayload),
        reason: '$bad',
      );
    }
    await expectLater(
      verifier.verify(await sign({'v': 2})),
      rejects(TsuLicenseError.unsupportedVersion),
    );
    final json = jsonEncode(_payload());
    for (final raw in [
      '$json ',
      json.replaceFirst('{', '{"v":1,'), // khoá trùng
      '[]',
      'x',
    ]) {
      await expectLater(
        verifier.verify(await signRaw(raw)),
        rejects(TsuLicenseError.invalidPayload),
        reason: raw,
      );
    }
  });

  test('chuỗi hỏng', () async {
    for (final s in ['', 'a.b', 'a.b.c.d', '=.=.$_kid', 'A' * 2000]) {
      await expectLater(
        verifier.verify(s),
        rejects(TsuLicenseError.malformed),
        reason: s,
      );
    }
  });

  test('khoá công khai không an toàn bị chặn lúc dựng', () {
    TsuLicenseVerifier make(List<int> k, {String kid = _kid}) =>
        TsuLicenseVerifier(product: _product, publicKeys: {kid: k});
    expect(() => make(List.filled(32, 0)), throwsArgumentError);
    expect(() => make([...List.filled(31, 0), 0x80]), throwsArgumentError);
    expect(() => make([1, ...List.filled(31, 0)]), throwsArgumentError);
    expect(() => make([1, 2, 3]), throwsArgumentError);
    expect(() => make(List.filled(32, 9), kid: 'khac'), throwsArgumentError);
    expect(
      () => TsuLicenseVerifier(product: '*', publicKeys: {}),
      throwsArgumentError,
    );
  });

  group('Vector chung của bộ quy ước (.standards/templates/tsulic)', () {
    final doc = jsonDecode(
      File('.standards/templates/tsulic/vectors.json').readAsStringSync(),
    ) as Map<String, Object?>;
    final kid = doc['kid']! as String;
    TsuLicenseVerifier make(String hex) => TsuLicenseVerifier(
      product: doc['product']! as String,
      publicKeys: {kid: _hex(hex)},
    );

    for (final c in (doc['ca']! as List).cast<Map<String, Object?>>()) {
      test(c['ten']! as String, () async {
        final result = make(doc['ed25519_pub_hex']! as String)
            .verify(c['tsulic']! as String);
        if (c['hop_le']! as bool) {
          await expectLater(result, completion(isA<TsuLicense>()));
        } else {
          await expectLater(result, throwsA(isA<TsuLicenseException>()));
        }
      });
    }

    test('từ chối mọi khoá bậc nhỏ', () {
      final points = (doc['diem_bac_nho_hex']! as List).cast<String>();
      expect(points, isNotEmpty);
      for (final p in points) {
        expect(() => make(p), throwsArgumentError, reason: p);
      }
    });
  });

  test('fuzz: chỉ nhận đúng bản gốc, chỉ ném TsuLicenseException', () async {
    const seed = int.fromEnvironment('FUZZ_SEED', defaultValue: 20261204);
    const alphabet = 'ABCxyz0189-_.=+/ {}"\u0000é';
    final text = await sign();
    final r = Random(seed);
    for (var i = 0; i < 1000; i++) {
      var m = text;
      for (var j = 0; j <= r.nextInt(3); j++) {
        final at = r.nextInt(m.length + 1);
        final c = alphabet[r.nextInt(alphabet.length)];
        m = switch (r.nextInt(4)) {
          0 => m.replaceRange(at, at, c),
          1 => m.substring(0, at),
          2 => m + m.substring(at),
          _ => at < m.length ? m.replaceRange(at, at + 1, c) : m,
        };
      }
      try {
        final lic = await verifier.verify(m);
        expect((lic.id, lic.product), (_licId, _product), reason: m);
      } on TsuLicenseException {
        // Kết quả mong đợi.
      }
    }
  });
}
