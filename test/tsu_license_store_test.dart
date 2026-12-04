import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tsumind_ui/tsumind_ui.dart';

import 'support/jws_fixture.dart' show b64, secs, testNow;

const _kid = 'tsu-lic-2026';

void main() {
  final ed = DartEd25519(sha512: const DartSha512());
  late SimpleKeyPair key; // Khoá GIẢ từ hạt giống cố định.
  late TsuLicenseVerifier verifier;
  late InMemoryKeyValueStore kv;
  late TsuLicenseStore licenses;

  String id(int n) => b64(List.filled(16, n));

  Future<String> sign(int n, {String kind = 'pro', int days = 0}) async {
    final payload = utf8.encode(
      jsonEncode({
        'issued_at': secs(testNow),
        'kind': kind,
        'lic_id': id(n),
        'pro_until': kind == 'pro'
            ? secs(testNow.add(Duration(days: days)))
            : 0,
        'product': '*',
        'v': 1,
      }),
    );
    final sig = await ed.sign(payload, keyPair: key);
    return '${b64(payload)}.${b64(sig.bytes)}.$_kid';
  }

  Future<TsuProStatus> status([Set<String> revoked = const {}]) =>
      licenses.status(revokedIds: revoked);

  setUpAll(() async {
    key = await ed.newKeyPairFromSeed(List.filled(32, 7));
    verifier = TsuLicenseVerifier(
      product: 'qulythuchi',
      publicKeys: {_kid: (await key.extractPublicKey()).bytes},
    );
  });

  setUp(() {
    kv = InMemoryKeyValueStore();
    licenses = TsuLicenseStore(verifier: verifier, store: kv);
  });

  test('chưa nhập gì, kho hỏng ⇒ miễn phí', () async {
    expect((await status()).isPro(testNow), isFalse);
    for (final raw in ['{', '{}', '[1]', '["a.b.c"]']) {
      await kv.write(TsuLicenseStore.storageKey, raw);
      final s = await status();
      expect(s.isPro(testNow), isFalse);
      expect(s.badge(testNow), TsuBadgeKind.none);
    }
  });

  test('giấy phép giả ⇒ ném lỗi, không lưu', () async {
    await expectLater(
      licenses.add('a.b.c', revokedIds: const {}),
      throwsA(isA<TsuLicenseException>()),
    );
    expect(kv.snapshot, isEmpty);
  });

  test(
    'gia hạn: lấy hạn xa nhất; thu hồi bản mới ⇒ về bản cũ còn hạn',
    () async {
      final old = await sign(1, days: 30);
      await licenses.add(old, revokedIds: const {});
      await licenses.add(await sign(2, days: 395), revokedIds: const {});
      await licenses.add(' $old\n', revokedIds: const {});
      final raw = kv.snapshot[TsuLicenseStore.storageKey]!;
      expect(jsonDecode(raw), hasLength(2));

      expect((await status()).proUntil, testNow.add(const Duration(days: 395)));
      expect(
        (await status({id(2)})).proUntil,
        testNow.add(const Duration(days: 30)),
      );
      expect((await status({id(1), id(2)})).isPro(testNow), isFalse);
      await licenses.clear();
      expect((await status()).proUntil, isNull);
    },
  );

  test('Pro + Ủng hộ: huy hiệu theo lựa chọn; hết Pro còn Ủng hộ', () async {
    await licenses.add(await sign(1, days: 5), revokedIds: const {});
    await licenses.add(await sign(2, kind: 'donor'), revokedIds: const {});
    final s = await status();
    for (final k in TsuBadgeKind.values) {
      expect(s.badge(testNow, display: k), k);
    }
    final later = testNow.add(const Duration(days: 5));
    expect(s.badge(later), TsuBadgeKind.donor);
    expect(s.badge(later, display: TsuBadgeKind.pro), TsuBadgeKind.none);
  });

  test(
    'cửa hàng không cho ngày hết hạn ⇒ có Pro, không nhắc gia hạn',
    () async {
      final expired = TsuProStatus(
        proUntil: testNow.subtract(const Duration(days: 1)),
        donor: true,
      );
      for (final s in [
        const TsuProStatus.activeNow().merge(expired),
        expired.merge(const TsuProStatus.activeNow()),
      ]) {
        expect(s.isPro(testNow), isTrue);
        expect(s.badge(testNow), TsuBadgeKind.both);
        final c = ProRenewalController(
          store: InMemoryKeyValueStore({ProRenewalPolicy.seenProUntilKey: '1'}),
          clock: () => testNow,
        );
        expect(await c.check(s), isNull);
      }
    },
  );

  testWidgets('.tsulic điều khiển chủ đề Pro và hộp thoại 7.6', (tester) async {
    late TsuProStatus s;
    await tester.runAsync(() async {
      await licenses.add(await sign(1, days: 3), revokedIds: const {});
      s = await status();
    });
    var now = testNow;
    final c = ProRenewalController(store: kv, clock: () => now);
    expect(
      await c.check(s),
      ProRenewalDecision.reminder(proUntil: s.proUntil!, daysLeft: 3),
    );
    TsuProTheme? theme() => tsuResolveProTheme(
      selectedId: TsuProTheme.all.first.id,
      hasPro: s.isPro(now),
      highContrast: false,
    );
    expect(theme(), isNotNull);

    now = s.proUntil!;
    expect(theme(), isNull);
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (x) {
            context = x;
            return const SizedBox();
          },
        ),
      ),
    );
    var renewed = false;
    final shown = maybeShowProRenewal(
      context,
      controller: c,
      state: s,
      onRenew: () => renewed = true,
      locale: const Locale('vi'),
    );
    await tester.pumpAndSettle();
    expect(find.text('TsuMIND Pro đã hết hạn'), findsOneWidget);
    await tester.tap(find.text('Gia hạn'));
    await tester.pumpAndSettle();
    expect(await shown, ProRenewalAction.renew);
    expect(renewed, isTrue);
    expect(await c.check(s), isNull);
  });
}
